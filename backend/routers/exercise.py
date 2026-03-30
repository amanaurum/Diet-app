"""
/exercise — Log and retrieve exercise sessions.

GET  /exercise/list
POST /exercise/log
GET  /exercise/today
GET  /exercise/history
"""

from __future__ import annotations

from datetime import date, datetime, timezone
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, Query, status
from pydantic import BaseModel, Field
from supabase import Client

from database.supabase_client import get_current_user, get_supabase
from services.exercise_db import calculate_calories, get_all_exercises

router = APIRouter()


# ── Request / Response models ─────────────────────────────────────────────────

class ExerciseLogCreate(BaseModel):
    exercise_name: str
    duration_min: int = Field(gt=0, le=480)
    logged_at: datetime | None = None


class ExerciseLogResponse(BaseModel):
    id: str
    user_id: str
    exercise_name: str
    duration_min: int
    calories_burned: int
    logged_at: datetime
    created_at: datetime


class ExerciseLogResult(BaseModel):
    calories_burned: int
    exercise_name: str
    duration_min: int


class TodayExerciseResponse(BaseModel):
    date: date
    total_calories_burned: int
    logs: list[ExerciseLogResponse]


# ── Helpers ───────────────────────────────────────────────────────────────────

def _day_range(target_date: date) -> tuple[str, str]:
    start = datetime(target_date.year, target_date.month, target_date.day, 0, 0, 0, tzinfo=timezone.utc)
    end = datetime(target_date.year, target_date.month, target_date.day, 23, 59, 59, tzinfo=timezone.utc)
    return start.isoformat(), end.isoformat()


def _get_user_weight(user_id: UUID, db: Client) -> float:
    """Fetch the user's current weight; default to 65 kg if not set."""
    result = (
        db.table("users")
        .select("current_weight_kg")
        .eq("id", str(user_id))
        .single()
        .execute()
    )
    if result.data and result.data.get("current_weight_kg"):
        return float(result.data["current_weight_kg"])
    return 65.0  # sensible Indian adult default


# ── Routes ────────────────────────────────────────────────────────────────────

@router.get("/list")
async def list_exercises(
    user_id: UUID = Depends(get_current_user),
):
    """Return all exercises in the database sorted by category."""
    return get_all_exercises()


@router.post("/log", response_model=ExerciseLogResult, status_code=status.HTTP_201_CREATED)
async def log_exercise(
    body: ExerciseLogCreate,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Log an exercise session; calories are calculated from MET × user weight."""
    from services.exercise_db import EXERCISE_DB

    if body.exercise_name not in EXERCISE_DB:
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail=f"Unknown exercise '{body.exercise_name}'. Call GET /exercise/list for options.",
        )

    weight_kg = _get_user_weight(user_id, db)
    calories_burned = calculate_calories(body.exercise_name, body.duration_min, weight_kg)

    row = {
        "user_id": str(user_id),
        "exercise_name": body.exercise_name,
        "duration_min": body.duration_min,
        "calories_burned": calories_burned,
        "logged_at": (body.logged_at or datetime.now(timezone.utc)).isoformat(),
    }
    result = db.table("exercise_logs").insert(row).execute()
    if not result.data:
        raise HTTPException(status_code=500, detail="Failed to save exercise log")

    return ExerciseLogResult(
        calories_burned=calories_burned,
        exercise_name=body.exercise_name,
        duration_min=body.duration_min,
    )


@router.get("/today", response_model=TodayExerciseResponse)
async def today_exercises(
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Return today's exercise logs with total calories burned."""
    today = date.today()
    day_start, day_end = _day_range(today)

    result = (
        db.table("exercise_logs")
        .select("*")
        .eq("user_id", str(user_id))
        .gte("logged_at", day_start)
        .lte("logged_at", day_end)
        .order("logged_at")
        .execute()
    )
    logs = result.data or []
    total_calories = sum(r["calories_burned"] for r in logs)

    return TodayExerciseResponse(
        date=today,
        total_calories_burned=total_calories,
        logs=logs,
    )


@router.get("/history")
async def exercise_history(
    days: int = Query(default=7, ge=1, le=90),
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Return exercise logs for the last N days."""
    from datetime import timedelta

    end_dt = datetime.now(timezone.utc)
    start_dt = end_dt - timedelta(days=days)

    result = (
        db.table("exercise_logs")
        .select("*")
        .eq("user_id", str(user_id))
        .gte("logged_at", start_dt.isoformat())
        .lte("logged_at", end_dt.isoformat())
        .order("logged_at", desc=True)
        .execute()
    )
    logs = result.data or []
    total_calories = sum(r["calories_burned"] for r in logs)

    return {
        "days": days,
        "total_calories_burned": total_calories,
        "logs": logs,
    }
