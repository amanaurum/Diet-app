"""
Hindi/English/Hinglish food text parser — uses Claude claude-sonnet-4-6 with tool_use
for structured output so callers always get a typed dict or None.
"""

from __future__ import annotations

import os

import anthropic

from services.text_sanitizer import sanitize_for_api

_client = anthropic.AsyncAnthropic(api_key=os.environ["ANTHROPIC_API_KEY"])

# ── Structured output schema (tool_use) ──────────────────────────────────────

_PARSE_TOOL = {
    "name": "parse_food_log",
    "description": (
        "Parse a Hindi/English/Hinglish food description into a structured log entry. "
        "Extract the food name, quantity, unit, meal type, and confidence score."
    ),
    "input_schema": {
        "type": "object",
        "properties": {
            "food_name": {
                "type": "string",
                "description": "English name of the food item (e.g. 'dal chawal', 'paratha', 'biryani')",
            },
            "quantity": {
                "type": "number",
                "description": "Numeric quantity eaten (e.g. 1, 2, 0.5)",
            },
            "unit": {
                "type": "string",
                "description": (
                    "Unit of measurement: 'plate', 'piece', 'cup', 'glass', 'bowl', "
                    "'katori', 'serving', 'roti', 'slice'"
                ),
            },
            "meal_type": {
                "type": "string",
                "enum": [
                    "early_morning", "breakfast", "mid_morning",
                    "lunch", "high_tea", "dinner", "post_dinner",
                    "post_workout",
                ],
                "description": (
                    "Inferred meal slot. Map: subah/morning/nashta → breakfast; "
                    "dopahar/2baje/lunch → lunch; shaam/4baje/chai time/3baje/evening → high_tea; "
                    "raat/dinner/khana/roti → dinner; gym ke baad/post workout → post_workout; "
                    "early morning/khali pet → early_morning. Leave absent if unclear."
                ),
            },
            "confidence": {
                "type": "number",
                "description": "Confidence score 0.0–1.0 that this parse is correct",
            },
            "notes": {
                "type": "string",
                "description": "Optional note about the entry (e.g. 'user mentioned dal AND roti separately')",
            },
        },
        "required": ["food_name", "quantity", "unit", "confidence"],
    },
}

_SYSTEM_PROMPT = """You are an expert at understanding Indian food descriptions written in
Hindi, English, or Hinglish (Hindi-English mix). Your task is to parse informal food log
messages into structured data.

Rules:
1. Always use the English transliteration for food_name (e.g. "dal chawal", not "दाल चावल").
2. Infer meal_type from time words:
   - subah / morning / nashta / 7baje / 8baje → breakfast
   - dopahar / lunch / 1baje / 2baje → lunch
   - shaam / 4baje / 5baje / chai time / evening → high_tea
   - raat / dinner / 8baje / 9baje / rat ka khana → dinner
   - gym ke baad / post workout / after gym → post_workout
   - khali pet / early / 6baje → early_morning
   - 3 baje → high_tea (afternoon snack)
3. If multiple foods are mentioned together (e.g. "roti aur dal"), combine as "roti + dal".
4. Default quantity is 1 if no number is mentioned.
5. Choose unit from: plate, piece, cup, glass, bowl, katori, serving, roti, slice.
6. Set confidence < 0.5 only if the text is completely unintelligible as a food description.
"""

_FEW_SHOT_EXAMPLES = """Examples of correct parsing:

Input: "aaj maine dal chawal khaya"
Output: food_name="dal chawal", quantity=1, unit="plate", meal_type="lunch", confidence=0.9

Input: "subah 2 paratha khaya"
Output: food_name="paratha", quantity=2, unit="piece", meal_type="breakfast", confidence=0.95

Input: "dinner mein biryani tha"
Output: food_name="biryani", quantity=1, unit="plate", meal_type="dinner", confidence=0.95

Input: "poha half cup"
Output: food_name="poha", quantity=0.5, unit="cup", confidence=0.85

Input: "3 baje chai pi"
Output: food_name="chai", quantity=1, unit="cup", meal_type="high_tea", confidence=0.9

Input: "gym ke baad protein shake"
Output: food_name="protein shake", quantity=1, unit="glass", meal_type="post_workout", confidence=0.9

Input: "I had 2 rotis and dal"
Output: food_name="roti + dal", quantity=1, unit="serving", confidence=0.85

Input: "shaam ko 1 apple khaya"
Output: food_name="apple", quantity=1, unit="piece", meal_type="high_tea", confidence=0.9

Input: "kal raat mujhe neend nahi aayi"
Output: confidence=0.1 (not a food description)

Now parse the user's message:
"""


async def parse_hindi_food_text(text: str) -> dict | None:
    """
    Parse Hindi/English/Hinglish food text into a structured log entry.

    Returns a dict with keys:
        food_name (str), quantity (float), unit (str),
        meal_type (str | None), confidence (float), notes (str | None)

    Returns None if confidence < 0.5 or parsing clearly fails.
    """
    response = await _client.messages.create(
        model="claude-sonnet-4-6",
        max_tokens=512,
        system=_SYSTEM_PROMPT,
        tools=[_PARSE_TOOL],
        tool_choice={"type": "any"},
        messages=[
            {
                "role": "user",
                "content": f"{_FEW_SHOT_EXAMPLES}\"{sanitize_for_api(text)}\"",
            }
        ],
    )

    for block in response.content:
        if block.type == "tool_use" and block.name == "parse_food_log":
            result = dict(block.input)
            result.setdefault("meal_type", None)
            result.setdefault("notes", None)
            result.setdefault("confidence", 0.7)

            if result["confidence"] < 0.5:
                return None

            return result

    # tool_choice="any" guarantees tool use; this is a safety fallback
    return None
