"""
/wearables — Sync and query activity data from HealthKit, Health Connect, or manual entry.

POST   /wearables/sync              — push an activity snapshot from the device
GET    /wearables/activity          — activity logs for a date range (default last 7 days)
GET    /wearables/activity/today    — today's activity snapshot
GET    /wearables/summary/weekly    — weekly averages summary
"""

from __future__ import annotations

from datetime import date, datetime, timedelta, timezone
from typing import Literal, Optional
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, Query, status
from pydantic import BaseModel, Field
from supabase import Client

from database.supabase_client import get_current_user, get_supabase

router = APIRouter()

ActivitySource = Literal["healthkit", "health_connect", "manual"]


# ── Request models ────────────────────────────────────────────────────────────

class ActivitySyncRequest(BaseModel):
    date: date
    steps: Optional[int] = Field(default=None, ge=0)
    calories_burned: Optional[float] = Field(default=None, ge=0)
    active_minutes: Optional[int] = Field(default=None, ge=0)
    heart_rate_avg: Optional[int] = Field(default=None, ge=20, le=300)
    sleep_hours: Optional[float] = Field(default=None, ge=0, le=24)
    source: ActivitySource = "manual"


# ── Helpers ───────────────────────────────────────────────────────────────────

def _safe_avg(values: list) -> Optional[float]:
    non_null = [v for v in values if v is not None]
    if not non_null:
        return None
    return round(sum(non_null) / len(non_null), 2)


def _safe_sum(values: list) -> Optional[float]:
    non_null = [v for v in values if v is not None]
    if not non_null:
        return None
    return round(sum(non_null), 2)


# ── Routes ────────────────────────────────────────────────────────────────────

@router.post("/sync", status_code=status.HTTP_201_CREATED)
async def sync_activity(
    body: ActivitySyncRequest,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """
    Upsert a day's activity data from a wearable or manual entry.
    If an entry already exists for (user_id, date), it is overwritten so
    the client can push deltas throughout the day.
    """
    date_str = body.date.isoformat()

    existing = (
        db.table("activity_logs")
        .select("id")
        .eq("user_id", str(user_id))
        .eq("date", date_str)
        .execute()
    )

    row: dict = {
        "user_id": str(user_id),
        "date": date_str,
        "source": body.source,
        "synced_at": datetime.now(timezone.utc).isoformat(),
    }

    # Only include fields that were actually provided
    optional_fields = {
        "steps": body.steps,
        "calories_burned": body.calories_burned,
        "active_minutes": body.active_minutes,
        "heart_rate_avg": body.heart_rate_avg,
        "sleep_hours": body.sleep_hours,
    }
    for field, value in optional_fields.items():
        if value is not None:
            row[field] = value

    if not any(k in row for k in optional_fields):
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail="At least one activity metric is required.",
        )

    if existing.data:
        result = (
            db.table("activity_logs")
            .update(row)
            .eq("id", existing.data[0]["id"])
            .execute()
        )
    else:
        result = db.table("activity_logs").insert(row).execute()

    if not result.data:
        raise HTTPException(status_code=500, detail="Failed to save activity data")
    return result.data[0]


@router.get("/activity")
async def get_activity_logs(
    start_date: Optional[date] = Query(default=None, description="ISO date, defaults to 7 days ago"),
    end_date: Optional[date] = Query(default=None, description="ISO date, defaults to today"),
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Return activity logs for a date range, ordered oldest first."""
    today = date.today()
    resolved_end = end_date or today
    resolved_start = start_date or (today - timedelta(days=6))

    if resolved_start > resolved_end:
        raise HTTPException(status_code=422, detail="start_date must be before or equal to end_date")

    result = (
        db.table("activity_logs")
        .select("*")
        .eq("user_id", str(user_id))
        .gte("date", resolved_start.isoformat())
        .lte("date", resolved_end.isoformat())
        .order("date", desc=False)
        .execute()
    )
    return {
        "start_date": resolved_start.isoformat(),
        "end_date": resolved_end.isoformat(),
        "logs": result.data or [],
    }


@router.get("/activity/today")
async def get_today_activity(
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Return today's activity snapshot, or null if nothing has been synced yet."""
    today_str = date.today().isoformat()

    result = (
        db.table("activity_logs")
        .select("*")
        .eq("user_id", str(user_id))
        .eq("date", today_str)
        .execute()
    )

    if not result.data:
        return {"date": today_str, "data": None}

    return {"date": today_str, "data": result.data[0]}


@router.get("/summary/weekly")
async def get_weekly_summary(
    week_start: Optional[date] = Query(
        default=None,
        description="Monday of the target week (ISO date). Defaults to the current week's Monday.",
    ),
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """
    Compute a 7-day activity summary (Mon–Sun).
    Returns daily totals plus averages across days that have data.
    """
    today = date.today()
    # Default to the Monday of the current week
    resolved_start = week_start or (today - timedelta(days=today.weekday()))
    resolved_end = resolved_start + timedelta(days=6)

    result = (
        db.table("activity_logs")
        .select("date,steps,calories_burned,active_minutes,heart_rate_avg,sleep_hours,source")
        .eq("user_id", str(user_id))
        .gte("date", resolved_start.isoformat())
        .lte("date", resolved_end.isoformat())
        .order("date", desc=False)
        .execute()
    )

    logs = result.data or []

    # Aggregate
    steps_list = [r.get("steps") for r in logs]
    calories_list = [r.get("calories_burned") for r in logs]
    active_list = [r.get("active_minutes") for r in logs]
    hr_list = [r.get("heart_rate_avg") for r in logs]
    sleep_list = [r.get("sleep_hours") for r in logs]

    return {
        "week_start": resolved_start.isoformat(),
        "week_end": resolved_end.isoformat(),
        "days_with_data": len(logs),
        "totals": {
            "steps": _safe_sum(steps_list),
            "calories_burned": _safe_sum(calories_list),
            "active_minutes": _safe_sum(active_list),
        },
        "averages": {
            "steps": _safe_avg(steps_list),
            "calories_burned": _safe_avg(calories_list),
            "active_minutes": _safe_avg(active_list),
            "heart_rate_avg": _safe_avg(hr_list),
            "sleep_hours": _safe_avg(sleep_list),
        },
        "daily_logs": logs,
    }
