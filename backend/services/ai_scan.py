"""
AI food scanning service — uses Claude claude-sonnet-4-6 vision with tool_use for
structured output so we never have to parse freeform JSON.
"""

from __future__ import annotations

import os

import anthropic

_client = anthropic.AsyncAnthropic(api_key=os.environ["ANTHROPIC_API_KEY"])

# ── Structured output schema (tool_use) ──────────────────────────────────────

_SCAN_TOOL = {
    "name": "log_food_scan",
    "description": "Return the identified Indian food item and its nutritional information for one serving as visible in the image.",
    "input_schema": {
        "type": "object",
        "properties": {
            "food_name": {
                "type": "string",
                "description": "English name of the food (e.g. 'Dal Tadka', 'Masala Dosa', 'Paneer Butter Masala')",
            },
            "calories": {
                "type": "integer",
                "description": "Estimated total calories for the visible serving",
            },
            "protein_g": {"type": "number", "description": "Protein in grams"},
            "carbs_g": {"type": "number", "description": "Carbohydrates in grams"},
            "fat_g": {"type": "number", "description": "Total fat in grams"},
            "fiber_g": {"type": "number", "description": "Dietary fiber in grams"},
            "serving_description": {
                "type": "string",
                "description": "Human-readable serving size (e.g. '1 katori (200g)', '2 rotis (60g each)')",
            },
            "confidence": {
                "type": "number",
                "description": "Confidence score 0.0–1.0 for the food identification",
            },
            "alternatives": {
                "type": "array",
                "items": {"type": "string"},
                "description": "Up to 3 alternative food names if identification is uncertain",
            },
            "notes": {
                "type": "string",
                "description": "Optional health tip or context (e.g. 'High in sodium', 'Good protein source')",
            },
        },
        "required": ["food_name", "calories", "protein_g", "carbs_g", "fat_g", "fiber_g",
                     "serving_description", "confidence", "alternatives"],
    },
}

_SYSTEM_PROMPT = """You are an expert Indian nutritionist and food scientist.
When shown a photo of food, you identify the Indian dish, estimate the portion size
visible in the image, and return accurate nutritional data based on IFCT 2017 standards.

Guidelines:
- Use standard Indian serving units (katori = 150ml bowl, roti ≈ 30g, idli ≈ 40g each)
- For restaurant-style portions, add 20-30% more calories than home-cooked
- If the image shows multiple dishes, identify the most prominent one
- Account for visible cooking oil and garnishes
- Be conservative with confidence: mark <0.6 if image quality is poor or food is ambiguous
"""


async def scan_food_image(
    image_b64: str,
    media_type: str,
    meal_type: str = "lunch",
) -> dict:
    """
    Scan a base64-encoded image and return structured nutrition data.
    Uses Claude vision with tool_use to guarantee JSON structure.
    """
    response = await _client.messages.create(
        model="claude-sonnet-4-6",
        max_tokens=1024,
        system=_SYSTEM_PROMPT,
        tools=[_SCAN_TOOL],
        tool_choice={"type": "any"},
        messages=[
            {
                "role": "user",
                "content": [
                    {
                        "type": "image",
                        "source": {
                            "type": "base64",
                            "media_type": media_type,
                            "data": image_b64,
                        },
                    },
                    {
                        "type": "text",
                        "text": (
                            f"Please identify this food and provide nutritional information. "
                            f"This is for the '{meal_type}' meal slot."
                        ),
                    },
                ],
            }
        ],
    )

    return _extract_tool_result(response)


async def scan_food_url(image_url: str, meal_type: str = "lunch") -> dict:
    """
    Scan a food image from a URL.
    Claude fetches the image directly — no re-download needed.
    """
    response = await _client.messages.create(
        model="claude-sonnet-4-6",
        max_tokens=1024,
        system=_SYSTEM_PROMPT,
        tools=[_SCAN_TOOL],
        tool_choice={"type": "any"},
        messages=[
            {
                "role": "user",
                "content": [
                    {
                        "type": "image",
                        "source": {
                            "type": "url",
                            "url": image_url,
                        },
                    },
                    {
                        "type": "text",
                        "text": (
                            f"Please identify this food and provide nutritional information. "
                            f"This is for the '{meal_type}' meal slot."
                        ),
                    },
                ],
            }
        ],
    )

    return _extract_tool_result(response)


def _extract_tool_result(response: anthropic.types.Message) -> dict:
    """Pull the tool_use block input from the Claude response."""
    for block in response.content:
        if block.type == "tool_use" and block.name == "log_food_scan":
            result = dict(block.input)
            # Ensure defaults
            result.setdefault("alternatives", [])
            result.setdefault("notes", None)
            result.setdefault("confidence", 0.7)
            return result

    # Fallback: model didn't use the tool (shouldn't happen with tool_choice="any")
    return {
        "food_name": "Unknown food",
        "calories": 0,
        "protein_g": 0.0,
        "carbs_g": 0.0,
        "fat_g": 0.0,
        "fiber_g": 0.0,
        "serving_description": "Unable to identify",
        "confidence": 0.0,
        "alternatives": [],
        "notes": "Could not analyze the image. Please try again with a clearer photo.",
    }


# ── AR Portion Scanner ────────────────────────────────────────────────────────

_REFERENCE_OBJECTS = {
    "coin_1_rupee": "1 Rupee coin — 25mm diameter, ~4.85g",
    "coin_2_rupee": "2 Rupee coin — 27mm diameter",
    "coin_5_rupee": "5 Rupee coin — 24mm diameter",
    "credit_card": "Standard credit/debit card — 85.6mm wide × 54mm tall",
    "teaspoon": "Teaspoon — 18mm bowl diameter",
    "tablespoon": "Tablespoon — 44mm bowl diameter",
}

_PORTION_TOOL = {
    "name": "estimate_food_portion",
    "description": (
        "Estimate the weight and nutritional content of an Indian food portion "
        "using a known reference object visible in the image for scale calibration."
    ),
    "input_schema": {
        "type": "object",
        "properties": {
            "food_name": {
                "type": "string",
                "description": "English name of the food item (e.g. 'Dal Tadka', 'Jeera Rice')",
            },
            "estimated_weight_g": {
                "type": "integer",
                "description": "Best single-point estimate of the food weight in grams",
            },
            "weight_range_g": {
                "type": "object",
                "description": "Plausible weight range in grams",
                "properties": {
                    "min": {"type": "integer"},
                    "max": {"type": "integer"},
                },
                "required": ["min", "max"],
            },
            "confidence": {
                "type": "number",
                "description": "Confidence score 0.0–1.0 for the portion estimate",
            },
            "calories": {
                "type": "integer",
                "description": "Estimated total calories for the estimated portion",
            },
            "protein_g": {"type": "number", "description": "Protein in grams"},
            "carbs_g": {"type": "number", "description": "Carbohydrates in grams"},
            "fat_g": {"type": "number", "description": "Total fat in grams"},
            "fiber_g": {"type": "number", "description": "Dietary fiber in grams"},
            "reasoning": {
                "type": "string",
                "description": (
                    "Step-by-step reasoning, e.g. '1₹ coin visible at left corner → "
                    "25mm reference → food occupies ~312cm² → estimated depth 3cm → "
                    "volume 936cm³ × density 0.85 g/cm³ ≈ 795g'"
                ),
            },
            "reference_detected": {
                "type": "boolean",
                "description": "Whether the reference object was actually visible in the image",
            },
            "food_area_estimate": {
                "type": "string",
                "description": "Human-readable area/volume description, e.g. 'approximately 2 katori (300ml bowl)'",
            },
            "alternatives": {
                "type": "array",
                "items": {"type": "string"},
                "description": "Alternative food name possibilities if identification is uncertain",
            },
        },
        "required": [
            "food_name", "estimated_weight_g", "weight_range_g", "confidence",
            "calories", "protein_g", "carbs_g", "fat_g", "fiber_g",
            "reasoning", "reference_detected", "food_area_estimate", "alternatives",
        ],
    },
}

_PORTION_SYSTEM_PROMPT = """You are an expert Indian food nutritionist and computer vision specialist.
Given a food photo and a known reference object, estimate the food portion weight.

Reference objects and their sizes:
- coin_1_rupee: 25mm diameter, ~4.85g
- coin_2_rupee: 27mm diameter
- coin_5_rupee: 24mm diameter
- credit_card: 85.6mm × 54mm
- teaspoon: 18mm bowl diameter
- tablespoon: 44mm bowl diameter

Steps to estimate:
1. Find the reference object in the image
2. Calculate the pixel-to-mm scale ratio
3. Estimate the food's surface area in pixels → convert to cm²
4. Estimate depth/volume from visual cues (bowl shape, heap, flat)
5. Apply food density: rice/dal ≈ 0.85g/cm³, roti ≈ 0.5g/cm³, curry ≈ 0.95g/cm³, vegetables ≈ 0.7g/cm³
6. Weight = volume × density
7. Use IFCT 2017 for nutrition per 100g

If the reference object is NOT visible, estimate using absolute visual cues
(katori size, roti diameter, etc.) with lower confidence (max 0.6).

Always provide min/max weight range to reflect uncertainty.
"""


async def scan_portion_image(
    image_b64: str,
    media_type: str,
    reference_object: str,
    meal_type: str = "lunch",
) -> dict:
    """
    Estimate food portion using Claude vision + reference object calibration.

    Args:
        image_b64:        Base64-encoded image data.
        media_type:       MIME type of the image (e.g. "image/jpeg").
        reference_object: Key from _REFERENCE_OBJECTS dict for scale calibration.
        meal_type:        Meal slot context hint for the model.

    Returns:
        Dict matching the estimate_food_portion tool schema.
    """
    ref_description = _REFERENCE_OBJECTS.get(
        reference_object,
        f"custom reference: {reference_object}",
    )

    response = await _client.messages.create(
        model="claude-sonnet-4-6",
        max_tokens=1536,
        system=_PORTION_SYSTEM_PROMPT,
        tools=[_PORTION_TOOL],
        tool_choice={"type": "any"},
        messages=[
            {
                "role": "user",
                "content": [
                    {
                        "type": "image",
                        "source": {
                            "type": "base64",
                            "media_type": media_type,
                            "data": image_b64,
                        },
                    },
                    {
                        "type": "text",
                        "text": (
                            f"Please estimate the food portion in this image.\n"
                            f"Reference object present: {ref_description}.\n"
                            f"Meal slot: {meal_type}.\n"
                            f"Use the reference object to calibrate scale and estimate weight."
                        ),
                    },
                ],
            }
        ],
    )

    for block in response.content:
        if block.type == "tool_use" and block.name == "estimate_food_portion":
            result = dict(block.input)
            result.setdefault("alternatives", [])
            result.setdefault("reference_detected", False)
            result.setdefault("food_area_estimate", "")
            result.setdefault("reasoning", "")
            return result

    # Fallback
    return {
        "food_name": "Unknown food",
        "estimated_weight_g": 0,
        "weight_range_g": {"min": 0, "max": 0},
        "confidence": 0.0,
        "calories": 0,
        "protein_g": 0.0,
        "carbs_g": 0.0,
        "fat_g": 0.0,
        "fiber_g": 0.0,
        "reasoning": "Could not analyse the image. Please try again with a clearer photo.",
        "reference_detected": False,
        "food_area_estimate": "Unable to estimate",
        "alternatives": [],
    }
