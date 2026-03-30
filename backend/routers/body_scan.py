"""
/body-scan — AI-powered body composition scanner

POST /body-scan/analyze          — Submit 3 body photos for full AI analysis
GET  /body-scan/history          — List past body scans (newest first)
GET  /body-scan/history/{id}     — Get a specific scan result
GET  /body-scan/compare          — Compare two scans and return deltas
"""

from __future__ import annotations

import base64
from datetime import datetime, timezone
from uuid import UUID

from fastapi import APIRouter, Depends, File, Form, HTTPException, UploadFile, status
from supabase import Client

from database.supabase_client import get_current_user, get_supabase
from services.body_analyzer import analyze_body

router = APIRouter()

_ALLOWED_CONTENT_TYPES = {"image/jpeg", "image/png", "image/webp", "image/heic"}
_MAX_IMAGE_BYTES = 10 * 1024 * 1024  # 10 MB per photo


# ── Helpers ───────────────────────────────────────────────────────────────────

async def _read_and_encode(file: UploadFile, slot: str) -> str:
    """Validate, read, and base64-encode an uploaded body photo."""
    if file.content_type not in _ALLOWED_CONTENT_TYPES:
        raise HTTPException(
            status_code=status.HTTP_415_UNSUPPORTED_MEDIA_TYPE,
            detail=f"{slot} photo has unsupported type: {file.content_type}",
        )
    raw = await file.read()
    if len(raw) > _MAX_IMAGE_BYTES:
        raise HTTPException(
            status_code=status.HTTP_413_REQUEST_ENTITY_TOO_LARGE,
            detail=f"{slot} photo must be under 10 MB",
        )
    return base64.standard_b64encode(raw).decode()


def _build_delta(old: dict, new: dict) -> dict:
    """
    Compute human-readable deltas between two body scan result dicts.
    Handles numeric scalars and compares list/string fields by value change.
    """
    delta: dict = {}

    # Numeric scalar fields — compute signed difference
    for field in ("symmetry_score",):
        old_val = old.get(field)
        new_val = new.get(field)
        if old_val is not None and new_val is not None:
            try:
                delta[field] = round(float(new_val) - float(old_val), 2)
            except (TypeError, ValueError):
                pass

    # String fields — show old → new if changed
    for field in ("body_type", "body_fat_range", "fat_distribution"):
        old_val = old.get(field)
        new_val = new.get(field)
        if old_val != new_val:
            delta[field] = {"from": old_val, "to": new_val}

    # List fields — items added / removed
    for field in (
        "posture_issues",
        "muscle_imbalances",
        "south_asian_risk_flags",
        "dietary_adjustments",
    ):
        old_set = set(old.get(field) or [])
        new_set = set(new.get(field) or [])
        added = sorted(new_set - old_set)
        removed = sorted(old_set - new_set)
        if added or removed:
            delta[field] = {"added": added, "removed": removed}

    # Problem areas — diff by area name
    old_areas = {p["area"]: p for p in (old.get("problem_areas") or [])}
    new_areas = {p["area"]: p for p in (new.get("problem_areas") or [])}
    area_changes: dict = {}
    for area, new_p in new_areas.items():
        if area not in old_areas:
            area_changes[area] = {"change": "new", "severity": new_p.get("severity")}
        elif old_areas[area].get("severity") != new_p.get("severity"):
            area_changes[area] = {
                "change": "severity_changed",
                "from": old_areas[area].get("severity"),
                "to": new_p.get("severity"),
            }
    for area in old_areas:
        if area not in new_areas:
            area_changes[area] = {"change": "resolved"}
    if area_changes:
        delta["problem_areas"] = area_changes

    return delta


# ── Routes ────────────────────────────────────────────────────────────────────

@router.post("/analyze", status_code=status.HTTP_201_CREATED)
async def analyze_body_scan(
    front: UploadFile = File(..., description="Front-view body photo"),
    side: UploadFile = File(..., description="Side-view body photo"),
    back: UploadFile = File(..., description="Back-view body photo"),
    # Optional user context overrides — pulled from profile if omitted
    height_cm: float | None = Form(default=None),
    weight_kg: float | None = Form(default=None),
    age: int | None = Form(default=None),
    gender: str | None = Form(default=None),
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """
    Submit three body photos (front, side, back) for AI-powered body composition
    analysis. Returns somatotype, body fat estimate, posture assessment, a
    personalised exercise plan, and South Asian metabolic risk flags.

    Missing user context fields are automatically pulled from the user's profile.
    """
    # Encode all three photos
    front_b64 = await _read_and_encode(front, "front")
    side_b64 = await _read_and_encode(side, "side")
    back_b64 = await _read_and_encode(back, "back")

    # Resolve user context — fill gaps from stored profile
    profile_row = (
        db.table("users")
        .select("height_cm, current_weight_kg, age, gender")
        .eq("id", str(user_id))
        .single()
        .execute()
    )
    profile = profile_row.data or {}

    user_context = {
        "height_cm": height_cm or profile.get("height_cm"),
        "weight_kg": weight_kg or profile.get("current_weight_kg"),
        "age": age or profile.get("age"),
        "gender": gender or profile.get("gender"),
    }

    # Run Claude analysis
    result = await analyze_body(front_b64, side_b64, back_b64, user_context)

    # Persist to Supabase
    row = {
        "user_id": str(user_id),
        "result": result,
        "user_context_snapshot": user_context,
        "scanned_at": datetime.now(timezone.utc).isoformat(),
    }
    insert_resp = db.table("body_scans").insert(row).execute()
    if not insert_resp.data:
        raise HTTPException(status_code=500, detail="Failed to save body scan result")

    saved = insert_resp.data[0]
    return {
        "scan_id": saved["id"],
        "scanned_at": saved["scanned_at"],
        **result,
    }


@router.get("/history")
async def list_body_scans(
    limit: int = 10,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """
    Return the current user's past body scans, newest first.
    Each item includes the scan id, timestamp, and top-level summary fields
    (body_type, body_fat_range, symmetry_score) for quick list display.
    Full result data is available via GET /body-scan/history/{scan_id}.
    """
    resp = (
        db.table("body_scans")
        .select("id, scanned_at, result, user_context_snapshot")
        .eq("user_id", str(user_id))
        .order("scanned_at", desc=True)
        .limit(limit)
        .execute()
    )

    scans = []
    for row in (resp.data or []):
        result = row.get("result") or {}
        scans.append({
            "scan_id": row["id"],
            "scanned_at": row["scanned_at"],
            "body_type": result.get("body_type"),
            "body_fat_range": result.get("body_fat_range"),
            "fat_distribution": result.get("fat_distribution"),
            "symmetry_score": result.get("symmetry_score"),
            "south_asian_risk_flags": result.get("south_asian_risk_flags", []),
            "user_context_snapshot": row.get("user_context_snapshot"),
        })

    return scans


@router.get("/history/{scan_id}")
async def get_body_scan(
    scan_id: str,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Return the full result for a specific body scan belonging to the current user."""
    resp = (
        db.table("body_scans")
        .select("*")
        .eq("id", scan_id)
        .eq("user_id", str(user_id))
        .single()
        .execute()
    )
    if not resp.data:
        raise HTTPException(status_code=404, detail="Body scan not found")

    row = resp.data
    return {
        "scan_id": row["id"],
        "scanned_at": row["scanned_at"],
        "user_context_snapshot": row.get("user_context_snapshot"),
        **(row.get("result") or {}),
    }


@router.get("/compare")
async def compare_body_scans(
    scan_id_a: str,
    scan_id_b: str,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """
    Compare two body scans by ID and return deltas.

    scan_id_a is treated as the baseline (older), scan_id_b as the latest.
    Returns summary info for both scans plus a delta object showing what changed.

    Query params:
      scan_id_a — baseline scan ID
      scan_id_b — comparison scan ID
    """
    if scan_id_a == scan_id_b:
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail="scan_id_a and scan_id_b must be different scans",
        )

    # Fetch both scans in parallel — two separate queries (Supabase SDK is sync underneath)
    resp_a = (
        db.table("body_scans")
        .select("id, scanned_at, result, user_context_snapshot")
        .eq("id", scan_id_a)
        .eq("user_id", str(user_id))
        .single()
        .execute()
    )
    if not resp_a.data:
        raise HTTPException(status_code=404, detail=f"Scan {scan_id_a} not found")

    resp_b = (
        db.table("body_scans")
        .select("id, scanned_at, result, user_context_snapshot")
        .eq("id", scan_id_b)
        .eq("user_id", str(user_id))
        .single()
        .execute()
    )
    if not resp_b.data:
        raise HTTPException(status_code=404, detail=f"Scan {scan_id_b} not found")

    scan_a = resp_a.data
    scan_b = resp_b.data

    result_a = scan_a.get("result") or {}
    result_b = scan_b.get("result") or {}

    delta = _build_delta(result_a, result_b)

    return {
        "baseline": {
            "scan_id": scan_a["id"],
            "scanned_at": scan_a["scanned_at"],
            "body_type": result_a.get("body_type"),
            "body_fat_range": result_a.get("body_fat_range"),
            "symmetry_score": result_a.get("symmetry_score"),
            "user_context_snapshot": scan_a.get("user_context_snapshot"),
        },
        "comparison": {
            "scan_id": scan_b["id"],
            "scanned_at": scan_b["scanned_at"],
            "body_type": result_b.get("body_type"),
            "body_fat_range": result_b.get("body_fat_range"),
            "symmetry_score": result_b.get("symmetry_score"),
            "user_context_snapshot": scan_b.get("user_context_snapshot"),
        },
        "delta": delta,
    }
