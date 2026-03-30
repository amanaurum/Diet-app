"""
/whatsapp — Twilio WhatsApp webhook + test endpoints

POST /whatsapp/webhook       — Twilio webhook (signature-validated)
POST /whatsapp/test          — Developer test endpoint (no signature check)
GET  /whatsapp/link-number   — Link a WhatsApp number to the authenticated user
"""

from __future__ import annotations

import os
from urllib.parse import urlencode

from fastapi import APIRouter, Depends, Form, Header, HTTPException, Request, status
from fastapi.responses import Response
from pydantic import BaseModel
from supabase import Client
from twilio.request_validator import RequestValidator

from database.supabase_client import get_admin_supabase, get_current_user, get_supabase
from services.whatsapp_bot import handle_whatsapp_message

router = APIRouter()

_TWILIO_AUTH_TOKEN: str = os.environ.get("TWILIO_AUTH_TOKEN", "")


# ── TwiML helper ──────────────────────────────────────────────────────────────

def twiml_response(message: str) -> Response:
    """Wrap a plain-text message in a minimal TwiML envelope."""
    # Escape XML special characters so the TwiML is always valid
    safe = (
        message
        .replace("&", "&amp;")
        .replace("<", "&lt;")
        .replace(">", "&gt;")
        .replace('"', "&quot;")
        .replace("'", "&apos;")
    )
    return Response(
        content=(
            '<?xml version="1.0" encoding="UTF-8"?>'
            f"<Response><Message>{safe}</Message></Response>"
        ),
        media_type="application/xml",
    )


# ── Signature validation ──────────────────────────────────────────────────────

async def _validate_twilio_signature(request: Request) -> None:
    """
    Validate the X-Twilio-Signature header using the Twilio RequestValidator.
    Raises HTTP 403 if the signature is missing or invalid.
    """
    if not _TWILIO_AUTH_TOKEN:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="TWILIO_AUTH_TOKEN is not configured",
        )

    validator = RequestValidator(_TWILIO_AUTH_TOKEN)

    signature = request.headers.get("X-Twilio-Signature", "")
    url = str(request.url)

    # Twilio signs the full URL + sorted POST params (for application/x-www-form-urlencoded)
    form_data = dict(await request.form())
    params = {k: str(v) for k, v in form_data.items()}

    if not validator.validate(url, params, signature):
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Invalid Twilio signature",
        )


# ── POST /whatsapp/webhook ────────────────────────────────────────────────────

@router.post("/webhook")
async def whatsapp_webhook(
    request: Request,
    From: str = Form(default=""),
    Body: str = Form(default=""),
    NumMedia: int = Form(default=0),
    MediaUrl0: str = Form(default=""),
    MediaContentType0: str = Form(default=""),
):
    """
    Twilio WhatsApp webhook.
    Validates Twilio signature then dispatches to the bot handler.
    Always returns HTTP 200 so Twilio does not retry.
    """
    await _validate_twilio_signature(request)

    media_url = MediaUrl0 if NumMedia > 0 and MediaUrl0 else None
    media_type = MediaContentType0 if media_url else None

    try:
        reply = await handle_whatsapp_message(
            from_number=From,
            body=Body,
            media_url=media_url,
            media_content_type=media_type,
        )
    except Exception as exc:
        # Never return non-200 to Twilio — log and reply with a safe fallback
        reply = "Sorry, something went wrong. Please try again in a moment."

    return twiml_response(reply)


# ── POST /whatsapp/test ───────────────────────────────────────────────────────

class WhatsAppTestRequest(BaseModel):
    from_number: str
    message: str = ""
    image_url: str | None = None


@router.post("/test")
async def whatsapp_test(body: WhatsAppTestRequest):
    """
    Test endpoint — identical behaviour to /webhook but no Twilio signature check.
    Accepts JSON instead of multipart form.
    """
    reply = await handle_whatsapp_message(
        from_number=body.from_number,
        body=body.message,
        media_url=body.image_url,
        media_content_type="image/jpeg" if body.image_url else None,
    )
    return {"reply": reply}


# ── GET /whatsapp/link-number ─────────────────────────────────────────────────

class LinkNumberRequest(BaseModel):
    phone_number: str  # format: +91XXXXXXXXXX


@router.post("/link-number", status_code=status.HTTP_200_OK)
async def link_whatsapp_number(
    body: LinkNumberRequest,
    user_id=Depends(get_current_user),
    db: Client = Depends(get_admin_supabase),
):
    """
    Link a WhatsApp phone number to the authenticated user's account.
    Updates users.phone in Supabase.
    """
    import re

    phone = body.phone_number.strip()
    if not re.fullmatch(r"\+\d{7,15}", phone):
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail="phone_number must be in E.164 format, e.g. +91XXXXXXXXXX",
        )

    # Check if number is already linked to another account
    existing = (
        db.table("users")
        .select("id")
        .eq("phone", phone)
        .neq("id", str(user_id))
        .limit(1)
        .execute()
    )
    if existing.data:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="This phone number is already linked to another account",
        )

    result = (
        db.table("users")
        .update({"phone": phone})
        .eq("id", str(user_id))
        .execute()
    )
    if not result.data:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="User profile not found",
        )

    return {"ok": True, "phone": phone, "message": "WhatsApp number linked successfully"}
