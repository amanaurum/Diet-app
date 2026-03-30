"""
/nlp — Hindi/English/Hinglish food text parsing endpoints

POST /nlp/parse-food      — Parse text, return structured result (no logging)
POST /nlp/parse-and-log   — Parse text AND log to meal_logs if confidence is high
"""

from __future__ import annotations

from datetime import datetime, timezone
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, status
from pydantic import BaseModel
from supabase import Client

from database.supabase_client import get_admin_supabase, get_current_user, get_supabase
from services.hindi_nlp import parse_hindi_food_text

router = APIRouter()

# Minimum confidence required to auto-log from parse-and-log
_AUTO_LOG_CONFIDENCE_THRESHOLD = 0.7

# ── Request / Response models ─────────────────────────────────────────────────

class ParseFoodRequest(BaseModel):
    text: str


class ParseFoodResponse(BaseModel):
    parsed: bool
    food_name: str | None = None
    quantity: float | None = None
    unit: str | None = None
    meal_type: str | None = None
    confidence: float | None = None


class ParseAndLogRequest(BaseModel):
    text: str
    user_id: str


class ParseAndLogResponse(BaseModel):
    logged: bool
    meal_log_entry: dict | None = None
    reply: str


# ── Helpers ───────────────────────────────────────────────────────────────────

def _detect_language(text: str) -> str:
    """
    Heuristic language detection: returns 'hi' for Hindi-dominant text,
    'en' otherwise. Used to craft a reply in the same language.
    """
    hindi_markers = {
        "maine", "khaya", "kha", "pi", "tha", "thi", "mein", "aaj", "subah",
        "raat", "dopahar", "shaam", "aur", "ke", "baad", "baje", "paani",
        "chai", "nashta", "khana", "roti", "dal", "chawal",
    }
    words = set(text.lower().split())
    if words & hindi_markers:
        return "hi"
    return "en"


def _build_confirmation_reply(parsed: dict, logged: bool, language: str) -> str:
    """Build a friendly confirmation message."""
    food = parsed["food_name"]
    qty = parsed["quantity"]
    unit = parsed["unit"]

    if not logged:
        if language == "hi":
            return f"'{food}' samajh aaya, lekin log nahi ho paya. Please dobara try karein."
        return f"Understood '{food}', but could not log it. Please try again."

    if language == "hi":
        return (
            f"Log ho gaya: *{food}* ({qty} {unit})\n"
            f"Aaj ka record update ho gaya hai."
        )
    return (
        f"Logged: *{food}* ({qty} {unit})\n"
        f"Your daily log has been updated."
    )


def _lookup_food_nutrition(food_name: str, db: Client) -> dict | None:
    """
    Search food_items table for the food and return nutrition per standard serving.
    Returns None if not found.
    """
    result = (
        db.table("food_items")
        .select(
            "name, calories_per_100g, protein_per_100g, carbs_per_100g, "
            "fat_per_100g, fiber_per_100g, standard_serving_size_g, standard_serving_unit"
        )
        .ilike("name", f"%{food_name}%")
        .limit(1)
        .execute()
    )
    if result.data:
        return result.data[0]
    return None


def _calc_nutrition_for_quantity(
    food_item: dict,
    quantity: float,
) -> dict:
    """Scale per-100g values to the actual quantity × standard serving size."""
    serving_g = float(food_item.get("standard_serving_size_g") or 100)
    total_g = serving_g * quantity

    factor = total_g / 100.0
    return {
        "calories": round(float(food_item.get("calories_per_100g") or 0) * factor, 2),
        "protein_g": round(float(food_item.get("protein_per_100g") or 0) * factor, 2),
        "carbs_g": round(float(food_item.get("carbs_per_100g") or 0) * factor, 2),
        "fat_g": round(float(food_item.get("fat_per_100g") or 0) * factor, 2),
        "fiber_g": round(float(food_item.get("fiber_per_100g") or 0) * factor, 2),
    }


# ── POST /nlp/parse-food ──────────────────────────────────────────────────────

@router.post("/parse-food", response_model=ParseFoodResponse)
async def parse_food(
    body: ParseFoodRequest,
    user_id: UUID = Depends(get_current_user),
):
    """
    Parse a Hindi/English/Hinglish food description into a structured entry.
    Does NOT log to the database — use parse-and-log for that.
    """
    if not body.text.strip():
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail="text must not be empty",
        )

    parsed = await parse_hindi_food_text(body.text)

    if parsed is None:
        return ParseFoodResponse(parsed=False)

    return ParseFoodResponse(
        parsed=True,
        food_name=parsed["food_name"],
        quantity=parsed["quantity"],
        unit=parsed["unit"],
        meal_type=parsed.get("meal_type"),
        confidence=parsed["confidence"],
    )


# ── POST /nlp/parse-and-log ───────────────────────────────────────────────────

@router.post("/parse-and-log", response_model=ParseAndLogResponse)
async def parse_and_log(
    body: ParseAndLogRequest,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_admin_supabase),
    anon_db: Client = Depends(get_supabase),
):
    """
    Parse a food description and immediately log it to meal_logs if confidence >= 0.7.

    Nutrition lookup order:
      1. food_items table (exact match by name)
      2. Claude estimation from the scan result embedded in NLP parse (zeros if unavailable)

    Returns a friendly reply in the same language as the input.
    """
    if not body.text.strip():
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail="text must not be empty",
        )

    language = _detect_language(body.text)
    parsed = await parse_hindi_food_text(body.text)

    if parsed is None:
        return ParseAndLogResponse(
            logged=False,
            meal_log_entry=None,
            reply=(
                "Samajh nahi aaya. Dobara koshish karein, jaise: 'subah 2 paratha khaya'"
                if language == "hi"
                else "Could not understand. Try: 'had dal chawal for lunch'"
            ),
        )

    if parsed["confidence"] < _AUTO_LOG_CONFIDENCE_THRESHOLD:
        return ParseAndLogResponse(
            logged=False,
            meal_log_entry=None,
            reply=(
                f"'{parsed['food_name']}' samajh aaya lekin confidence kam hai "
                f"({parsed['confidence']:.0%}). Please aur detail mein batayein."
                if language == "hi"
                else (
                    f"Understood '{parsed['food_name']}' but confidence is low "
                    f"({parsed['confidence']:.0%}). Please be more specific."
                )
            ),
        )

    # ── Nutrition lookup ──────────────────────────────────────────────────────
    meal_type = parsed.get("meal_type") or "lunch"
    quantity = float(parsed.get("quantity", 1))

    food_item = _lookup_food_nutrition(parsed["food_name"], anon_db)
    if food_item:
        nutrition = _calc_nutrition_for_quantity(food_item, quantity)
    else:
        # No DB match — log zeros; the app can trigger a scan for better values
        nutrition = {"calories": 0.0, "protein_g": 0.0, "carbs_g": 0.0, "fat_g": 0.0, "fiber_g": 0.0}

    row = {
        "user_id": body.user_id,
        "meal_type": meal_type,
        "food_name": parsed["food_name"],
        "quantity": quantity,
        "unit": parsed.get("unit", "serving"),
        "cooking_style": "home_cooked",
        "calories": nutrition["calories"],
        "protein_g": nutrition["protein_g"],
        "carbs_g": nutrition["carbs_g"],
        "fat_g": nutrition["fat_g"],
        "fiber_g": nutrition["fiber_g"],
        "ai_scan_data": {
            "source": "nlp_parse",
            "parsed": parsed,
            "food_db_match": food_item is not None,
        },
        "logged_at": datetime.now(timezone.utc).isoformat(),
    }

    result = db.table("meal_logs").insert(row).execute()
    if not result.data:
        return ParseAndLogResponse(
            logged=False,
            meal_log_entry=None,
            reply=(
                "Log mein error aaya. Please dobara try karein."
                if language == "hi"
                else "Failed to save the log entry. Please try again."
            ),
        )

    log_entry = result.data[0]
    reply = _build_confirmation_reply(parsed, logged=True, language=language)

    return ParseAndLogResponse(
        logged=True,
        meal_log_entry=log_entry,
        reply=reply,
    )
