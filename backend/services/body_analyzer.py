"""
AI body scanner service — uses Claude Vision with tool_use to analyse three body
photos (front, side, back) and return a structured body composition report.

South Asian-specific norms are baked into the system prompt: visceral fat risk
occurs at lower BMI thresholds, android fat distribution is more prevalent, and
muscle-to-fat ratios differ from Western reference populations.
"""

from __future__ import annotations

import os

import anthropic

from services.text_sanitizer import sanitize_for_api

_client = anthropic.AsyncAnthropic(api_key=os.getenv("ANTHROPIC_API_KEY"))

# ── Structured output schema (tool_use) ──────────────────────────────────────

_BODY_ANALYSIS_TOOL = {
    "name": "report_body_analysis",
    "description": (
        "Return a comprehensive body composition and postural analysis "
        "derived from three body photos (front, side, back)."
    ),
    "input_schema": {
        "type": "object",
        "properties": {
            "body_type": {
                "type": "string",
                "enum": ["ectomorph", "mesomorph", "endomorph", "hybrid"],
                "description": (
                    "Somatotype classification. Use 'hybrid' when characteristics "
                    "of two types are clearly present (e.g. ecto-meso)."
                ),
            },
            "body_fat_range": {
                "type": "string",
                "description": (
                    "Estimated body fat percentage range, e.g. '18-22%'. "
                    "Use South Asian-adjusted norms: healthy range is "
                    "18-24% for men, 25-31% for women."
                ),
            },
            "fat_distribution": {
                "type": "string",
                "enum": ["android", "gynoid", "even"],
                "description": (
                    "Android = apple (central/visceral), gynoid = pear "
                    "(hip/thigh), even = uniform distribution."
                ),
            },
            "posture_issues": {
                "type": "array",
                "items": {"type": "string"},
                "description": (
                    "List of identified postural deviations, e.g. "
                    "'forward head posture', 'anterior pelvic tilt', "
                    "'rounded shoulders', 'knee valgus'."
                ),
            },
            "muscle_imbalances": {
                "type": "array",
                "items": {"type": "string"},
                "description": (
                    "Visible muscle asymmetries or underdeveloped groups, "
                    "e.g. 'weak glutes', 'tight hip flexors', "
                    "'left shoulder higher than right'."
                ),
            },
            "problem_areas": {
                "type": "array",
                "items": {
                    "type": "object",
                    "properties": {
                        "area": {
                            "type": "string",
                            "description": "Body area name, e.g. 'lower abdomen', 'love handles', 'upper arms'.",
                        },
                        "severity": {
                            "type": "string",
                            "enum": ["low", "medium", "high"],
                            "description": "Relative severity of fat accumulation or muscle weakness in this area.",
                        },
                        "recommendation": {
                            "type": "string",
                            "description": "Specific, actionable recommendation targeting this area.",
                        },
                    },
                    "required": ["area", "severity", "recommendation"],
                },
                "description": "Areas with notable fat accumulation or structural concerns.",
            },
            "symmetry_score": {
                "type": "number",
                "description": (
                    "Overall bilateral symmetry score from 0.0 (severe asymmetry) "
                    "to 10.0 (perfect symmetry). Assess shoulders, hips, and limbs."
                ),
            },
            "exercise_plan": {
                "type": "array",
                "items": {
                    "type": "object",
                    "properties": {
                        "exercise_name": {"type": "string"},
                        "target_area": {
                            "type": "string",
                            "description": "Primary muscle group or problem area being targeted.",
                        },
                        "sets": {"type": "integer"},
                        "reps": {
                            "type": "string",
                            "description": "Rep range or duration, e.g. '12-15' or '30 seconds'.",
                        },
                        "notes": {
                            "type": "string",
                            "description": "Form cues, modifications, or safety notes.",
                        },
                    },
                    "required": ["exercise_name", "target_area", "sets", "reps", "notes"],
                },
                "description": (
                    "Personalised 6-10 exercise plan targeting identified "
                    "problem areas and muscle imbalances."
                ),
            },
            "dietary_adjustments": {
                "type": "array",
                "items": {"type": "string"},
                "description": (
                    "Dietary recommendations relevant to the body type and "
                    "fat distribution, framed in Indian food context "
                    "(e.g. 'reduce refined carbs like white rice and maida', "
                    "'include 2 katori dal daily for protein')."
                ),
            },
            "south_asian_risk_flags": {
                "type": "array",
                "items": {"type": "string"},
                "description": (
                    "South Asian-specific metabolic risk indicators observed, "
                    "e.g. 'high waist-to-hip ratio suggesting visceral fat', "
                    "'android fat distribution — increased T2DM risk at this BMI', "
                    "'sarcopenic obesity pattern common in South Asians'."
                ),
            },
        },
        "required": [
            "body_type",
            "body_fat_range",
            "fat_distribution",
            "posture_issues",
            "muscle_imbalances",
            "problem_areas",
            "symmetry_score",
            "exercise_plan",
            "dietary_adjustments",
            "south_asian_risk_flags",
        ],
    },
}

_SYSTEM_PROMPT = """You are a certified sports medicine physician and body composition specialist
with deep expertise in South Asian anthropometric norms.

Key South Asian considerations you MUST apply:
- South Asians develop metabolic risk (T2DM, cardiovascular disease) at significantly lower BMI
  thresholds than Western populations (WHO Asia-Pacific cutoffs: overweight ≥23, obese ≥27.5).
- Visceral/abdominal fat is disproportionately high even at normal BMI — check for android distribution.
- South Asians tend to have lower muscle mass relative to body weight (sarcopenic obesity).
- Healthy body fat ranges (South Asian-adjusted): men 15-24%, women 23-32%.
- Waist circumference risk thresholds: men >90cm, women >80cm (vs. Western 102cm/88cm).
- Assess for the "thin-fat" phenotype: normal weight but high body fat, low muscle.

Photo analysis protocol:
1. Front photo: assess bilateral symmetry, shoulder width, waist-to-hip ratio, fat distribution
2. Side photo: posture (forward head, spinal curves, pelvic tilt), abdominal protrusion, knee alignment
3. Back photo: spinal alignment, scapular winging, glute development, fat distribution

Be clinically precise but accessible. Flag elevated South Asian metabolic risks even when
overall appearance seems normal weight. All exercise recommendations must be feasible
for home or basic gym environments."""


async def analyze_body(
    front_b64: str,
    side_b64: str,
    back_b64: str,
    user_context: dict,
) -> dict:
    """
    Analyse three body photos and return a structured body composition report.

    Args:
        front_b64:    Base64-encoded front-view image (JPEG/PNG/WebP).
        side_b64:     Base64-encoded side-view image.
        back_b64:     Base64-encoded back-view image.
        user_context: Dict with keys: height_cm, weight_kg, age, gender.

    Returns:
        Dict matching the report_body_analysis tool schema.
    """
    height_cm = user_context.get("height_cm", "unknown")
    weight_kg = user_context.get("weight_kg", "unknown")
    age = user_context.get("age", "unknown")
    gender = sanitize_for_api(str(user_context.get("gender", "unknown")))

    # Compute BMI if possible
    bmi_text = ""
    try:
        bmi = float(weight_kg) / ((float(height_cm) / 100) ** 2)
        bmi_text = f" (BMI {bmi:.1f})"
    except (TypeError, ValueError, ZeroDivisionError):
        pass

    user_summary = (
        f"User details — Age: {age}, Gender: {gender}, "
        f"Height: {height_cm} cm, Weight: {weight_kg} kg{bmi_text}.\n"
        "Three photos are provided in order: front view, side view, back view.\n"
        "Apply South Asian anthropometric norms and flag metabolic risk indicators "
        "even if the individual appears to be of normal weight."
    )

    response = await _client.messages.create(
        model="claude-sonnet-4-6",
        max_tokens=4096,
        system=_SYSTEM_PROMPT,
        tools=[_BODY_ANALYSIS_TOOL],
        tool_choice={"type": "any"},
        messages=[
            {
                "role": "user",
                "content": [
                    {
                        "type": "image",
                        "source": {
                            "type": "base64",
                            "media_type": "image/jpeg",
                            "data": front_b64,
                        },
                    },
                    {
                        "type": "image",
                        "source": {
                            "type": "base64",
                            "media_type": "image/jpeg",
                            "data": side_b64,
                        },
                    },
                    {
                        "type": "image",
                        "source": {
                            "type": "base64",
                            "media_type": "image/jpeg",
                            "data": back_b64,
                        },
                    },
                    {
                        "type": "text",
                        "text": sanitize_for_api(user_summary),
                    },
                ],
            }
        ],
    )

    return _extract_tool_result(response)


def _extract_tool_result(response: anthropic.types.Message) -> dict:
    """Pull the tool_use block input from the Claude response."""
    for block in response.content:
        if block.type == "tool_use" and block.name == "report_body_analysis":
            result = dict(block.input)
            result.setdefault("posture_issues", [])
            result.setdefault("muscle_imbalances", [])
            result.setdefault("problem_areas", [])
            result.setdefault("exercise_plan", [])
            result.setdefault("dietary_adjustments", [])
            result.setdefault("south_asian_risk_flags", [])
            result.setdefault("symmetry_score", 5.0)
            return result

    # Fallback: tool_use not triggered (should not occur with tool_choice="any")
    return {
        "body_type": "unknown",
        "body_fat_range": "unable to estimate",
        "fat_distribution": "even",
        "posture_issues": [],
        "muscle_imbalances": [],
        "problem_areas": [],
        "symmetry_score": 0.0,
        "exercise_plan": [],
        "dietary_adjustments": [],
        "south_asian_risk_flags": [
            "Could not analyse the photos. Please try again with clearer, well-lit images."
        ],
    }
