"""
WhatsApp bot logic — handles incoming Twilio messages and returns reply text.

Two message types:
  1. Photo messages  → identify food via Claude vision, auto-log to meal_logs
  2. Text messages   → parse Hindi/English/Hinglish food text, handle commands
"""

from __future__ import annotations

import base64
from datetime import date, datetime, timezone
from typing import Any

import httpx

from database.supabase_client import supabase_admin
from services.ai_scan import scan_food_image, scan_food_url
from services.hindi_nlp import parse_hindi_food_text

# ── Constants ─────────────────────────────────────────────────────────────────

_THALI_SIGNUP_URL = "https://thali.app/signup"

# Default calorie goal used when user profile TDEE is unavailable
_DEFAULT_CALORIE_GOAL = 1800

# 250 ml per glass
_ML_PER_GLASS = 250


# ── Public entry point ────────────────────────────────────────────────────────

async def handle_whatsapp_message(
    from_number: str,
    body: str,
    media_url: str | None,
    media_content_type: str | None,
) -> str:
    """
    Central dispatcher for WhatsApp messages.

    Args:
        from_number:        Twilio sender number, e.g. "whatsapp:+919876543210"
        body:               Text body of the message (may be empty for photo-only messages)
        media_url:          Twilio media URL when the user sent an image
        media_content_type: MIME type of the attached media (e.g. "image/jpeg")

    Returns:
        Reply text to send back via TwiML.
    """
    # Normalise number: strip "whatsapp:" prefix if present
    phone = from_number.replace("whatsapp:", "").strip()

    user = _lookup_user(phone)

    if media_url:
        return await _handle_photo(user, phone, media_url, media_content_type or "image/jpeg")

    text = (body or "").strip()
    return await _handle_text(user, phone, text)


# ── Photo handling ────────────────────────────────────────────────────────────

async def _handle_photo(
    user: dict | None,
    phone: str,
    media_url: str,
    media_content_type: str,
) -> str:
    if user is None:
        return _no_account_message()

    # Attempt to use URL-based scan first; fall back to downloading + base64
    try:
        scan = await scan_food_url(media_url, meal_type="lunch")
    except Exception:
        try:
            image_b64, actual_type = await _download_image(media_url)
            scan = await scan_food_image(image_b64, actual_type or media_content_type, meal_type="lunch")
        except Exception as exc:
            return f"Sorry, I couldn't analyse that photo. Please try again with a clearer image. ({exc})"

    # Auto-log to meal_logs
    meal_log = _log_meal_from_scan(user["id"], scan, meal_type="lunch")

    # Build daily totals for footer
    totals = _get_today_totals(user["id"])
    calorie_goal = int(user.get("tdee") or _DEFAULT_CALORIE_GOAL)
    water_glasses = totals["water_ml"] // _ML_PER_GLASS

    reply = (
        f"Detected: *{scan['food_name']}*\n\n"
        f"Nutrition ({scan['serving_description']}):\n"
        f"{scan['calories']} kcal | {scan['protein_g']}g protein\n"
        f"{scan['carbs_g']}g carbs | {scan['fat_g']}g fat\n\n"
        f"Logged to your lunch!\n"
        f"Reply *change* to adjust portion or *undo* to cancel."
    )

    if meal_log:
        reply += (
            f"\n\nToday so far: {int(totals['calories'])} / {calorie_goal} kcal\n"
            f"Water: {water_glasses}/8 glasses"
        )

    return reply


async def _download_image(url: str) -> tuple[str, str | None]:
    """Download an image from a URL and return (base64_string, content_type)."""
    async with httpx.AsyncClient(timeout=20.0) as client:
        resp = await client.get(url)
        resp.raise_for_status()
    content_type = resp.headers.get("content-type", "image/jpeg").split(";")[0].strip()
    image_b64 = base64.standard_b64encode(resp.content).decode()
    return image_b64, content_type


# ── Text handling ─────────────────────────────────────────────────────────────

_COMMANDS_TEXT = (
    "Thali WhatsApp Bot commands:\n\n"
    "- Send a *photo* of your food to log it instantly\n"
    "- Describe what you ate in Hindi or English\n"
    "  e.g. 'subah 2 paratha khaya' or 'had rice and dal'\n\n"
    "*today* / *aaj* - today's summary\n"
    "*undo* - delete last entry\n"
    "*calories* / *kitni calories* - today's calorie count\n"
    "*water N* / *paani N glass* - log N glasses of water\n"
    "*help* / *madad* - show this list"
)


async def _handle_text(user: dict | None, phone: str, text: str) -> str:
    if not text:
        return "Hi! Send a photo of your food or describe what you ate."

    lower = text.lower().strip()

    # ── Special commands ──────────────────────────────────────────────────────
    if lower in ("help", "madad"):
        return _COMMANDS_TEXT

    if lower in ("today", "aaj"):
        if user is None:
            return _no_account_message()
        return _build_daily_summary(user)

    if lower == "undo":
        if user is None:
            return _no_account_message()
        return _undo_last_entry(user["id"])

    if lower in ("calories", "kitni calories", "kitni calorie"):
        if user is None:
            return _no_account_message()
        totals = _get_today_totals(user["id"])
        calorie_goal = int(user.get("tdee") or _DEFAULT_CALORIE_GOAL)
        return (
            f"Today's calories: {int(totals['calories'])} / {calorie_goal} kcal\n"
            f"Protein: {totals['protein_g']:.1f}g | "
            f"Carbs: {totals['carbs_g']:.1f}g | "
            f"Fat: {totals['fat_g']:.1f}g"
        )

    # water N / paani N glass
    water_glasses = _parse_water_command(lower)
    if water_glasses is not None:
        if user is None:
            return _no_account_message()
        return _log_water(user["id"], water_glasses)

    # ── Food log via NLP ──────────────────────────────────────────────────────
    if user is None:
        return _no_account_message()

    parsed = await parse_hindi_food_text(text)
    if parsed is None:
        return (
            "I couldn't understand that. Try describing your food, e.g.:\n"
            "'subah 2 paratha khaya' or 'had dal chawal for lunch'\n\n"
            "Type *help* for all commands."
        )

    meal_type = parsed.get("meal_type") or _infer_meal_type_from_time()
    meal_log = _log_meal_from_parsed(user["id"], parsed, meal_type)

    totals = _get_today_totals(user["id"])
    calorie_goal = int(user.get("tdee") or _DEFAULT_CALORIE_GOAL)
    water_glasses_today = totals["water_ml"] // _ML_PER_GLASS

    quantity_str = f"{parsed['quantity']} {parsed['unit']}"
    calories_logged = int(meal_log.get("calories", 0)) if meal_log else 0
    protein_logged = float(meal_log.get("protein_g", 0)) if meal_log else 0.0

    reply = (
        f"Logged: *{parsed['food_name']}* ({quantity_str})\n"
        f"{calories_logged} kcal | {protein_logged:.1f}g protein\n\n"
        f"Today so far: {int(totals['calories'])} / {calorie_goal} kcal\n"
        f"Water: {water_glasses_today}/8 glasses"
    )
    return reply


# ── Helper: special commands ──────────────────────────────────────────────────

def _build_daily_summary(user: dict) -> str:
    totals = _get_today_totals(user["id"])
    calorie_goal = int(user.get("tdee") or _DEFAULT_CALORIE_GOAL)
    water_glasses = totals["water_ml"] // _ML_PER_GLASS

    return (
        f"*Today's Summary* ({date.today().strftime('%d %b %Y')})\n\n"
        f"Calories: {int(totals['calories'])} / {calorie_goal} kcal\n"
        f"Protein: {totals['protein_g']:.1f}g\n"
        f"Carbs: {totals['carbs_g']:.1f}g\n"
        f"Fat: {totals['fat_g']:.1f}g\n"
        f"Fiber: {totals['fiber_g']:.1f}g\n\n"
        f"Water: {water_glasses}/8 glasses ({totals['water_ml']}ml)\n\n"
        f"{'Great job staying on track!' if totals['calories'] <= calorie_goal else 'You have exceeded your calorie goal today.'}"
    )


def _undo_last_entry(user_id: str) -> str:
    result = (
        supabase_admin.table("meal_logs")
        .select("id, food_name")
        .eq("user_id", user_id)
        .order("created_at", desc=True)
        .limit(1)
        .execute()
    )
    if not result.data:
        return "No recent meal entries to undo."

    entry = result.data[0]
    supabase_admin.table("meal_logs").delete().eq("id", entry["id"]).execute()
    return f"Deleted: *{entry['food_name']}*. It has been removed from today's log."


def _log_water(user_id: str, glasses: int) -> str:
    amount_ml = glasses * _ML_PER_GLASS
    supabase_admin.table("water_logs").insert({
        "user_id": user_id,
        "amount_ml": amount_ml,
        "logged_at": datetime.now(timezone.utc).isoformat(),
    }).execute()

    totals = _get_today_totals(user_id)
    total_glasses = totals["water_ml"] // _ML_PER_GLASS
    return (
        f"Logged {glasses} glass{'es' if glasses != 1 else ''} of water ({amount_ml}ml)\n"
        f"Water today: {total_glasses}/8 glasses"
    )


def _parse_water_command(text: str) -> int | None:
    """
    Parse water/paani commands.
    Returns number of glasses, or None if not a water command.
    """
    import re

    # "water 3", "water 3 glasses", "paani 3 glass", "3 glass paani"
    pattern = r"(?:water|paani)\s+(\d+)|(\d+)\s*(?:glass(?:es)?)\s*(?:paani|water)?"
    match = re.search(pattern, text)
    if match:
        val = match.group(1) or match.group(2)
        if val:
            return max(1, int(val))
    return None


# ── Helper: DB operations ─────────────────────────────────────────────────────

def _lookup_user(phone: str) -> dict | None:
    """Look up a user by phone number using the admin client (bypasses RLS)."""
    result = (
        supabase_admin.table("users")
        .select("id, full_name, tdee, preferred_language")
        .eq("phone", phone)
        .limit(1)
        .execute()
    )
    if result.data:
        return result.data[0]
    return None


def _get_today_totals(user_id: str) -> dict[str, Any]:
    today = date.today()
    day_start = datetime(today.year, today.month, today.day, 0, 0, 0, tzinfo=timezone.utc)
    day_end = datetime(today.year, today.month, today.day, 23, 59, 59, tzinfo=timezone.utc)

    meals_result = (
        supabase_admin.table("meal_logs")
        .select("calories, protein_g, carbs_g, fat_g, fiber_g")
        .eq("user_id", user_id)
        .gte("logged_at", day_start.isoformat())
        .lte("logged_at", day_end.isoformat())
        .execute()
    )

    water_result = (
        supabase_admin.table("water_logs")
        .select("amount_ml")
        .eq("user_id", user_id)
        .gte("logged_at", day_start.isoformat())
        .lte("logged_at", day_end.isoformat())
        .execute()
    )

    logs = meals_result.data or []
    return {
        "calories": sum(r["calories"] for r in logs),
        "protein_g": sum(r["protein_g"] for r in logs),
        "carbs_g": sum(r["carbs_g"] for r in logs),
        "fat_g": sum(r["fat_g"] for r in logs),
        "fiber_g": sum(r["fiber_g"] for r in logs),
        "water_ml": sum(r["amount_ml"] for r in (water_result.data or [])),
    }


def _log_meal_from_scan(user_id: str, scan: dict, meal_type: str) -> dict | None:
    """Insert a meal_log row from AI scan result. Returns inserted row or None."""
    row = {
        "user_id": user_id,
        "meal_type": meal_type,
        "food_name": scan["food_name"],
        "quantity": 1.0,
        "unit": "serving",
        "cooking_style": "home_cooked",
        "calories": round(float(scan.get("calories", 0)), 2),
        "protein_g": round(float(scan.get("protein_g", 0)), 2),
        "carbs_g": round(float(scan.get("carbs_g", 0)), 2),
        "fat_g": round(float(scan.get("fat_g", 0)), 2),
        "fiber_g": round(float(scan.get("fiber_g", 0)), 2),
        "ai_scan_data": scan,
        "logged_at": datetime.now(timezone.utc).isoformat(),
    }
    result = supabase_admin.table("meal_logs").insert(row).execute()
    return result.data[0] if result.data else None


def _log_meal_from_parsed(user_id: str, parsed: dict, meal_type: str) -> dict | None:
    """
    Insert a meal_log row from NLP-parsed text.
    Nutrition values default to 0 — the app can refine later via food_items lookup.
    """
    row = {
        "user_id": user_id,
        "meal_type": meal_type,
        "food_name": parsed["food_name"],
        "quantity": float(parsed.get("quantity", 1)),
        "unit": parsed.get("unit", "serving"),
        "cooking_style": "home_cooked",
        "calories": 0.0,
        "protein_g": 0.0,
        "carbs_g": 0.0,
        "fat_g": 0.0,
        "fiber_g": 0.0,
        "ai_scan_data": {"source": "whatsapp_nlp", "parsed": parsed},
        "logged_at": datetime.now(timezone.utc).isoformat(),
    }
    result = supabase_admin.table("meal_logs").insert(row).execute()
    return result.data[0] if result.data else None


# ── Helper: misc ──────────────────────────────────────────────────────────────

def _no_account_message() -> str:
    return (
        f"I couldn't find your Thali account. "
        f"Sign up at {_THALI_SIGNUP_URL} and link your WhatsApp number to get started!"
    )


def _infer_meal_type_from_time() -> str:
    """Fallback meal type based on current IST hour."""
    # IST = UTC+5:30
    now_utc = datetime.now(timezone.utc)
    hour_ist = (now_utc.hour + 5) % 24 + (1 if now_utc.minute >= 30 else 0)

    if 5 <= hour_ist < 8:
        return "early_morning"
    if 8 <= hour_ist < 11:
        return "breakfast"
    if 11 <= hour_ist < 12:
        return "mid_morning"
    if 12 <= hour_ist < 15:
        return "lunch"
    if 15 <= hour_ist < 18:
        return "high_tea"
    if 18 <= hour_ist < 22:
        return "dinner"
    return "post_dinner"
