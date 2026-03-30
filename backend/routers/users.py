"""
/users — Profile CRUD + weight log
"""

from __future__ import annotations

from datetime import datetime, timezone
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, status
from supabase import Client

from database.supabase_client import get_admin_supabase, get_current_user, get_supabase
from models.schemas import (
    OkResponse,
    UserProfileCreate,
    UserProfileResponse,
    UserProfileUpdate,
    WeightLogCreate,
    WeightLogResponse,
)

router = APIRouter()


# ── Helpers ───────────────────────────────────────────────────────────────────

def _calc_bmr(gender: str, weight_kg: float, height_cm: float, age: int) -> float:
    """Mifflin-St Jeor BMR (kcal/day)."""
    base = 10 * weight_kg + 6.25 * height_cm - 5 * age
    return base + 5 if gender == "male" else base - 161


_ACTIVITY_MULTIPLIERS = {
    "sedentary": 1.2,
    "lightly_active": 1.375,
    "moderately_active": 1.55,
    "very_active": 1.725,
    "extra_active": 1.9,
}


def _calc_tdee(bmr: float, activity_level: str) -> float:
    return bmr * _ACTIVITY_MULTIPLIERS.get(activity_level, 1.375)


# ── Endpoints ─────────────────────────────────────────────────────────────────

@router.post("/profile", response_model=UserProfileResponse, status_code=status.HTTP_201_CREATED)
async def create_profile(
    body: UserProfileCreate,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_admin_supabase),
):
    """Create or replace a user profile. Called after onboarding."""
    bmr = _calc_bmr(body.gender, body.current_weight_kg, body.height_cm, body.age)
    tdee = _calc_tdee(bmr, body.activity_level)

    row = {
        "id": str(user_id),
        **body.model_dump(),
        "bmr": round(bmr, 2),
        "tdee": round(tdee, 2),
    }

    result = db.table("users").upsert(row).execute()
    if not result.data:
        raise HTTPException(status_code=500, detail="Failed to save profile")
    return result.data[0]


@router.get("/profile", response_model=UserProfileResponse)
async def get_profile(
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    result = db.table("users").select("*").eq("id", str(user_id)).single().execute()
    if not result.data:
        raise HTTPException(status_code=404, detail="Profile not found")
    return result.data


@router.patch("/profile", response_model=UserProfileResponse)
async def update_profile(
    body: UserProfileUpdate,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_admin_supabase),
):
    updates = body.model_dump(exclude_none=True)
    if not updates:
        raise HTTPException(status_code=400, detail="No fields to update")

    # Recalculate BMR/TDEE if any relevant field changed
    recalc_fields = {"current_weight_kg", "height_cm", "age", "activity_level", "gender"}
    if recalc_fields & set(updates.keys()):
        existing = db.table("users").select("*").eq("id", str(user_id)).single().execute()
        if not existing.data:
            raise HTTPException(status_code=404, detail="Profile not found")
        merged = {**existing.data, **updates}
        bmr = _calc_bmr(
            merged["gender"],
            merged["current_weight_kg"],
            merged["height_cm"],
            merged["age"],
        )
        updates["bmr"] = round(bmr, 2)
        updates["tdee"] = round(_calc_tdee(bmr, merged["activity_level"]), 2)

    result = db.table("users").update(updates).eq("id", str(user_id)).execute()
    if not result.data:
        raise HTTPException(status_code=404, detail="Profile not found")
    return result.data[0]


# ── Weight logs ───────────────────────────────────────────────────────────────

@router.post("/weight", response_model=WeightLogResponse, status_code=status.HTTP_201_CREATED)
async def log_weight(
    body: WeightLogCreate,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    row = {
        "user_id": str(user_id),
        "weight_kg": body.weight_kg,
        "note": body.note,
        "logged_at": (body.logged_at or datetime.now(timezone.utc)).isoformat(),
    }
    result = db.table("weight_logs").insert(row).execute()
    if not result.data:
        raise HTTPException(status_code=500, detail="Failed to save weight log")

    # Also update current_weight_kg on profile
    db.table("users").update({"current_weight_kg": body.weight_kg}).eq("id", str(user_id)).execute()
    return result.data[0]


@router.get("/weight", response_model=list[WeightLogResponse])
async def get_weight_history(
    limit: int = 90,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    result = (
        db.table("weight_logs")
        .select("*")
        .eq("user_id", str(user_id))
        .order("logged_at", desc=True)
        .limit(limit)
        .execute()
    )
    return result.data or []
