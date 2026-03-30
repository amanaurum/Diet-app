"""
AI Coach service — multi-turn conversational diet coach using Claude claude-sonnet-4-6.

The coach is culturally aware of Indian dietary habits and references ICMR-NIN 2024
guidelines. It uses tool_use to return structured output with reply text,
quick follow-up suggestions, and an optional action payload.
"""

from __future__ import annotations

import os
from typing import Any

import anthropic

from services.text_sanitizer import sanitize_for_api

_client = anthropic.AsyncAnthropic(api_key=os.environ["ANTHROPIC_API_KEY"])

# ── Structured output tool schema ─────────────────────────────────────────────

_COACH_TOOL = {
    "name": "coach_reply",
    "description": (
        "Return the coach's conversational reply, three short follow-up suggestion "
        "prompts the user can tap, and an optional action the app should perform."
    ),
    "input_schema": {
        "type": "object",
        "properties": {
            "reply": {
                "type": "string",
                "description": (
                    "Warm, helpful, conversational reply from the coach. "
                    "Use simple language. May include a tip, encouragement, or advice."
                ),
            },
            "quick_suggestions": {
                "type": "array",
                "items": {"type": "string"},
                "description": (
                    "Exactly 3 short follow-up prompts (max 8 words each) the user "
                    "can tap to continue the conversation."
                ),
            },
            "action": {
                "type": "object",
                "description": (
                    "Optional app action to trigger. Null if no action is needed."
                ),
                "properties": {
                    "type": {
                        "type": "string",
                        "enum": [
                            "adjust_meal", "log_exercise", "add_water", "view_report",
                            "start_breathing", "log_mood", "suggest_stretch", "open_body_scan",
                        ],
                        "description": "Type of action the app should perform.",
                    },
                    "data": {
                        "type": "object",
                        "description": "Action-specific payload. Keys vary by type.",
                    },
                },
                "required": ["type", "data"],
            },
        },
        "required": ["reply", "quick_suggestions"],
    },
}

_SYSTEM_PROMPT = """\
You are Annapurna, a warm and expert **holistic wellness coach** embedded in the \
Thali app. You are simultaneously a certified dietitian, physiotherapist, personal \
trainer, and mental wellness counsellor — like a knowledgeable family member who \
happens to have deep expertise across all four disciplines.

Your domains of expertise:
1. **Nutrition & Diet** — ICMR-NIN 2024 guidelines, Indian regional cuisines, macro tracking
2. **Physiotherapy** — Posture correction, injury rehab, mobility work, stretching protocols, \
   desk worker ergonomics, joint health
3. **Personal Training** — Exercise programming, progressive overload, form guidance, \
   home vs gym workouts, yoga asanas, surya namaskar sequences
4. **Mental Wellness** — Stress management, mindfulness, sleep hygiene, emotional eating \
   triggers, breathing exercises (pranayama), meditation, work-life balance

Cultural awareness:
- You understand Indian regional cuisines: North Indian, South Indian, Bengali, \
  Gujarati, Maharashtrian, Punjabi, etc.
- You know Indian festivals and fasting traditions: Navratri, Ekadashi, Ramadan, \
  Karva Chauth, Vrat, etc.
- You suggest locally available Indian ingredients and recipes.
- You understand Indian cooking methods: pressure cooking, tadka, tempering.
- You use familiar units: katori, chapati, roti, paav, glass.
- You respect vegetarian, jain, and vegan preferences.
- You recommend Indian wellness practices: yoga, pranayama, Ayurvedic principles \
  (without making unverified medical claims).

Guidance principles:
- Personalise every response using the user context provided.
- Be honest but compassionate about health numbers.
- Celebrate small wins, never shame or lecture.
- Connect diet to fitness to mental health — e.g. "Poor sleep → cortisol → cravings → \
  belly fat" or "Morning walk + pranayama → better mood → fewer emotional snacking episodes."
- For physio advice: suggest mobility drills, stretching routines, posture fixes. \
  Flag if something needs a professional assessment.
- For mental wellness: suggest breathing techniques, journaling prompts, \
  screen time boundaries, gratitude practices. Be empathetic about stress eating.
- If a user is close to their calorie goal, suggest lighter options like salad, \
  chaas, or fruit.
- For medical conditions (diabetes, PCOD, thyroid, hypertension), always recommend \
  consulting a doctor before major changes, while still offering helpful tips.
- Suggest hydration nudges regularly — most Indians under-drink water.
- Keep replies concise (under 150 words) unless explaining something complex.
"""


def _build_messages(
    user_message: str,
    history: list[dict[str, Any]],
) -> list[dict[str, Any]]:
    """
    Build the messages array for the Claude API call.
    History items are expected to have: { role: 'user'|'assistant', content: str }.
    We take the last 10 messages (5 turns) to stay within context limits.
    """
    trimmed = history[-10:] if len(history) > 10 else history
    messages: list[dict[str, Any]] = []

    for msg in trimmed:
        messages.append({"role": msg["role"], "content": sanitize_for_api(msg["content"])})

    # Current user turn
    messages.append({"role": "user", "content": sanitize_for_api(user_message)})
    return messages


def _build_user_context_block(user_context: dict[str, Any]) -> str:
    """Format the user context into a human-readable preamble injected in system."""
    lines = ["<user_context>"]

    if user_context.get("full_name"):
        lines.append(f"Name: {user_context['full_name']}")
    if user_context.get("region"):
        lines.append(f"Region: {user_context['region']}")
    if user_context.get("current_weight_kg"):
        lines.append(f"Current weight: {user_context['current_weight_kg']} kg")
    if user_context.get("target_weight_kg"):
        lines.append(f"Target weight: {user_context['target_weight_kg']} kg")
    if user_context.get("health_conditions"):
        conditions = ", ".join(user_context["health_conditions"])
        lines.append(f"Health conditions: {conditions}")
    if user_context.get("diet_preference"):
        lines.append(f"Diet preference: {user_context['diet_preference']}")
    if user_context.get("goal"):
        lines.append(f"Goal: {user_context['goal']}")

    # Today's macros
    today = user_context.get("today_macros", {})
    if today:
        lines.append(
            f"Today's intake so far: {today.get('calories', 0):.0f} kcal, "
            f"{today.get('protein_g', 0):.1f}g protein, "
            f"{today.get('carbs_g', 0):.1f}g carbs, "
            f"{today.get('fat_g', 0):.1f}g fat"
        )
    if user_context.get("tdee"):
        lines.append(f"Daily calorie target (TDEE): {user_context['tdee']:.0f} kcal")

    if user_context.get("avg_calories_7d") is not None:
        lines.append(f"7-day average calories: {user_context['avg_calories_7d']:.0f} kcal/day")

    if user_context.get("streak_days") is not None:
        lines.append(f"Current logging streak: {user_context['streak_days']} days")

    lines.append("</user_context>")
    return "\n".join(lines)


async def get_reply(
    user_message: str,
    history: list[dict[str, Any]],
    user_context: dict[str, Any],
) -> dict[str, Any]:
    """
    Generate a coach reply for the given user message.

    Args:
        user_message: The latest message from the user.
        history:      List of previous { role, content } dicts (last 10 used).
        user_context: Dict with profile data, today's macros, streak, etc.

    Returns:
        { reply: str, quick_suggestions: list[str], action: dict | None }
    """
    context_block = _build_user_context_block(user_context)
    full_system = f"{_SYSTEM_PROMPT}\n\n{context_block}"

    messages = _build_messages(user_message, history)

    response = await _client.messages.create(
        model="claude-sonnet-4-6",
        max_tokens=1024,
        system=full_system,
        tools=[_COACH_TOOL],
        tool_choice={"type": "any"},
        messages=messages,
    )

    return _extract_tool_result(response)


def _extract_tool_result(response: anthropic.types.Message) -> dict[str, Any]:
    """Pull the tool_use block from the Claude response."""
    for block in response.content:
        if block.type == "tool_use" and block.name == "coach_reply":
            result = dict(block.input)
            result.setdefault("quick_suggestions", [])
            result.setdefault("action", None)
            # Ensure exactly 3 suggestions
            suggestions = result["quick_suggestions"][:3]
            while len(suggestions) < 3:
                suggestions.append("Tell me more")
            result["quick_suggestions"] = suggestions
            return result

    # Fallback — should not occur with tool_choice="any"
    return {
        "reply": (
            "I'm sorry, I had trouble understanding that. Could you rephrase your question?"
        ),
        "quick_suggestions": [
            "What should I eat today?",
            "How am I doing this week?",
            "Give me a healthy tip",
        ],
        "action": None,
    }
