"""
Lab report PDF parser using Claude claude-sonnet-4-6.

Extracts structured pathology markers from raw PDF text extracted via PyMuPDF.
Uses tool_use to guarantee a consistent JSON schema regardless of report format.
"""

from __future__ import annotations

import os
from typing import Any

import anthropic

from services.text_sanitizer import sanitize_for_api

_client = anthropic.AsyncAnthropic(api_key=os.environ["ANTHROPIC_API_KEY"])

# ── Tool schema for structured lab marker extraction ─────────────────────────

_MARKER_SCHEMA = {
    "type": "object",
    "properties": {
        "value": {
            "type": ["number", "null"],
            "description": "Numeric value of the test result, or null if not found.",
        },
        "unit": {
            "type": ["string", "null"],
            "description": "Unit of measurement (e.g. 'ng/mL', 'mg/dL', '%').",
        },
        "normal_range": {
            "type": ["string", "null"],
            "description": "Reference range as printed in the report (e.g. '20-100 ng/mL').",
        },
        "status": {
            "type": ["string", "null"],
            "enum": ["normal", "low", "high", None],
            "description": "Whether the value is within normal range.",
        },
    },
}

_LAB_TOOL = {
    "name": "extract_lab_report",
    "description": (
        "Extract structured pathology markers from an Indian lab report. "
        "Return null for any marker not present in the report."
    ),
    "input_schema": {
        "type": "object",
        "properties": {
            "markers": {
                "type": "object",
                "description": "Key lab markers extracted from the report.",
                "properties": {
                    "vitamin_d": {**_MARKER_SCHEMA, "description": "Vitamin D / 25-OH Vitamin D"},
                    "vitamin_b12": {**_MARKER_SCHEMA, "description": "Vitamin B12 / Cobalamin"},
                    "hba1c": {**_MARKER_SCHEMA, "description": "Glycated Haemoglobin HbA1c"},
                    "tsh": {**_MARKER_SCHEMA, "description": "Thyroid Stimulating Hormone TSH"},
                    "ferritin": {**_MARKER_SCHEMA, "description": "Serum Ferritin"},
                    "hdl": {**_MARKER_SCHEMA, "description": "HDL Cholesterol (good cholesterol)"},
                    "ldl": {**_MARKER_SCHEMA, "description": "LDL Cholesterol (bad cholesterol)"},
                    "triglycerides": {**_MARKER_SCHEMA, "description": "Serum Triglycerides"},
                    "haemoglobin": {**_MARKER_SCHEMA, "description": "Haemoglobin / Hemoglobin"},
                    "creatinine": {**_MARKER_SCHEMA, "description": "Serum Creatinine (kidney function)"},
                    "uric_acid": {**_MARKER_SCHEMA, "description": "Serum Uric Acid"},
                },
            },
            "deficiencies": {
                "type": "array",
                "items": {"type": "string"},
                "description": (
                    "List of detected deficiencies or abnormal findings "
                    "(e.g. 'Vitamin D deficiency', 'Iron deficiency anaemia')."
                ),
            },
            "recommendations": {
                "type": "array",
                "items": {"type": "string"},
                "description": (
                    "Dietary and lifestyle recommendations based on the results "
                    "in the context of Indian diet and ICMR-NIN 2024 guidelines."
                ),
            },
        },
        "required": ["markers", "deficiencies", "recommendations"],
    },
}

_SYSTEM_PROMPT = """\
You are an expert Indian pathologist and clinical nutritionist with deep knowledge of \
standard reference ranges used in Indian labs (NABL-accredited).

Your task is to extract key biomarkers from the provided lab report text and provide:
1. Structured marker values, units, reference ranges, and status.
2. A clear list of deficiencies or abnormal findings.
3. Practical dietary recommendations tailored to the Indian context, \
   following ICMR-NIN 2024 guidelines.

Guidelines:
- Use Indian reference ranges where they differ from Western standards \
  (e.g. Vitamin D: optimal >30 ng/mL, deficient <20 ng/mL; \
  HbA1c: normal <5.7%, prediabetes 5.7-6.4%, diabetes >=6.5%).
- Mark status as "low", "normal", or "high" based on the report's own reference range \
  if available, otherwise use standard Indian lab ranges.
- Recommendations should mention specific Indian foods \
  (e.g. ragi for calcium, sesame for iron, palak for folate).
- Be conservative: if a value is borderline, note it in recommendations rather than \
  marking it abnormal.
- If a marker is not present in the report, set all its fields to null.
"""


async def parse_lab_report(pdf_text: str) -> dict[str, Any]:
    """
    Parse raw text extracted from a PDF lab report.

    Args:
        pdf_text: Plain text extracted from the PDF via PyMuPDF.

    Returns:
        {
            markers: { vitamin_d, vitamin_b12, hba1c, ... each with value/unit/range/status },
            deficiencies: list[str],
            recommendations: list[str],
        }
    """
    response = await _client.messages.create(
        model="claude-sonnet-4-6",
        max_tokens=2048,
        system=_SYSTEM_PROMPT,
        tools=[_LAB_TOOL],
        tool_choice={"type": "any"},
        messages=[
            {
                "role": "user",
                "content": (
                    "Please extract the lab markers from the following report:\n\n"
                    f"{sanitize_for_api(pdf_text[:12000])}"  # Trim + sanitize
                ),
            }
        ],
    )

    return _extract_tool_result(response)


def _extract_tool_result(response: anthropic.types.Message) -> dict[str, Any]:
    """Pull the tool_use block from the Claude response."""
    for block in response.content:
        if block.type == "tool_use" and block.name == "extract_lab_report":
            result = dict(block.input)
            result.setdefault("markers", {})
            result.setdefault("deficiencies", [])
            result.setdefault("recommendations", [])
            return result

    # Fallback
    return {
        "markers": {},
        "deficiencies": [],
        "recommendations": [
            "Could not parse the lab report. Please ensure the PDF contains readable text."
        ],
    }
