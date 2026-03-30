"""
/lab-reports — Upload and retrieve pathology lab reports.

POST /lab-reports/upload
GET  /lab-reports
GET  /lab-reports/{report_id}
"""

from __future__ import annotations

from datetime import date, datetime, timezone
from uuid import UUID

from fastapi import APIRouter, Depends, File, HTTPException, UploadFile, status
from supabase import Client

from database.supabase_client import get_current_user, get_supabase
from services.lab_parser import parse_lab_report

router = APIRouter()

_MAX_PDF_BYTES = 10 * 1024 * 1024  # 10 MB
_ALLOWED_CONTENT_TYPES = {"application/pdf", "application/x-pdf"}


# ── Routes ────────────────────────────────────────────────────────────────────

@router.post("/upload", status_code=status.HTTP_201_CREATED)
async def upload_lab_report(
    file: UploadFile = File(...),
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """
    Upload a PDF lab report. The text is extracted with PyMuPDF and parsed
    by Claude to extract structured biomarkers and recommendations.
    """
    # Validate file type (allow PDF by content-type or filename)
    is_pdf = (
        file.content_type in _ALLOWED_CONTENT_TYPES
        or (file.filename or "").lower().endswith(".pdf")
    )
    if not is_pdf:
        raise HTTPException(
            status_code=status.HTTP_415_UNSUPPORTED_MEDIA_TYPE,
            detail="Only PDF files are supported for lab report upload.",
        )

    pdf_bytes = await file.read()
    if len(pdf_bytes) > _MAX_PDF_BYTES:
        raise HTTPException(
            status_code=status.HTTP_413_REQUEST_ENTITY_TOO_LARGE,
            detail="PDF must be under 10 MB",
        )

    # Extract text using PyMuPDF
    try:
        import fitz  # PyMuPDF

        doc = fitz.open(stream=pdf_bytes, filetype="pdf")
        pages_text: list[str] = []
        for page in doc:
            pages_text.append(page.get_text())
        doc.close()
        pdf_text = "\n".join(pages_text).strip()
    except Exception as exc:
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail=f"Failed to extract text from PDF: {exc}",
        )

    if not pdf_text:
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail="The PDF appears to be empty or contains only images (no extractable text).",
        )

    # Parse with Claude
    parsed = await parse_lab_report(pdf_text)

    # Persist to Supabase
    row = {
        "user_id": str(user_id),
        "filename": file.filename or "lab_report.pdf",
        "report_date": date.today().isoformat(),
        "markers": parsed.get("markers", {}),
        "deficiencies": parsed.get("deficiencies", []),
        "recommendations": parsed.get("recommendations", []),
        "uploaded_at": datetime.now(timezone.utc).isoformat(),
    }
    result = db.table("lab_reports").insert(row).execute()
    if not result.data:
        raise HTTPException(status_code=500, detail="Failed to save lab report")

    return result.data[0]


@router.get("")
async def list_lab_reports(
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Return all lab reports for the current user, newest first."""
    result = (
        db.table("lab_reports")
        .select("id,filename,report_date,deficiencies,recommendations,uploaded_at")
        .eq("user_id", str(user_id))
        .order("uploaded_at", desc=True)
        .execute()
    )
    return result.data or []


@router.get("/{report_id}")
async def get_lab_report(
    report_id: str,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Return full details of a specific lab report."""
    result = (
        db.table("lab_reports")
        .select("*")
        .eq("id", report_id)
        .eq("user_id", str(user_id))
        .single()
        .execute()
    )
    if not result.data:
        raise HTTPException(status_code=404, detail="Lab report not found")
    return result.data
