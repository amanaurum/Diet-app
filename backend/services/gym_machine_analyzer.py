"""
Gym machine scanner service — uses Claude Vision with tool_use to identify
a gym machine from a photo and return personalised exercise recommendations
based on the user's body type, problem areas, and fitness goals.

Post-workout nutrition tips are framed in Indian food context
(chaas, eggs, paneer, dal, etc.).
"""

from __future__ import annotations

import os

import anthropic

from services.text_sanitizer import sanitize_for_api

_client = anthropic.AsyncAnthropic(api_key=os.getenv("ANTHROPIC_API_KEY"))

# ── Structured output schema (tool_use) ──────────────────────────────────────

_MACHINE_IDENTIFICATION_TOOL = {
    "name": "report_machine_identification",
    "description": (
        "Return the identified gym machine and personalised exercise "
        "recommendations based on the user's profile."
    ),
    "input_schema": {
        "type": "object",
        "properties": {
            "machine_name": {
                "type": "string",
                "description": (
                    "Common name of the machine, e.g. 'Cable Crossover', "
                    "'Lat Pulldown', 'Leg Press', 'Smith Machine'."
                ),
            },
            "machine_type": {
                "type": "string",
                "enum": ["cable", "plate-loaded", "smith", "cardio", "free-weight", "bodyweight"],
                "description": "Broad mechanical category of the machine.",
            },
            "brand": {
                "type": "string",
                "description": (
                    "Brand name if identifiable from the image (e.g. 'Precor', "
                    "'Life Fitness', 'Technogym'). Null if unknown."
                ),
            },
            "primary_exercises": {
                "type": "array",
                "items": {
                    "type": "object",
                    "properties": {
                        "name": {
                            "type": "string",
                            "description": "Exercise name, e.g. 'Seated Cable Row'.",
                        },
                        "target_muscles": {
                            "type": "array",
                            "items": {"type": "string"},
                            "description": "Primary muscles worked.",
                        },
                        "sets": {"type": "integer"},
                        "reps_range": {
                            "type": "string",
                            "description": "Rep range or duration, e.g. '8-12' or '45 seconds'.",
                        },
                        "rest_seconds": {
                            "type": "integer",
                            "description": "Recommended rest between sets in seconds.",
                        },
                        "form_tips": {
                            "type": "array",
                            "items": {"type": "string"},
                            "description": "3-5 key form cues for safe, effective execution.",
                        },
                    },
                    "required": ["name", "target_muscles", "sets", "reps_range", "rest_seconds", "form_tips"],
                },
                "description": (
                    "3-5 exercises personalised to the user's goals and "
                    "problem areas, ordered by priority."
                ),
            },
            "muscle_groups": {
                "type": "object",
                "properties": {
                    "primary": {
                        "type": "array",
                        "items": {"type": "string"},
                        "description": "Main muscles targeted by the machine.",
                    },
                    "secondary": {
                        "type": "array",
                        "items": {"type": "string"},
                        "description": "Muscles secondarily engaged.",
                    },
                    "stabilizers": {
                        "type": "array",
                        "items": {"type": "string"},
                        "description": "Stabilising muscles activated.",
                    },
                },
                "required": ["primary", "secondary", "stabilizers"],
            },
            "difficulty": {
                "type": "string",
                "enum": ["beginner", "intermediate", "advanced"],
                "description": "Skill level required to use this machine safely.",
            },
            "calories_per_10min": {
                "type": "integer",
                "description": (
                    "Estimated calories burned per 10 minutes of moderate-intensity "
                    "use, calibrated to the user's body weight."
                ),
            },
            "alternatives": {
                "type": "array",
                "items": {
                    "type": "object",
                    "properties": {
                        "name": {
                            "type": "string",
                            "description": "Alternative exercise or machine name.",
                        },
                        "equipment_needed": {
                            "type": "string",
                            "description": "Equipment required, e.g. 'dumbbells', 'resistance band', 'bodyweight'.",
                        },
                    },
                    "required": ["name", "equipment_needed"],
                },
                "description": "2-4 alternative exercises if this machine is unavailable.",
            },
            "safety_warnings": {
                "type": "array",
                "items": {"type": "string"},
                "description": (
                    "Health condition-specific cautions, e.g. "
                    "'Avoid heavy loading with lower back issues', "
                    "'Reduce range of motion if knee pain is present'."
                ),
            },
            "post_workout_tip": {
                "type": "string",
                "description": (
                    "Single post-workout nutrition tip framed in Indian food context, "
                    "e.g. 'Have a glass of chaas with a boiled egg within 30 minutes', "
                    "'2 whole eggs + 1 roti is an ideal post-session meal for muscle recovery', "
                    "'100g paneer bhurji provides ~18g protein for muscle repair'."
                ),
            },
        },
        "required": [
            "machine_name",
            "machine_type",
            "brand",
            "primary_exercises",
            "muscle_groups",
            "difficulty",
            "calories_per_10min",
            "alternatives",
            "safety_warnings",
            "post_workout_tip",
        ],
    },
}

_SYSTEM_PROMPT = """You are a certified strength and conditioning coach with expertise in
gym equipment and personalised fitness programming for South Asian clients.

When identifying a machine:
1. Name the machine precisely (include cable vs. plate-loaded distinction where applicable).
2. Identify the brand from logos or design language if visible.
3. List the muscle groups it can target across all exercises.

When personalising exercise recommendations:
- Prioritise exercises that address the user's stated problem areas and body type.
- For android fat distribution (common in South Asians): emphasise compound movements
  (squats, rows, presses) that drive metabolic rate over isolation exercises.
- For ectomorphs: prioritise hypertrophy rep ranges (8-12), longer rest periods.
- For endomorphs: emphasise metabolic/circuit-style training with shorter rest.
- Always adapt to health conditions — flag contraindicated movements in safety_warnings.
- Weight-based calorie estimates should scale with the user's body weight.

Post-workout tip guidelines:
- Always recommend Indian foods: chaas (buttermilk), eggs, paneer, dal, curd, sattu, banana.
- Protein within 30-45 minutes post-workout is the priority messaging.
- Keep the tip to one sentence, specific and actionable."""


async def identify_machine(image_b64: str, user_context: dict) -> dict:
    """
    Identify a gym machine from a photo and return personalised exercise recommendations.

    Args:
        image_b64:    Base64-encoded image of the gym machine (JPEG/PNG/WebP).
        user_context: Dict with keys: body_type, problem_areas, goal,
                      health_conditions, weight_kg.

    Returns:
        Dict matching the report_machine_identification tool schema.
    """
    body_type = sanitize_for_api(str(user_context.get("body_type", "unknown")))
    goal = sanitize_for_api(str(user_context.get("goal", "general fitness")))
    weight_kg = user_context.get("weight_kg", "unknown")
    health_conditions = user_context.get("health_conditions", [])
    problem_areas = user_context.get("problem_areas", [])

    # Summarise problem areas for the prompt
    if isinstance(problem_areas, list) and problem_areas:
        if isinstance(problem_areas[0], dict):
            problem_area_text = ", ".join(
                sanitize_for_api(p.get("area", "")) for p in problem_areas if p.get("area")
            )
        else:
            problem_area_text = ", ".join(sanitize_for_api(str(p)) for p in problem_areas)
    else:
        problem_area_text = "none specified"

    if isinstance(health_conditions, list):
        health_text = ", ".join(sanitize_for_api(str(c)) for c in health_conditions) or "none"
    else:
        health_text = sanitize_for_api(str(health_conditions)) or "none"

    user_summary = (
        f"User profile:\n"
        f"- Body type: {body_type}\n"
        f"- Weight: {weight_kg} kg\n"
        f"- Goal: {goal}\n"
        f"- Problem areas: {problem_area_text}\n"
        f"- Health conditions: {health_text}\n\n"
        "Please identify the machine in this photo and provide personalised "
        "exercise recommendations tailored to this user's profile."
    )

    response = await _client.messages.create(
        model="claude-sonnet-4-6",
        max_tokens=3072,
        system=_SYSTEM_PROMPT,
        tools=[_MACHINE_IDENTIFICATION_TOOL],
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
                            "data": image_b64,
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
        if block.type == "tool_use" and block.name == "report_machine_identification":
            result = dict(block.input)
            result.setdefault("brand", None)
            result.setdefault("safety_warnings", [])
            result.setdefault("alternatives", [])
            result.setdefault("muscle_groups", {"primary": [], "secondary": [], "stabilizers": []})
            return result

    # Fallback
    return {
        "machine_name": "Unknown machine",
        "machine_type": "free-weight",
        "brand": None,
        "primary_exercises": [],
        "muscle_groups": {"primary": [], "secondary": [], "stabilizers": []},
        "difficulty": "beginner",
        "calories_per_10min": 0,
        "alternatives": [],
        "safety_warnings": [
            "Could not identify the machine. Please try again with a clearer, well-lit photo."
        ],
        "post_workout_tip": "Have a glass of chaas with a boiled egg within 30 minutes of your workout.",
    }
