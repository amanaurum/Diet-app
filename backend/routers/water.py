"""
/water — Water intake logging
"""

from __future__ import annotations

from datetime import date, datetime, timezone
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, status
from supabase import Client

from database.supabase_client import get_current_user, get_supabase
from models.schemas import OkResponse, WaterLogCreate, WaterLogResponse

router = APIRouter()


@router.post("/log", response_model=WaterLogResponse, status_code=status.HTTP_201_CREATED)
async def log_water(
    body: WaterLogCreate,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    row = {
        "user_id": str(user_id),
        "amount_ml": body.amount_ml,
        "logged_at": (body.logged_at or datetime.now(timezone.utc)).isoformat(),
    }
    result = db.table("water_logs").insert(row).execute()
    if not result.data:
        raise HTTPException(status_code=500, detail="Failed to save water log")
    return result.data[0]


@router.get("/daily/{log_date}")
async def daily_water(
    log_date: date,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
) -> dict:
    day_start = datetime(log_date.year, log_date.month, log_date.day, 0, 0, 0, tzinfo=timezone.utc)
    day_end = datetime(log_date.year, log_date.month, log_date.day, 23, 59, 59, tzinfo=timezone.utc)

    result = (
        db.table("water_logs")
        .select("*")
        .eq("user_id", str(user_id))
        .gte("logged_at", day_start.isoformat())
        .lte("logged_at", day_end.isoformat())
        .order("logged_at")
        .execute()
    )

    logs = result.data or []
    return {
        "date": str(log_date),
        "total_ml": sum(r["amount_ml"] for r in logs),
        "entries": logs,
    }


@router.delete("/log/{log_id}", response_model=OkResponse)
async def delete_water_log(
    log_id: UUID,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    result = (
        db.table("water_logs")
        .delete()
        .eq("id", str(log_id))
        .eq("user_id", str(user_id))
        .execute()
    )
    if not result.data:
        raise HTTPException(status_code=404, detail="Log entry not found")
    return OkResponse()
