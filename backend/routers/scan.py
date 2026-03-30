"""
/scan — AI food scanning via Claude vision API

POST /scan/upload   — multipart form (image file)
POST /scan/url      — JSON body with image_url
POST /scan/base64   — JSON body with base64-encoded image
"""

from __future__ import annotations

import base64
from uuid import UUID

import httpx
from fastapi import APIRouter, Depends, File, Form, HTTPException, UploadFile, status
from supabase import Client

from database.supabase_client import get_current_user, get_supabase
from models.schemas import ScanRequest, ScanResultResponse
from services.ai_scan import scan_food_image, scan_food_url, scan_portion_image

router = APIRouter()

_ALLOWED_CONTENT_TYPES = {"image/jpeg", "image/png", "image/webp", "image/heic"}
_MAX_IMAGE_BYTES = 5 * 1024 * 1024  # 5 MB


@router.post("/upload", response_model=ScanResultResponse)
async def scan_upload(
    file: UploadFile = File(...),
    meal_type: str = Form(default="lunch"),
    user_id: UUID = Depends(get_current_user),
):
    """Scan a food photo uploaded directly (multipart/form-data)."""
    if file.content_type not in _ALLOWED_CONTENT_TYPES:
        raise HTTPException(
            status_code=status.HTTP_415_UNSUPPORTED_MEDIA_TYPE,
            detail=f"Unsupported image type: {file.content_type}",
        )

    image_bytes = await file.read()
    if len(image_bytes) > _MAX_IMAGE_BYTES:
        raise HTTPException(
            status_code=status.HTTP_413_REQUEST_ENTITY_TOO_LARGE,
            detail="Image must be under 5 MB",
        )

    image_b64 = base64.standard_b64encode(image_bytes).decode()
    media_type = file.content_type or "image/jpeg"
    return await scan_food_image(image_b64, media_type, meal_type)


@router.post("/url", response_model=ScanResultResponse)
async def scan_from_url(
    body: ScanRequest,
    user_id: UUID = Depends(get_current_user),
):
    """Scan a food photo from a publicly accessible URL."""
    if not body.image_url:
        raise HTTPException(status_code=400, detail="image_url is required")
    return await scan_food_url(body.image_url, body.meal_type)


@router.post("/base64", response_model=ScanResultResponse)
async def scan_from_base64(
    body: ScanRequest,
    user_id: UUID = Depends(get_current_user),
):
    """Scan a food photo provided as a base64 string."""
    if not body.image_base64:
        raise HTTPException(status_code=400, detail="image_base64 is required")
    return await scan_food_image(body.image_base64, "image/jpeg", body.meal_type)


# ── AR Portion Scanner ────────────────────────────────────────────────────────

_VALID_REFERENCE_OBJECTS = {
    "coin_1_rupee",
    "coin_2_rupee",
    "coin_5_rupee",
    "credit_card",
    "teaspoon",
    "tablespoon",
}


@router.post("/portion")
async def scan_portion(
    file: UploadFile = File(...),
    reference_object: str = Form(default="coin_1_rupee"),
    meal_type: str = Form(default="lunch"),
    user_id: UUID = Depends(get_current_user),
):
    """
    Estimate food portion weight using Claude vision and a reference object for scale.

    Upload a food photo alongside a known physical reference object (coin, credit card,
    spoon) to get a calibrated weight estimate with full nutritional breakdown.

    reference_object values:
      coin_1_rupee  — 25mm diameter
      coin_2_rupee  — 27mm diameter
      coin_5_rupee  — 24mm diameter
      credit_card   — 85.6mm wide
      teaspoon      — 18mm bowl diameter
      tablespoon    — 44mm bowl diameter
    """
    if file.content_type not in _ALLOWED_CONTENT_TYPES:
        raise HTTPException(
            status_code=status.HTTP_415_UNSUPPORTED_MEDIA_TYPE,
            detail=f"Unsupported image type: {file.content_type}",
        )

    if reference_object not in _VALID_REFERENCE_OBJECTS:
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail=(
                f"Invalid reference_object '{reference_object}'. "
                f"Must be one of: {sorted(_VALID_REFERENCE_OBJECTS)}"
            ),
        )

    image_bytes = await file.read()
    if len(image_bytes) > _MAX_IMAGE_BYTES:
        raise HTTPException(
            status_code=status.HTTP_413_REQUEST_ENTITY_TOO_LARGE,
            detail="Image must be under 5 MB",
        )

    image_b64 = base64.standard_b64encode(image_bytes).decode()
    media_type = file.content_type or "image/jpeg"

    return await scan_portion_image(
        image_b64=image_b64,
        media_type=media_type,
        reference_object=reference_object,
        meal_type=meal_type,
    )
