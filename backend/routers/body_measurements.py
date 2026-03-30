"""
/body-measurements — Log and retrieve body measurements.

POST   /body-measurements          — log a new measurement
GET    /body-measurements          — list measurements (newest first)
GET    /body-measurements/latest   — latest snapshot
DELETE /body-measurements/{id}     — delete a measurement
"""

from __future__ import annotations

from datetime import datetime, timezone
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, status
from supabase import Client

from database.supabase_client import get_current_user, get_supabase
from models.schemas import BodyMeasurementCreate, BodyMeasurementResponse

router = APIRouter()


def _add_whtr(row: dict) -> dict:
    """Compute waist-to-height ratio if both values are present."""
    waist = row.get("waist_cm")
    height = row.get("height_cm")
    if waist and height and float(height) > 0:
        row["whtr"] = round(float(waist) / float(height), 3)
    else:
        row["whtr"] = None
    return row


@router.post("", status_code=status.HTTP_201_CREATED, response_model=BodyMeasurementResponse)
async def log_measurement(
    body: BodyMeasurementCreate,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Log a new body measurement. All fields are optional — log what you have."""
    data = body.model_dump(exclude_none=True)

    # Must have at least one measurement
    measurement_fields = {"weight_kg", "height_cm", "waist_cm", "hip_cm", "chest_cm", "arm_cm", "body_fat_pct"}
    if not any(k in data for k in measurement_fields):
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail="At least one measurement field is required.",
        )

    data["user_id"] = str(user_id)
    data.setdefault("measured_at", datetime.now(timezone.utc).isoformat())

    # If height_cm not provided, try to pull from user profile
    if "height_cm" not in data:
        user_row = db.table("users").select("height_cm").eq("id", str(user_id)).single().execute()
        if user_row.data and user_row.data.get("height_cm"):
            data["height_cm"] = float(user_row.data["height_cm"])

    result = db.table("body_measurements").insert(data).execute()
    if not result.data:
        raise HTTPException(status_code=500, detail="Failed to save measurement")

    return _add_whtr(result.data[0])


@router.get("", response_model=list[BodyMeasurementResponse])
async def list_measurements(
    limit: int = 20,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Return body measurements for the current user, newest first."""
    result = (
        db.table("body_measurements")
        .select("*")
        .eq("user_id", str(user_id))
        .order("measured_at", desc=True)
        .limit(limit)
        .execute()
    )
    return [_add_whtr(row) for row in (result.data or [])]


@router.get("/latest", response_model=BodyMeasurementResponse | None)
async def get_latest_measurement(
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Return the most recent measurement, or null."""
    result = (
        db.table("body_measurements")
        .select("*")
        .eq("user_id", str(user_id))
        .order("measured_at", desc=True)
        .limit(1)
        .execute()
    )
    if not result.data:
        return None
    return _add_whtr(result.data[0])


@router.delete("/{measurement_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_measurement(
    measurement_id: str,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Delete a specific measurement."""
    result = (
        db.table("body_measurements")
        .delete()
        .eq("id", measurement_id)
        .eq("user_id", str(user_id))
        .execute()
    )
    if not result.data:
        raise HTTPException(status_code=404, detail="Measurement not found")
