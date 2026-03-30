"""
/marketplace — Dietitian discovery, consultation booking, and reviews.

GET    /marketplace/dietitians                            — browse dietitians (paginated, filterable)
GET    /marketplace/dietitians/{dietitian_id}             — dietitian profile with reviews
POST   /marketplace/dietitians/{dietitian_id}/book        — book a consultation slot
GET    /marketplace/bookings                              — list current user's bookings
PUT    /marketplace/bookings/{booking_id}/cancel          — cancel a booking
POST   /marketplace/dietitians/{dietitian_id}/review      — leave a review
"""

from __future__ import annotations

from datetime import datetime, timezone
from typing import Optional
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, Query, status
from pydantic import BaseModel, Field
from supabase import Client

from database.supabase_client import get_current_user, get_supabase

router = APIRouter()

CANCELLABLE_STATUSES = {"pending", "confirmed"}


# ── Request models ────────────────────────────────────────────────────────────

class BookConsultationRequest(BaseModel):
    slot_time: datetime = Field(description="Desired consultation date/time (ISO 8601 with timezone)")
    notes: Optional[str] = Field(default=None, max_length=1000)


class ReviewRequest(BaseModel):
    stars: int = Field(ge=1, le=5)
    comment: Optional[str] = Field(default=None, max_length=2000)


# ── Helpers ───────────────────────────────────────────────────────────────────

def _avg_rating(reviews: list[dict]) -> Optional[float]:
    if not reviews:
        return None
    return round(sum(r["stars"] for r in reviews) / len(reviews), 2)


# ── Routes ────────────────────────────────────────────────────────────────────

@router.get("/dietitians")
async def browse_dietitians(
    page: int = Query(default=1, ge=1),
    page_size: int = Query(default=20, ge=1, le=100),
    speciality: Optional[str] = Query(default=None, description="Filter by speciality keyword"),
    city: Optional[str] = Query(default=None, description="Filter by city (case-insensitive)"),
    min_rating: Optional[float] = Query(default=None, ge=1.0, le=5.0, description="Minimum average rating"),
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """
    Browse verified dietitians with optional filters.
    min_rating filtering is applied in-process because Supabase does not
    expose computed aggregates in column filters.
    """
    offset = (page - 1) * page_size

    query = (
        db.table("dietitians")
        .select("id,name,bio,specialities,city,consultation_fee,profile_image_url,is_verified,created_at")
        .eq("is_verified", True)
        .order("created_at", desc=True)
    )

    if speciality:
        query = query.ilike("specialities", f"%{speciality}%")

    if city:
        query = query.ilike("city", f"%{city}%")

    result = query.execute()
    dietitians = result.data or []

    # Attach avg_rating for each dietitian and apply min_rating filter
    enriched: list[dict] = []
    for d in dietitians:
        reviews_result = (
            db.table("dietitian_reviews")
            .select("stars")
            .eq("dietitian_id", d["id"])
            .execute()
        )
        avg = _avg_rating(reviews_result.data or [])
        if min_rating is not None and (avg is None or avg < min_rating):
            continue
        enriched.append({**d, "avg_rating": avg, "review_count": len(reviews_result.data or [])})

    # Manual pagination after in-process filtering
    paginated = enriched[offset: offset + page_size]

    return {
        "page": page,
        "page_size": page_size,
        "total_filtered": len(enriched),
        "results": paginated,
    }


@router.get("/dietitians/{dietitian_id}")
async def get_dietitian_profile(
    dietitian_id: str,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Return full dietitian profile, recent reviews, and aggregated rating."""
    result = (
        db.table("dietitians")
        .select("*")
        .eq("id", dietitian_id)
        .single()
        .execute()
    )
    if not result.data:
        raise HTTPException(status_code=404, detail="Dietitian not found")

    reviews_result = (
        db.table("dietitian_reviews")
        .select("id,stars,comment,reviewed_at,users(id,name)")
        .eq("dietitian_id", dietitian_id)
        .order("reviewed_at", desc=True)
        .limit(10)
        .execute()
    )
    reviews = reviews_result.data or []

    return {
        **result.data,
        "avg_rating": _avg_rating(reviews),
        "review_count": len(reviews),
        "recent_reviews": reviews,
    }


@router.post("/dietitians/{dietitian_id}/book", status_code=status.HTTP_201_CREATED)
async def book_consultation(
    dietitian_id: str,
    body: BookConsultationRequest,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Book a consultation slot with a dietitian. Slot time must be in the future."""
    # Verify dietitian exists and is verified
    dr_result = (
        db.table("dietitians")
        .select("id,name,is_verified")
        .eq("id", dietitian_id)
        .single()
        .execute()
    )
    if not dr_result.data:
        raise HTTPException(status_code=404, detail="Dietitian not found")
    if not dr_result.data.get("is_verified"):
        raise HTTPException(status_code=403, detail="Dietitian is not currently accepting bookings")

    # Slot must be in the future
    now_utc = datetime.now(timezone.utc)
    slot_aware = body.slot_time if body.slot_time.tzinfo else body.slot_time.replace(tzinfo=timezone.utc)
    if slot_aware <= now_utc:
        raise HTTPException(status_code=422, detail="slot_time must be a future date/time")

    # Check if the dietitian already has a booking for that exact slot
    conflict = (
        db.table("bookings")
        .select("id")
        .eq("dietitian_id", dietitian_id)
        .eq("slot_time", slot_aware.isoformat())
        .neq("status", "cancelled")
        .execute()
    )
    if conflict.data:
        raise HTTPException(status_code=409, detail="This time slot is already booked")

    row = {
        "user_id": str(user_id),
        "dietitian_id": dietitian_id,
        "slot_time": slot_aware.isoformat(),
        "notes": body.notes,
        "status": "pending",
        "booked_at": now_utc.isoformat(),
    }
    result = db.table("bookings").insert(row).execute()
    if not result.data:
        raise HTTPException(status_code=500, detail="Failed to create booking")
    return result.data[0]


@router.get("/bookings")
async def get_my_bookings(
    status_filter: Optional[str] = Query(
        default=None,
        alias="status",
        description="Filter by status: pending | confirmed | cancelled | completed",
    ),
    page: int = Query(default=1, ge=1),
    page_size: int = Query(default=20, ge=1, le=100),
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """List the current user's bookings, newest first."""
    valid_statuses = {"pending", "confirmed", "cancelled", "completed"}
    if status_filter and status_filter not in valid_statuses:
        raise HTTPException(
            status_code=422,
            detail=f"status must be one of {valid_statuses}",
        )

    offset = (page - 1) * page_size

    query = (
        db.table("bookings")
        .select("id,slot_time,notes,status,booked_at,dietitians(id,name,profile_image_url,city)")
        .eq("user_id", str(user_id))
        .order("slot_time", desc=True)
        .range(offset, offset + page_size - 1)
    )

    if status_filter:
        query = query.eq("status", status_filter)

    result = query.execute()
    return {
        "page": page,
        "page_size": page_size,
        "results": result.data or [],
    }


@router.put("/bookings/{booking_id}/cancel")
async def cancel_booking(
    booking_id: str,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Cancel a pending or confirmed booking. Completed bookings cannot be cancelled."""
    booking_result = (
        db.table("bookings")
        .select("id,status,user_id")
        .eq("id", booking_id)
        .single()
        .execute()
    )
    if not booking_result.data:
        raise HTTPException(status_code=404, detail="Booking not found")

    booking = booking_result.data

    # Ownership check
    if booking["user_id"] != str(user_id):
        raise HTTPException(status_code=403, detail="You do not own this booking")

    if booking["status"] not in CANCELLABLE_STATUSES:
        raise HTTPException(
            status_code=409,
            detail=f"Cannot cancel a booking with status '{booking['status']}'",
        )

    result = (
        db.table("bookings")
        .update({"status": "cancelled", "cancelled_at": datetime.now(timezone.utc).isoformat()})
        .eq("id", booking_id)
        .execute()
    )
    if not result.data:
        raise HTTPException(status_code=500, detail="Failed to cancel booking")
    return result.data[0]


@router.post("/dietitians/{dietitian_id}/review", status_code=status.HTTP_201_CREATED)
async def review_dietitian(
    dietitian_id: str,
    body: ReviewRequest,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """
    Leave a review for a dietitian. Requires at least one completed booking
    with that dietitian. One review per user; subsequent calls update the existing one.
    """
    # Verify dietitian exists
    dr_result = (
        db.table("dietitians")
        .select("id")
        .eq("id", dietitian_id)
        .single()
        .execute()
    )
    if not dr_result.data:
        raise HTTPException(status_code=404, detail="Dietitian not found")

    # Enforce: must have a completed booking to leave a review
    completed_booking = (
        db.table("bookings")
        .select("id")
        .eq("user_id", str(user_id))
        .eq("dietitian_id", dietitian_id)
        .eq("status", "completed")
        .execute()
    )
    if not completed_booking.data:
        raise HTTPException(
            status_code=403,
            detail="You can only review a dietitian after completing a consultation",
        )

    existing = (
        db.table("dietitian_reviews")
        .select("id")
        .eq("dietitian_id", dietitian_id)
        .eq("user_id", str(user_id))
        .execute()
    )

    now_iso = datetime.now(timezone.utc).isoformat()

    if existing.data:
        result = (
            db.table("dietitian_reviews")
            .update({"stars": body.stars, "comment": body.comment, "reviewed_at": now_iso})
            .eq("id", existing.data[0]["id"])
            .execute()
        )
    else:
        row = {
            "user_id": str(user_id),
            "dietitian_id": dietitian_id,
            "stars": body.stars,
            "comment": body.comment,
            "reviewed_at": now_iso,
        }
        result = db.table("dietitian_reviews").insert(row).execute()

    if not result.data:
        raise HTTPException(status_code=500, detail="Failed to save review")
    return result.data[0]
