"""
AI meal planning service — generates a full-day Indian meal plan using Claude.

The plan is structured JSON with 7 meal slots, each containing:
  - 1-3 food items with names, quantities, and nutrition
  - Prep tips / substitutions
  - Total macros per meal
"""

from __future__ import annotations

import json
import os
from datetime import date

import anthropic

from services.text_sanitizer import sanitize_for_api

_client = anthropic.AsyncAnthropic(api_key=os.environ["ANTHROPIC_API_KEY"])

# ── Tool schema for structured plan output ────────────────────────────────────

_PLAN_TOOL = {
    "name": "generate_meal_plan",
    "description": "Generate a complete personalized Indian diet plan for one day.",
    "input_schema": {
        "type": "object",
        "properties": {
            "summary": {
                "type": "object",
                "properties": {
                    "total_calories": {"type": "integer"},
                    "total_protein_g": {"type": "number"},
                    "total_carbs_g": {"type": "number"},
                    "total_fat_g": {"type": "number"},
                    "total_fiber_g": {"type": "number"},
                    "total_water_ml": {"type": "integer"},
                    "coach_tip": {"type": "string"},
                },
                "required": ["total_calories", "total_protein_g", "total_carbs_g",
                             "total_fat_g", "total_fiber_g", "total_water_ml", "coach_tip"],
            },
            "meals": {
                "type": "array",
                "items": {
                    "type": "object",
                    "properties": {
                        "meal_type": {
                            "type": "string",
                            "enum": ["early_morning", "breakfast", "mid_morning",
                                     "lunch", "high_tea", "dinner", "post_dinner"],
                        },
                        "time_suggestion": {"type": "string"},
                        "total_calories": {"type": "integer"},
                        "items": {
                            "type": "array",
                            "items": {
                                "type": "object",
                                "properties": {
                                    "name": {"type": "string"},
                                    "quantity": {"type": "string"},
                                    "calories": {"type": "integer"},
                                    "protein_g": {"type": "number"},
                                    "carbs_g": {"type": "number"},
                                    "fat_g": {"type": "number"},
                                },
                                "required": ["name", "quantity", "calories",
                                             "protein_g", "carbs_g", "fat_g"],
                            },
                        },
                        "prep_tip": {"type": "string"},
                        "substitution": {"type": "string"},
                    },
                    "required": ["meal_type", "time_suggestion", "total_calories", "items"],
                },
            },
        },
        "required": ["summary", "meals"],
    },
}


def _build_system_prompt(profile: dict, plan_date: date) -> str:
    return f"""You are Priya, an expert Indian Registered Dietitian and nutrition coach.
You create personalized, culturally appropriate meal plans for Indian users.

Core principles:
1. Use locally available Indian ingredients and traditional recipes
2. Respect regional food culture (user's region: {profile.get('region', 'pan_india')})
3. Honor dietary preferences ({profile.get('diet_preference', 'vegetarian')})
4. Plan for Indian eating habits: light early morning, substantial breakfast, main meal at lunch
5. Account for Indian cooking methods (tempering/tadka adds 30–50 kcal per dish)
6. Use Indian portion units: 1 katori = 150ml, 1 roti = 30g, 1 cup = 240ml

Nutritional targets to hit:
- Daily calories: {profile.get('tdee', 2000)} kcal (adjust for {profile.get('goal', 'lose_weight')})
- Protein: at least {round(profile.get('current_weight_kg', 65) * 0.8, 0)}g/day
- Fiber: 25–35g/day (use dals, sabzi, fruits)
- Hydration: {max(2000, round(profile.get('current_weight_kg', 65) * 35))} ml water/day

Today's date: {plan_date.strftime('%A, %d %B %Y')}
"""


async def generate_meal_plan(
    profile: dict,
    plan_date: date,
    is_veg_day: bool = True,
    is_eating_out: bool = False,
    is_fasting: bool = False,
    fasting_type: str | None = None,
) -> dict:
    """
    Generate a full-day meal plan and return it as a dict.
    The dict is stored as JSONB in the meal_plans table.
    """
    conditions = []
    if is_veg_day:
        conditions.append("Today is a VEGETARIAN day — no meat, fish, or eggs.")
    else:
        conditions.append("Non-vegetarian items are allowed today.")

    if is_eating_out:
        conditions.append(
            "User will be eating out for at least one meal — "
            "suggest restaurant-friendly options and add 20-30% to restaurant meal calories."
        )

    if is_fasting:
        ftype = fasting_type or "general"
        conditions.append(
            f"User is observing a fast ({ftype}). "
            "Include only fasting-appropriate foods: fruits, milk, sabudana, kuttu, sendha namak, etc. "
            "Avoid regular grains and legumes unless allowed by the fasting type."
        )

    if profile.get("medical_conditions"):
        conditions.append(
            f"Medical conditions: {', '.join(profile['medical_conditions'])}. "
            "Avoid contraindicated foods and keep sodium < 1500mg if hypertension is listed."
        )

    if profile.get("allergies"):
        conditions.append(f"Allergies/intolerances: {', '.join(profile['allergies'])}. "
                          "Do NOT include any of these ingredients.")

    user_message = (
        f"Create a complete day meal plan for {plan_date.strftime('%A, %d %B')}.\n\n"
        f"User: {profile.get('full_name', 'User')}, "
        f"{profile.get('age')} years, {profile.get('gender')}, "
        f"{profile.get('current_weight_kg')} kg, "
        f"Goal: {profile.get('goal', 'lose_weight').replace('_', ' ')}, "
        f"Region: {profile.get('region', 'pan_india')}\n\n"
        + ("\n".join(f"• {c}" for c in conditions) if conditions else "• Standard healthy day")
        + "\n\nGenerate a culturally authentic, practical meal plan."
    )

    response = await _client.messages.create(
        model="claude-sonnet-4-6",
        max_tokens=4096,
        system=_build_system_prompt(profile, plan_date),
        tools=[_PLAN_TOOL],
        tool_choice={"type": "any"},
        messages=[{"role": "user", "content": sanitize_for_api(user_message)}],
    )

    for block in response.content:
        if block.type == "tool_use" and block.name == "generate_meal_plan":
            return dict(block.input)

    # Fallback: shouldn't happen with tool_choice="any"
    return {
        "summary": {
            "total_calories": 0,
            "total_protein_g": 0,
            "total_carbs_g": 0,
            "total_fat_g": 0,
            "total_fiber_g": 0,
            "total_water_ml": 2000,
            "coach_tip": "Plan generation failed. Please try again.",
        },
        "meals": [],
    }
