from datetime import datetime
from typing import Optional
from fastapi import Depends, FastAPI, HTTPException, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from pydantic import BaseModel, Field
from slowapi import Limiter, _rate_limit_exceeded_handler
from slowapi.errors import RateLimitExceeded
from slowapi.util import get_remote_address
from sqlalchemy import func
from sqlalchemy.orm import Session

from .auth import get_current_user
from .config import settings
from .database import Base, engine, get_db
from .models import Budget, Expense, Income, Notification, SavingsGoal, User
from .routers import ai, payments

limiter = Limiter(key_func=get_remote_address)
app = FastAPI(title="SmartWallet Production API", version="1.0.0")
app.state.limiter = limiter
app.add_exception_handler(RateLimitExceeded, _rate_limit_exceeded_handler)
app.include_router(ai.router)
app.include_router(payments.router)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins.split(","),
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.exception_handler(Exception)
async def global_exception_handler(request: Request, exc: Exception):
    return JSONResponse(
        status_code=500,
        content={"detail": "Internal server error", "type": type(exc).__name__},
    )


@app.on_event("startup")
def on_startup():
    Base.metadata.create_all(bind=engine)


@app.get("/health")
def health():
    return {"status": "ok", "environment": settings.environment}


# --- Schemas ---
class IncomeCreate(BaseModel):
    amount: float = Field(..., gt=0)
    description: str = Field(..., min_length=1, max_length=255)
    income_date: datetime


class ExpenseCreate(BaseModel):
    amount: float = Field(..., gt=0)
    payment_method: str = Field(default="UPI", max_length=64)
    notes: Optional[str] = None
    expense_date: datetime


class BudgetCreate(BaseModel):
    category_name: str = Field(..., min_length=1, max_length=64)
    monthly_limit: float = Field(..., gt=0)
    month: int = Field(..., ge=1, le=12)
    year: int = Field(..., ge=2020)


class SavingsGoalCreate(BaseModel):
    title: str = Field(..., min_length=1, max_length=120)
    target_amount: float = Field(..., gt=0)
    target_date: datetime


# --- Dashboard & Financial Endpoints (User-Scoped) ---
@app.get("/api/v1/dashboard")
@limiter.limit("60/minute")
def get_dashboard(
    request: Request,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    total_income = db.query(func.coalesce(func.sum(Income.amount), 0.0)).filter(Income.user_id == user.id).scalar()
    total_expense = db.query(func.coalesce(func.sum(Expense.amount), 0.0)).filter(Expense.user_id == user.id).scalar()
    return {
        "total_income": float(total_income),
        "total_expense": float(total_expense),
        "available_balance": float(total_income - total_expense),
    }


@app.post("/api/v1/income")
def create_income(payload: IncomeCreate, user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    row = Income(user_id=user.id, **payload.model_dump())
    db.add(row)
    db.commit()
    db.refresh(row)
    return row


@app.post("/api/v1/expenses")
def create_expense(payload: ExpenseCreate, user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    row = Expense(user_id=user.id, **payload.model_dump())
    db.add(row)
    db.commit()
    db.refresh(row)
    return row


@app.get("/api/v1/budgets")
def list_budgets(user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    return db.query(Budget).filter(Budget.user_id == user.id).all()


@app.post("/api/v1/budgets")
def create_budget(payload: BudgetCreate, user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    row = Budget(user_id=user.id, **payload.model_dump())
    db.add(row)
    db.commit()
    db.refresh(row)
    return row


@app.get("/api/v1/savings-goals")
def list_goals(user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    return db.query(SavingsGoal).filter(SavingsGoal.user_id == user.id).all()


@app.post("/api/v1/savings-goals")
def create_goal(payload: SavingsGoalCreate, user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    row = SavingsGoal(user_id=user.id, **payload.model_dump())
    db.add(row)
    db.commit()
    db.refresh(row)
    return row


@app.get("/api/v1/notifications")
def list_notifications(user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    return db.query(Notification).filter(Notification.user_id == user.id).order_by(Notification.created_at.desc()).all()
