"""
Smart nudge content engine — Claude-powered + pre-baked fallbacks.
Generates fun, culturally resonant Indian nutrition nudges.
"""
from __future__ import annotations

import os
import random
from datetime import date, datetime

import anthropic

from services.text_sanitizer import sanitize_for_api

_client = anthropic.AsyncAnthropic(api_key=os.environ["ANTHROPIC_API_KEY"])

# ── 2026 Festival Calendar ────────────────────────────────────────────────────

_FESTIVAL_CALENDAR_2026 = [
    {"name": "Makar Sankranti",  "date": date(2026, 1, 14), "emoji": "🪁"},
    {"name": "Holi",             "date": date(2026, 3, 1),  "emoji": "🎨"},
    {"name": "Eid-ul-Fitr",      "date": date(2026, 3, 31), "emoji": "🌙"},
    {"name": "Navratri",         "date": date(2026, 4, 2),  "emoji": "🕉️"},
    {"name": "Eid-ul-Adha",      "date": date(2026, 6, 17), "emoji": "🌙"},
    {"name": "Onam",             "date": date(2026, 8, 27), "emoji": "🌸"},
    {"name": "Navratri (Sharad)", "date": date(2026, 10, 2), "emoji": "🕉️"},
    {"name": "Diwali",           "date": date(2026, 10, 19), "emoji": "🪔"},
    {"name": "Christmas",        "date": date(2026, 12, 25), "emoji": "🎄"},
]

def _days_to_festival(festival_date: date) -> int:
    return (festival_date - date.today()).days

def get_upcoming_festival(within_days: int = 7) -> dict | None:
    for f in _FESTIVAL_CALENDAR_2026:
        diff = _days_to_festival(f["date"])
        if 0 <= diff <= within_days:
            return {**f, "days_away": diff}
    return None


# ── Static Fallback Messages ──────────────────────────────────────────────────

_WATER_MESSAGES = [
    ("💧 Thirsty yet?",
     "You haven't logged water in a while. Fun fact: even 2% dehydration tanks your focus. Your chai doesn't count!"),
    ("🥤 Your kidneys are texting you",
     "They said: 'Please bro, just one glass.' Pro tip: keep a 1L bottle at your desk and finish it before your afternoon chai."),
    ("💧 Hydration check!",
     "Your skin, joints, and brain are forming a union demanding water rights. 1 glass = 30 sec. You've spent more time reading this."),
    ("🌊 Water time!",
     "Ancient Ayurveda tip that still holds: drink water 30 min before meals — it activates digestion AND reduces how much you eat. Win-win!"),
    ("💧 Sip sip!",
     "You know how you feel at 4 PM for no reason? That's often dehydration, not tiredness. Try 2 glasses now before reaching for chai."),
    ("🫗 Water o'clock",
     "Your metabolism runs on water. Skip it and fat-burning literally slows down. 1 glass, right now. Go!"),
]

_MORNING_MESSAGES = [
    ("☀️ Good morning, champion!",
     "Start with 2 glasses of water before anything else. Your liver just worked all night — it needs a rinse."),
    ("🌅 Rise and shine!",
     "Soak 5 almonds + 2 walnuts tonight → eat them tomorrow morning. Takes 10 seconds to set up, gives you 4g protein and brain fuel."),
    ("🍳 Breakfast window open!",
     "Skipping breakfast raises cortisol which stores belly fat. Not what you're going for. Even poha takes 5 mins — you've got this."),
    ("☀️ Morning fuel time",
     "Protein at breakfast = 30% less snacking by 4 PM. Eggs, dahi, paneer, or sprouts — pick one and you're set for the day."),
]

_EVENING_MESSAGES = [
    ("🌙 Evening check-in",
     "Quick 15-min walk after dinner tonight? Studies show it drops post-meal glucose by up to 22%. No gym needed."),
    ("🍵 Chai O'clock alert",
     "Your 4 PM chai is totally okay — but skip the biscuits and try 5 makhanas instead. Same crunch, 40% fewer calories."),
    ("🌆 Snack smart time",
     "Hunger at 5 PM is real and normal. Reach for: 1 fruit + handful of nuts OR roasted chana. Both under 200 kcal and actually filling."),
    ("🌙 Dinner in 2 hours",
     "Lighter dinner = better sleep + faster morning metabolism. Think: dal + sabzi + 1-2 rotis. Save biryani for weekends."),
]

_PROTEIN_MESSAGES = [
    ("💪 Protein nudge",
     "You're running behind on protein today. Quick fix: add 1 cup curd to dinner — that's 8g protein right there. Easiest upgrade."),
    ("🥩 Protein gap detected",
     "Tip: moong dal sprouts (30g dry) = 7g protein. Soak overnight, eat raw in the morning or add to salad. Dead easy."),
    ("🫘 Dal is calling",
     "Any dal at lunch or dinner = 8-12g protein per katori. Rajma and chana dal top the charts. Not bad for a humble legume!"),
]

_STREAK_MESSAGES = [
    ("🔥 You're on a roll!",
     "Days like this are how habits are built. Your future self is already thanking you. One more day and it gets even easier."),
    ("🏆 Streak in danger!",
     "You haven't logged today yet. Even logging a partial day keeps your streak alive. 2 mins, then back to your life."),
    ("⚡ Consistency = results",
     "Boring truth: 80% consistency beats 100% perfection every time. Keep showing up even on off days."),
]

_FESTIVE_TIPS = {
    "Diwali": [
        ("🪔 Diwali survival mode activated",
         "Rule of 2: max 2 sweets per sitting, then move away from the mithai box. Kaju katli > gulab jamun if you're choosing."),
        ("🪔 Pre-Diwali plan",
         "Save 150-200 kcal/day this week as a 'mithai fund'. That's 1,000 kcal buffer by Diwali — enough for 10 pieces of kaju katli guilt-free!"),
        ("🪔 During Diwali",
         "Eat dry fruit mixes before the sweets arrive. The healthy fat slows sugar absorption — less spike, less crash, more energy."),
    ],
    "Holi": [
        ("🎨 Holi food intel",
         "Gujiya = 185 kcal each. 2 max. Thandai (plain, no bhang) = 180 kcal. Skip one puri at lunch and you're balanced."),
        ("🎨 Holi morning move",
         "Have a protein-heavy breakfast before Holi events — eggs, paneer, or dahi. You'll snack 40% less on festival food."),
    ],
    "Navratri": [
        ("🕉️ Navratri tip",
         "Sabudana khichdi is 300+ kcal per katori. Balance with: lots of fruits, makhana snacks, and dahi. Fasting ≠ low calorie."),
        ("🕉️ Fasting fuel",
         "Makhana (foxnuts) during Navratri = the unsung hero. 30g = 106 kcal + 9g protein. Way better than another sabudana serving."),
    ],
    "Eid-ul-Fitr": [
        ("🌙 Eid Mubarak! Eat wisely",
         "After 30 days of fasting your stomach is smaller — listen to it. Eat slowly, stop at 80% full, and you'll actually enjoy more."),
        ("🌙 Eid food strategy",
         "Biryani is non-negotiable today. Balance it: skip the bread, have extra salad raita, walk 20 min after. Enjoy fully!"),
    ],
    "Onam": [
        ("🌸 Onam Sadhya awaits!",
         "26 dishes = ~1,200 kcal. It happens once a year. Enjoy every morsel. Just walk 30 min after and have a very light dinner."),
    ],
    "Christmas": [
        ("🎄 Christmas feast incoming",
         "Remove skin from roast chicken and save 80 kcal per piece. That's 1 extra Christmas cookie guilt-free!"),
    ],
}

_GENERAL_TIPS = [
    ("🎯 Did you know?",
     "Eating in smaller bowls (katori vs plate) reduces portion size by 20% without feeling deprived. Your brain gets fooled by visual fullness."),
    ("🫁 Breathe before binging",
     "Stressed eating? 5 deep breaths activate the parasympathetic nervous system — reduces cortisol, reduces cravings. Seriously, try it."),
    ("🌿 The 80/20 rule",
     "Eat nutritiously 80% of the time, enjoy freely 20%. That's 4-5 'good' meals and 1-2 'anything goes' meals per week. Sustainable forever."),
    ("🥗 Sabzi upgrade",
     "Cooking sabzi with 1 tsp ghee instead of 2-3 tsp oil saves ~100 kcal AND tastes better. Ghee has higher smoke point too."),
    ("⏰ The 20-minute rule",
     "It takes 20 minutes for your stomach to signal 'full' to your brain. Eat slowly. Put your phone down. Taste your food."),
    ("🌙 Dinner timing hack",
     "Eating dinner 3+ hours before bed improves sleep quality AND fat burning. 10 PM dinner? Try pushing it to 7:30 PM for 2 weeks."),
    ("💊 Vitamin D hack",
     "Most Indians are Vitamin D deficient. Morning sunlight (10-15 min, before 10 AM) is the only free supplement. No cream needed."),
    ("🫘 Soak your legumes",
     "Soaking rajma, chana, dal overnight reduces anti-nutrients by 50% and makes them 30% more digestible. Better protein absorption."),
    ("🚶 Post-meal walk > gym",
     "A 15-min walk after each meal is more effective at controlling blood sugar than a 45-min walk once a day. Easier too!"),
    ("🥛 Curd timing",
     "Avoid curd at night (Ayurvedic wisdom + modern science agree). Best time: with lunch. Room temperature, not straight from fridge."),
]


# ── Claude-powered Personalized Nudge ────────────────────────────────────────

_NUDGE_TOOL = {
    "name": "generate_nudge",
    "description": "Generate a personalized, fun nutrition nudge for an Indian user",
    "input_schema": {
        "type": "object",
        "properties": {
            "title": {"type": "string", "description": "Short, punchy notification title (max 50 chars). Use emoji. Make it fun."},
            "body":  {"type": "string", "description": "1-2 sentence notification body with the tip/trick. Specific, actionable, culturally resonant. Max 140 chars. No generic advice."},
            "cta":   {"type": "string", "description": "Short call-to-action (max 20 chars), e.g. 'Log it now', 'Drink up!', 'Start timer'"},
        },
        "required": ["title", "body", "cta"],
    },
}

async def generate_personalized_nudge(
    nudge_type: str,
    user_context: dict,
) -> dict:
    """
    Generate a personalized nudge using Claude.
    nudge_type: "water", "meal", "protein", "exercise", "festival", "morning", "evening", "streak"
    user_context: {name, calories_today, calories_goal, protein_today, protein_goal,
                   water_glasses, water_goal, streak_days, festival_in_days, festival_name}
    """
    name = user_context.get("name", "friend")
    cal_today = user_context.get("calories_today", 0)
    cal_goal  = user_context.get("calories_goal", 1800)
    cal_remaining = cal_goal - cal_today
    protein_today = user_context.get("protein_today", 0)
    protein_goal  = user_context.get("protein_goal", 60)
    water_glasses = user_context.get("water_glasses", 0)
    water_goal    = user_context.get("water_goal", 8)
    streak        = user_context.get("streak_days", 0)
    festival_name = user_context.get("festival_name", "")
    festival_days = user_context.get("festival_in_days", 0)
    hour = datetime.now().hour

    context_str = f"""
User: {name}
Time: {hour}:00
Calories today: {cal_today}/{cal_goal} ({cal_remaining} remaining)
Protein today: {protein_today}g / {protein_goal}g target
Water: {water_glasses} / {water_goal} glasses today
Streak: {streak} days logging
Nudge type: {nudge_type}
{"Festival context: " + festival_name + " in " + str(festival_days) + " days" if festival_name else ""}
"""

    type_instructions = {
        "water": "User hasn't logged water in 2+ hours. Create a fun, slightly dramatic water reminder. Reference chai culture (chai doesn't count for hydration!). Include a specific trick.",
        "protein": f"User is {protein_goal - protein_today:.0f}g short of protein target. Suggest a specific easy Indian food fix.",
        "festival": f"Festival '{festival_name}' is {festival_days} days away. Give a smart calorie-saving tip specific to this festival's food.",
        "morning": "Morning wake-up nudge. Encourage a protein-rich Indian breakfast with a specific suggestion.",
        "evening": "Evening nudge at dinner time. Suggest a light, healthy Indian dinner option or post-meal walk.",
        "streak": "User has a good streak going. Motivate them to keep it up without being preachy.",
        "meal": "User hasn't logged a meal in a while. Encourage logging with a fun reminder about why consistency matters.",
        "exercise": "Nudge to do a quick exercise — suggest something Indian and accessible like surya namaskar or post-meal walk.",
    }

    system = (
        "You generate short, fun, witty health nudge notifications for Indian users. "
        "Be warm but never preachy. Use Indian food references, chai culture, festivals. "
        "Include a specific actionable tip — never generic advice. "
        "Max title: 50 chars with emoji. Max body: 140 chars. Be conversational, not clinical."
    )

    instruction = type_instructions.get(nudge_type, "Give a general healthy Indian diet tip.")

    try:
        response = await _client.messages.create(
            model="claude-haiku-4-5-20251001",  # Use Haiku for cost efficiency on notifications
            max_tokens=256,
            system=system,
            tools=[_NUDGE_TOOL],
            tool_choice={"type": "any"},
            messages=[{"role": "user", "content": sanitize_for_api(f"{context_str}\n\nInstruction: {instruction}")}],
        )
        for block in response.content:
            if block.type == "tool_use" and block.name == "generate_nudge":
                return block.input
    except Exception:
        pass  # Fall through to static fallback

    # Static fallback
    return _get_static_fallback(nudge_type, festival_name)


def _get_static_fallback(nudge_type: str, festival_name: str = "") -> dict:
    if nudge_type == "water":
        title, body = random.choice(_WATER_MESSAGES)
        return {"title": title, "body": body, "cta": "Log water"}
    if nudge_type == "morning":
        title, body = random.choice(_MORNING_MESSAGES)
        return {"title": title, "body": body, "cta": "Log breakfast"}
    if nudge_type == "evening":
        title, body = random.choice(_EVENING_MESSAGES)
        return {"title": title, "body": body, "cta": "Log dinner"}
    if nudge_type == "protein":
        title, body = random.choice(_PROTEIN_MESSAGES)
        return {"title": title, "body": body, "cta": "Log food"}
    if nudge_type == "festival" and festival_name in _FESTIVE_TIPS:
        title, body = random.choice(_FESTIVE_TIPS[festival_name])
        return {"title": title, "body": body, "cta": "See guide"}
    if nudge_type == "streak":
        title, body = random.choice(_STREAK_MESSAGES)
        return {"title": title, "body": body, "cta": "Keep going!"}

    title, body = random.choice(_GENERAL_TIPS)
    return {"title": title, "body": body, "cta": "Got it!"}
