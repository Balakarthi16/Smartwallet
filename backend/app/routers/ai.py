from datetime import datetime, timezone
import httpx
from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel, Field
from sqlalchemy import func
from sqlalchemy.orm import Session

from ..auth import get_current_user
from ..config import settings
from ..database import get_db
from ..models import Expense, Income, User

router = APIRouter(prefix="/api/v1/ai", tags=["AI Assistant"])


class AiChatRequest(BaseModel):
    question: str = Field(..., min_length=2, max_length=500)


@router.post("/chat")
async def ai_chat(
    payload: AiChatRequest,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    now = datetime.now(timezone.utc)
    month_income = (
        db.query(func.coalesce(func.sum(Income.amount), 0.0))
        .filter(Income.user_id == user.id, func.month(Income.income_date) == now.month)
        .scalar()
    )
    month_expense = (
        db.query(func.coalesce(func.sum(Expense.amount), 0.0))
        .filter(Expense.user_id == user.id, func.month(Expense.expense_date) == now.month)
        .scalar()
    )

    if not settings.ai_api_key:
        raise HTTPException(
            status_code=503,
            detail="AI_API_KEY is not configured in backend .env.",
        )

    prompt = (
        f"You are SmartWallet's educational finance assistant. "
        f"User's current month income: ₹{month_income:.2f}, expenses: ₹{month_expense:.2f}. "
        f"Question: {payload.question}. "
        f"Provide concise, educational budgeting insights. Do not give guaranteed financial advice."
    )

    async with httpx.AsyncClient(timeout=20) as client:
        resp = await client.post(
            f"https://generativelanguage.googleapis.com/v1beta/models/{settings.ai_model}:generateContent",
            params={"key": settings.ai_api_key},
            json={"contents": [{"parts": [{"text": prompt}]}]},
        )
        if resp.status_code != 200:
            raise HTTPException(status_code=502, detail="AI provider request failed.")
        data = resp.json()
        answer = data["candidates"][0]["content"]["parts"][0]["text"]
        return {"answer": answer}
