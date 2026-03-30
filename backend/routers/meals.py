"""
/meals — Meal log CRUD + daily summary + food search
"""

from __future__ import annotations

from datetime import date, datetime, timezone
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, Query, status
from supabase import Client

from database.supabase_client import get_current_user, get_supabase
from models.schemas import (
    DailySummaryResponse,
    FoodItemResponse,
    MealLogCreate,
    MealLogResponse,
    OkResponse,
)

router = APIRouter()


# ── Food search ───────────────────────────────────────────────────────────────

@router.get("/foods/search", response_model=list[FoodItemResponse])
async def search_foods(
    q: str = Query(min_length=2, description="Search query"),
    limit: int = Query(default=30, le=100),
    category: str | None = None,
    vegetarian_only: bool = False,
    db: Client = Depends(get_supabase),
):
    """Full-text + trigram search over food_items."""
    query = db.table("food_items").select(
        "id,name,name_hindi,category,subcategory,region,"
        "is_vegetarian,is_vegan,"
        "calories_per_100g,protein_per_100g,carbs_per_100g,fat_per_100g,fiber_per_100g,"
        "standard_serving_size_g,standard_serving_unit,standard_serving_description,"
        "calories_home_cooked,calories_restaurant,glycemic_index"
    )

    # Trigram-based partial match (case-insensitive)
    query = query.ilike("name", f"%{q}%")

    if category:
        query = query.eq("category", category)
    if vegetarian_only:
        query = query.eq("is_vegetarian", True)

    result = query.limit(limit).execute()
    return result.data or []


@router.get("/foods/{food_id}", response_model=FoodItemResponse)
async def get_food(
    food_id: UUID,
    db: Client = Depends(get_supabase),
):
    result = db.table("food_items").select("*").eq("id", str(food_id)).single().execute()
    if not result.data:
        raise HTTPException(status_code=404, detail="Food item not found")
    return result.data


# ── Meal logs ─────────────────────────────────────────────────────────────────

@router.post("/log", response_model=MealLogResponse, status_code=status.HTTP_201_CREATED)
async def log_meal(
    body: MealLogCreate,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    row = {
        "user_id": str(user_id),
        "meal_type": body.meal_type,
        "food_name": body.food_name,
        "food_item_id": str(body.food_item_id) if body.food_item_id else None,
        "quantity": body.quantity,
        "unit": body.unit,
        "cooking_style": body.cooking_style,
        "calories": round(body.calories, 2),
        "protein_g": round(body.protein_g, 2),
        "carbs_g": round(body.carbs_g, 2),
        "fat_g": round(body.fat_g, 2),
        "fiber_g": round(body.fiber_g, 2),
        "photo_url": body.photo_url,
        "ai_scan_data": body.ai_scan_data,
        "logged_at": (body.logged_at or datetime.now(timezone.utc)).isoformat(),
    }
    result = db.table("meal_logs").insert(row).execute()
    if not result.data:
        raise HTTPException(status_code=500, detail="Failed to save meal log")
    return result.data[0]


@router.get("/log/{log_id}", response_model=MealLogResponse)
async def get_log(
    log_id: UUID,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    result = (
        db.table("meal_logs")
        .select("*")
        .eq("id", str(log_id))
        .eq("user_id", str(user_id))
        .single()
        .execute()
    )
    if not result.data:
        raise HTTPException(status_code=404, detail="Log entry not found")
    return result.data


@router.delete("/log/{log_id}", response_model=OkResponse)
async def delete_log(
    log_id: UUID,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    result = (
        db.table("meal_logs")
        .delete()
        .eq("id", str(log_id))
        .eq("user_id", str(user_id))
        .execute()
    )
    if not result.data:
        raise HTTPException(status_code=404, detail="Log entry not found")
    return OkResponse()


# ── Daily summary ─────────────────────────────────────────────────────────────

@router.get("/summary/{log_date}", response_model=DailySummaryResponse)
async def daily_summary(
    log_date: date,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Aggregate all meal + water logs for a given UTC date."""
    day_start = datetime(log_date.year, log_date.month, log_date.day, 0, 0, 0, tzinfo=timezone.utc)
    day_end = datetime(log_date.year, log_date.month, log_date.day, 23, 59, 59, tzinfo=timezone.utc)

    meals_result = (
        db.table("meal_logs")
        .select("*")
        .eq("user_id", str(user_id))
        .gte("logged_at", day_start.isoformat())
        .lte("logged_at", day_end.isoformat())
        .order("logged_at")
        .execute()
    )

    water_result = (
        db.table("water_logs")
        .select("amount_ml")
        .eq("user_id", str(user_id))
        .gte("logged_at", day_start.isoformat())
        .lte("logged_at", day_end.isoformat())
        .execute()
    )

    logs = meals_result.data or []
    total_water = sum(r["amount_ml"] for r in (water_result.data or []))

    return DailySummaryResponse(
        date=log_date,
        total_calories=sum(r["calories"] for r in logs),
        total_protein_g=sum(r["protein_g"] for r in logs),
        total_carbs_g=sum(r["carbs_g"] for r in logs),
        total_fat_g=sum(r["fat_g"] for r in logs),
        total_fiber_g=sum(r["fiber_g"] for r in logs),
        total_water_ml=total_water,
        meal_logs=logs,
    )
