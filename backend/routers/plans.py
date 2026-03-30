"""
/plans — AI-generated Indian meal plans
"""

from __future__ import annotations

from datetime import date
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, status
from supabase import Client

from database.supabase_client import get_current_user, get_supabase
from models.schemas import MealPlanRequest, MealPlanResponse, OkResponse
from services.meal_planner import generate_meal_plan

router = APIRouter()


@router.post("/generate", response_model=MealPlanResponse, status_code=status.HTTP_201_CREATED)
async def create_meal_plan(
    body: MealPlanRequest,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Generate a personalized Indian meal plan for a given date."""
    # Load user profile for personalisation
    profile_result = db.table("users").select("*").eq("id", str(user_id)).single().execute()
    if not profile_result.data:
        raise HTTPException(status_code=404, detail="User profile not found. Complete onboarding first.")

    profile = profile_result.data

    # Generate via Claude API
    plan_data = await generate_meal_plan(
        profile=profile,
        plan_date=body.plan_date,
        is_veg_day=body.is_veg_day,
        is_eating_out=body.is_eating_out,
        is_fasting=body.is_fasting,
        fasting_type=body.fasting_type,
    )

    # Upsert (replace plan for the same date if regenerated)
    row = {
        "user_id": str(user_id),
        "plan_date": str(body.plan_date),
        "is_veg_day": body.is_veg_day,
        "is_eating_out": body.is_eating_out,
        "is_fasting": body.is_fasting,
        "fasting_type": body.fasting_type,
        "plan_data": plan_data,
    }
    result = db.table("meal_plans").upsert(row, on_conflict="user_id,plan_date").execute()
    if not result.data:
        raise HTTPException(status_code=500, detail="Failed to save meal plan")
    return result.data[0]


@router.get("/{plan_date}", response_model=MealPlanResponse)
async def get_meal_plan(
    plan_date: date,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    result = (
        db.table("meal_plans")
        .select("*")
        .eq("user_id", str(user_id))
        .eq("plan_date", str(plan_date))
        .single()
        .execute()
    )
    if not result.data:
        raise HTTPException(status_code=404, detail="No meal plan for this date")
    return result.data


@router.get("/", response_model=list[MealPlanResponse])
async def list_meal_plans(
    limit: int = 30,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    result = (
        db.table("meal_plans")
        .select("*")
        .eq("user_id", str(user_id))
        .order("plan_date", desc=True)
        .limit(limit)
        .execute()
    )
    return result.data or []


@router.delete("/{plan_date}", response_model=OkResponse)
async def delete_meal_plan(
    plan_date: date,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    result = (
        db.table("meal_plans")
        .delete()
        .eq("user_id", str(user_id))
        .eq("plan_date", str(plan_date))
        .execute()
    )
    if not result.data:
        raise HTTPException(status_code=404, detail="Meal plan not found")
    return OkResponse()
