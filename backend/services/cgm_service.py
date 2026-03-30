"""
CGM (Continuous Glucose Monitor) service — glucose data ingestion and meal correlation.

Supported device integrations (stubbed with clear entry points):
  - Dexcom Share API
  - Abbott FreeStyle LibreLink API

Main analysis entry point:
  analyze_glucose_meal_correlation(user_id, db) — correlates 24h glucose readings
  against 24h meal logs using Claude claude-sonnet-4-6 tool_use and returns a structured
  risk assessment with spike detection and recommendations.
"""

from __future__ import annotations

import os
from datetime import datetime, timedelta, timezone
from typing import Any
from uuid import UUID

import anthropic
from supabase import Client

from services.text_sanitizer import sanitize_for_api

_client = anthropic.AsyncAnthropic(api_key=os.getenv("ANTHROPIC_API_KEY"))

# ── Glucose reference constants ───────────────────────────────────────────────

# mg/dL thresholds per ADA / ICMR-NIN 2024 guidance
_GLUCOSE_LOW_MG_DL = 70
_GLUCOSE_HIGH_MG_DL = 180      # Post-meal upper boundary for time-in-range
_GLUCOSE_NORMAL_LOW = 70       # Time-in-range lower bound
_GLUCOSE_NORMAL_HIGH = 140     # Fasting / pre-meal upper bound (conservative)
_SPIKE_THRESHOLD_MG_DL = 160   # Minimum value that counts as a notable spike


# ── Dexcom Share API integration stub ─────────────────────────────────────────

async def fetch_dexcom_readings(
    dexcom_username: str,
    dexcom_password: str,
    hours: int = 24,
) -> list[dict[str, Any]]:
    """
    Fetch glucose readings from the Dexcom Share API.

    Integration notes:
    - Base URL (US):  https://share2.dexcom.com/ShareWebServices/Services
    - Base URL (OUS): https://shareous1.dexcom.com/ShareWebServices/Services
    - Endpoints:
        POST /General/AuthenticatePublisherAccount  -> sessionId
        POST /Publisher/ReadPublisherLatestGlucoseValues?sessionID=...&minutes=...&maxCount=...
    - Each reading returns: { Value, Trend, WT } where WT is a JS /Date(ms)/ string.
    - Requires Dexcom Share to be enabled in the Dexcom app and a follower account.

    Args:
        dexcom_username: Dexcom Share account username.
        dexcom_password: Dexcom Share account password.
        hours:           Number of hours of history to fetch (max 1440 min = 24 h).

    Returns:
        List of normalised dicts: { glucose_mg_dl, measured_at (ISO 8601), source }
    """
    # TODO: implement with httpx
    # 1. POST /General/AuthenticatePublisherAccount -> session_id
    # 2. POST /Publisher/ReadPublisherLatestGlucoseValues?sessionID=session_id
    #         &minutes={hours*60}&maxCount=288
    # 3. Parse WT: "/Date(1234567890000)/" -> datetime
    # 4. Return normalised list
    raise NotImplementedError(
        "Dexcom Share API integration is not yet implemented. "
        "Use POST /cgm/readings to log readings manually."
    )


# ── Abbott LibreLink API integration stub ─────────────────────────────────────

async def fetch_libre_readings(
    libre_email: str,
    libre_password: str,
    hours: int = 24,
) -> list[dict[str, Any]]:
    """
    Fetch glucose readings from the Abbott LibreLink Up cloud API.

    Integration notes:
    - Base URL: https://api.libreview.io  (region-specific subdomains may apply)
    - Endpoints:
        POST /llu/auth/login          { email, password } -> authTicket.token
        GET  /llu/connections          -> list of linked patients / devices
        GET  /llu/connections/{patientId}/graph  -> GraphData.connection.glucoseMeasurement
    - Auth header: Authorization: Bearer <token>
    - Readings include: Value (mg/dL or mmol/L depending on region), Timestamp, TrendArrow.
    - Region routing: first call may return a redirect to a region-specific URL.

    Args:
        libre_email:    LibreLink account email.
        libre_password: LibreLink account password.
        hours:          Number of hours of history to fetch.

    Returns:
        List of normalised dicts: { glucose_mg_dl, measured_at (ISO 8601), source }
    """
    # TODO: implement with httpx
    # 1. POST /llu/auth/login -> token (handle region redirect 3xx)
    # 2. GET  /llu/connections -> patient_id
    # 3. GET  /llu/connections/{patient_id}/graph -> glucose readings
    # 4. Convert mmol/L -> mg/dL if needed (* 18.0182)
    # 5. Return normalised list
    raise NotImplementedError(
        "Abbott LibreLink API integration is not yet implemented. "
        "Use POST /cgm/readings to log readings manually."
    )


# ── Claude tool schema ─────────────────────────────────────────────────────────

_CGM_ANALYSIS_TOOL = {
    "name": "cgm_meal_correlation",
    "description": (
        "Analyse a user's continuous glucose monitor readings alongside their meal logs "
        "to identify glucose spikes, likely food triggers, overall glycaemic control, "
        "and provide actionable dietary recommendations."
    ),
    "input_schema": {
        "type": "object",
        "properties": {
            "glucose_avg": {
                "type": "number",
                "description": "Mean glucose value (mg/dL) across all readings in the window.",
            },
            "time_in_range_pct": {
                "type": "number",
                "description": (
                    "Percentage of readings within the target range "
                    f"({_GLUCOSE_NORMAL_LOW}–{_GLUCOSE_HIGH_MG_DL} mg/dL). "
                    "0–100 scale."
                ),
            },
            "spikes": {
                "type": "array",
                "description": (
                    f"Glucose excursions that exceeded {_SPIKE_THRESHOLD_MG_DL} mg/dL. "
                    "Each spike is linked to the most likely food trigger eaten "
                    "within 90 minutes before the peak."
                ),
                "items": {
                    "type": "object",
                    "properties": {
                        "time": {
                            "type": "string",
                            "description": "ISO 8601 timestamp of the glucose peak.",
                        },
                        "glucose_value": {
                            "type": "number",
                            "description": "Peak glucose value in mg/dL.",
                        },
                        "likely_trigger_food": {
                            "type": "string",
                            "description": (
                                "Name of the meal or food item most likely responsible "
                                "for this spike, or 'Unknown' if no meal was logged "
                                "within the window."
                            ),
                        },
                    },
                    "required": ["time", "glucose_value", "likely_trigger_food"],
                },
            },
            "recommendations": {
                "type": "array",
                "items": {"type": "string"},
                "description": (
                    "Specific, actionable dietary recommendations to improve glycaemic control. "
                    "Reference Indian foods and ICMR-NIN 2024 guidelines where relevant. "
                    "Minimum 2, maximum 5 items."
                ),
            },
            "risk_level": {
                "type": "string",
                "enum": ["low", "moderate", "high"],
                "description": (
                    "Overall glycaemic risk assessment for this 24-hour window: "
                    "low = good control (TIR ≥ 70%), "
                    "moderate = some concern (TIR 54–69%), "
                    "high = poor control (TIR < 54% or multiple severe spikes)."
                ),
            },
        },
        "required": [
            "glucose_avg",
            "time_in_range_pct",
            "spikes",
            "recommendations",
            "risk_level",
        ],
    },
}

_SYSTEM_PROMPT = """\
You are a clinical nutritionist and certified diabetes educator embedded in the Thali \
health app. You specialise in interpreting continuous glucose monitor (CGM) data for \
Indian users.

Your analysis must follow ICMR-NIN 2024 and ADA (American Diabetes Association) \
time-in-range guidelines:
- Target range: 70–180 mg/dL
- Time-in-range (TIR) goal: ≥ 70% of readings
- Hypoglycaemia: < 70 mg/dL (alert)
- Hyperglycaemia: > 180 mg/dL (flag for review)

When identifying spike triggers:
- Consider meals eaten within 90 minutes before a glucose peak.
- Account for the typical glycaemic index of Indian foods \
  (e.g. white rice, maida, sugary chai are high-GI; \
  roti with sabzi, dal, and salad are lower-GI).
- If no meal was logged near a spike, attribute it to 'Unknown'.

Keep recommendations practical and culturally relevant — reference Indian foods, \
cooking methods, and eating patterns. Be concise and non-alarmist, but flag genuinely \
dangerous patterns clearly.
"""


# ── Data fetching helpers ─────────────────────────────────────────────────────

def _fetch_glucose_readings(user_id: UUID, db: Client) -> list[dict[str, Any]]:
    """Return the last 24 h of glucose readings for the user from Supabase."""
    since = (datetime.now(timezone.utc) - timedelta(hours=24)).isoformat()
    result = (
        db.table("cgm_readings")
        .select("glucose_mg_dl, measured_at, source")
        .eq("user_id", str(user_id))
        .gte("measured_at", since)
        .order("measured_at", desc=False)
        .execute()
    )
    return result.data or []


def _fetch_meal_logs(user_id: UUID, db: Client) -> list[dict[str, Any]]:
    """Return the last 24 h of meal log entries for the user from Supabase."""
    since = (datetime.now(timezone.utc) - timedelta(hours=24)).isoformat()
    result = (
        db.table("meal_logs")
        .select("food_name, calories, carbs_g, logged_at")
        .eq("user_id", str(user_id))
        .gte("logged_at", since)
        .order("logged_at", desc=False)
        .execute()
    )
    return result.data or []


def _format_readings_for_prompt(readings: list[dict[str, Any]]) -> str:
    """Serialise glucose readings into a compact text block for the prompt."""
    if not readings:
        return "No glucose readings available for this period."
    lines = ["time_utc,glucose_mg_dl,source"]
    for r in readings:
        lines.append(
            f"{r.get('measured_at', 'unknown')},"
            f"{r.get('glucose_mg_dl', 'N/A')},"
            f"{r.get('source', 'manual')}"
        )
    return "\n".join(lines)


def _format_meals_for_prompt(meals: list[dict[str, Any]]) -> str:
    """Serialise meal log entries into a compact text block for the prompt."""
    if not meals:
        return "No meals logged for this period."
    lines = ["time_utc,food_name,calories,carbs_g"]
    for m in meals:
        lines.append(
            f"{m.get('logged_at', 'unknown')},"
            f"{sanitize_for_api(str(m.get('food_name', 'Unknown')))},"
            f"{m.get('calories', 'N/A')},"
            f"{m.get('carbs_g', 'N/A')}"
        )
    return "\n".join(lines)


# ── Result extraction ─────────────────────────────────────────────────────────

def _extract_tool_result(response: anthropic.types.Message) -> dict[str, Any]:
    """Pull the tool_use block from the Claude response."""
    for block in response.content:
        if block.type == "tool_use" and block.name == "cgm_meal_correlation":
            result = dict(block.input)
            result.setdefault("glucose_avg", 0.0)
            result.setdefault("time_in_range_pct", 0.0)
            result.setdefault("spikes", [])
            result.setdefault("recommendations", [])
            result.setdefault("risk_level", "moderate")
            return result

    # Fallback — should not occur with tool_choice="any"
    return {
        "glucose_avg": 0.0,
        "time_in_range_pct": 0.0,
        "spikes": [],
        "recommendations": [
            "Not enough data to generate an analysis. "
            "Please ensure glucose readings are being logged regularly."
        ],
        "risk_level": "moderate",
    }


# ── Public API ─────────────────────────────────────────────────────────────────

async def analyze_glucose_meal_correlation(
    user_id: UUID,
    db: Client,
) -> dict[str, Any]:
    """
    Analyse the last 24 h of CGM readings against meal logs and return a
    structured glycaemic assessment.

    Args:
        user_id: Authenticated user's UUID.
        db:      Supabase client (injected via FastAPI Depends).

    Returns:
        {
            glucose_avg:        float   — mean glucose in mg/dL,
            time_in_range_pct:  float   — % readings in 70–180 mg/dL range,
            spikes:             list[{time, glucose_value, likely_trigger_food}],
            recommendations:    list[str],
            risk_level:         "low" | "moderate" | "high",
        }

    Raises:
        ValueError: If there are no glucose readings to analyse.
    """
    readings = _fetch_glucose_readings(user_id, db)
    meals = _fetch_meal_logs(user_id, db)

    if not readings:
        raise ValueError(
            "No CGM readings found for the last 24 hours. "
            "Log a reading manually or connect a device to get an analysis."
        )

    glucose_csv = _format_readings_for_prompt(readings)
    meals_csv = _format_meals_for_prompt(meals)

    user_message = (
        "Please analyse the following 24-hour glucose data and meal log.\n\n"
        "## Glucose Readings (CSV)\n"
        f"{glucose_csv}\n\n"
        "## Meal Log (CSV)\n"
        f"{meals_csv}\n\n"
        "Identify any glucose spikes, link them to likely food triggers, "
        "calculate time-in-range, and provide actionable recommendations."
    )

    response = await _client.messages.create(
        model="claude-sonnet-4-6",
        max_tokens=1024,
        system=_SYSTEM_PROMPT,
        tools=[_CGM_ANALYSIS_TOOL],
        tool_choice={"type": "any"},
        messages=[{"role": "user", "content": sanitize_for_api(user_message)}],
    )

    return _extract_tool_result(response)
