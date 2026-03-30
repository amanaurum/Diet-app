"""
/coach — AI diet coach with multi-turn conversation support.

POST /coach/chat
GET  /coach/conversations
GET  /coach/conversations/{conversation_id}/messages
"""

from __future__ import annotations

from datetime import date, datetime, timezone
from typing import Any
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, status
from pydantic import BaseModel
from supabase import Client

from database.supabase_client import get_current_user, get_supabase
from services.ai_coach import get_reply

router = APIRouter()


# ── Request / Response models ─────────────────────────────────────────────────

class ChatRequest(BaseModel):
    message: str
    conversation_id: str | None = None


class ChatResponse(BaseModel):
    conversation_id: str
    reply: str
    quick_suggestions: list[str]
    action: dict[str, Any] | None = None


class ConversationPreview(BaseModel):
    id: str
    title: str | None
    last_message: str | None
    last_message_at: datetime | None
    created_at: datetime


class MessageItem(BaseModel):
    id: str
    role: str
    content: str
    created_at: datetime


# ── Helpers ───────────────────────────────────────────────────────────────────

def _today_range() -> tuple[str, str]:
    today = date.today()
    start = datetime(today.year, today.month, today.day, 0, 0, 0, tzinfo=timezone.utc)
    end = datetime(today.year, today.month, today.day, 23, 59, 59, tzinfo=timezone.utc)
    return start.isoformat(), end.isoformat()


def _fetch_user_context(user_id: UUID, db: Client) -> dict[str, Any]:
    """Fetch profile + today's macro summary for the coach system prompt."""
    context: dict[str, Any] = {}

    # User profile
    profile_result = (
        db.table("users")
        .select(
            "full_name,region,current_weight_kg,target_weight_kg,"
            "medical_conditions,diet_preference,goal,tdee"
        )
        .eq("id", str(user_id))
        .single()
        .execute()
    )
    if profile_result.data:
        p = profile_result.data
        context.update(
            {
                "full_name": p.get("full_name"),
                "region": p.get("region"),
                "current_weight_kg": p.get("current_weight_kg"),
                "target_weight_kg": p.get("target_weight_kg"),
                "health_conditions": p.get("medical_conditions") or [],
                "diet_preference": p.get("diet_preference"),
                "goal": p.get("goal"),
                "tdee": p.get("tdee"),
            }
        )

    # Today's meal summary
    day_start, day_end = _today_range()
    meals_result = (
        db.table("meal_logs")
        .select("calories,protein_g,carbs_g,fat_g")
        .eq("user_id", str(user_id))
        .gte("logged_at", day_start)
        .lte("logged_at", day_end)
        .execute()
    )
    logs = meals_result.data or []
    context["today_macros"] = {
        "calories": sum(r["calories"] for r in logs),
        "protein_g": sum(r["protein_g"] for r in logs),
        "carbs_g": sum(r["carbs_g"] for r in logs),
        "fat_g": sum(r["fat_g"] for r in logs),
    }

    return context


# ── Routes ────────────────────────────────────────────────────────────────────

@router.post("/chat", response_model=ChatResponse, status_code=status.HTTP_200_OK)
async def chat(
    body: ChatRequest,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Send a message to the AI coach and receive a reply."""
    conversation_id = body.conversation_id

    # Create a new conversation if none provided
    if not conversation_id:
        conv_result = (
            db.table("conversations")
            .insert(
                {
                    "user_id": str(user_id),
                    "title": body.message[:60],  # Use first 60 chars as title
                    "created_at": datetime.now(timezone.utc).isoformat(),
                }
            )
            .execute()
        )
        if not conv_result.data:
            raise HTTPException(status_code=500, detail="Failed to create conversation")
        conversation_id = conv_result.data[0]["id"]
    else:
        # Verify conversation belongs to this user
        conv_check = (
            db.table("conversations")
            .select("id")
            .eq("id", conversation_id)
            .eq("user_id", str(user_id))
            .single()
            .execute()
        )
        if not conv_check.data:
            raise HTTPException(status_code=404, detail="Conversation not found")

    # Save the user message
    db.table("messages").insert(
        {
            "conversation_id": conversation_id,
            "role": "user",
            "content": body.message,
            "created_at": datetime.now(timezone.utc).isoformat(),
        }
    ).execute()

    # Fetch last 10 messages for context
    history_result = (
        db.table("messages")
        .select("role,content")
        .eq("conversation_id", conversation_id)
        .order("created_at", desc=False)
        .limit(10)
        .execute()
    )
    # Exclude the message we just inserted (it'll be the last one)
    all_msgs = history_result.data or []
    history = all_msgs[:-1]  # history = everything before the current user message

    # Fetch user context
    user_context = _fetch_user_context(user_id, db)

    # Call AI coach
    coach_result = await get_reply(body.message, history, user_context)

    reply_text: str = coach_result.get("reply", "")
    quick_suggestions: list[str] = coach_result.get("quick_suggestions", [])
    action: dict | None = coach_result.get("action")

    # Save the assistant reply
    db.table("messages").insert(
        {
            "conversation_id": conversation_id,
            "role": "assistant",
            "content": reply_text,
            "created_at": datetime.now(timezone.utc).isoformat(),
        }
    ).execute()

    # Update conversation's updated_at
    db.table("conversations").update(
        {"updated_at": datetime.now(timezone.utc).isoformat()}
    ).eq("id", conversation_id).execute()

    return ChatResponse(
        conversation_id=conversation_id,
        reply=reply_text,
        quick_suggestions=quick_suggestions,
        action=action,
    )


@router.get("/conversations", response_model=list[ConversationPreview])
async def list_conversations(
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Return all conversations for the current user with a last-message preview."""
    result = (
        db.table("conversations")
        .select("id,title,created_at,updated_at")
        .eq("user_id", str(user_id))
        .order("updated_at", desc=True)
        .execute()
    )
    conversations = result.data or []

    output: list[ConversationPreview] = []
    for conv in conversations:
        # Fetch the last message for preview
        last_msg_result = (
            db.table("messages")
            .select("content,created_at")
            .eq("conversation_id", conv["id"])
            .order("created_at", desc=True)
            .limit(1)
            .execute()
        )
        last_msg_data = (last_msg_result.data or [{}])[0]
        output.append(
            ConversationPreview(
                id=conv["id"],
                title=conv.get("title"),
                last_message=last_msg_data.get("content"),
                last_message_at=last_msg_data.get("created_at"),
                created_at=conv["created_at"],
            )
        )
    return output


@router.get(
    "/conversations/{conversation_id}/messages",
    response_model=list[MessageItem],
)
async def get_conversation_messages(
    conversation_id: str,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Return all messages in a conversation (oldest first)."""
    # Verify ownership
    conv_check = (
        db.table("conversations")
        .select("id")
        .eq("id", conversation_id)
        .eq("user_id", str(user_id))
        .single()
        .execute()
    )
    if not conv_check.data:
        raise HTTPException(status_code=404, detail="Conversation not found")

    result = (
        db.table("messages")
        .select("id,role,content,created_at")
        .eq("conversation_id", conversation_id)
        .order("created_at", desc=False)
        .execute()
    )
    return result.data or []
