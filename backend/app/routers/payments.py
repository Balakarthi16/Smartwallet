import hashlib
import hmac
import razorpay
from fastapi import APIRouter, Depends, Header, HTTPException, Request
from pydantic import BaseModel, Field
from sqlalchemy.orm import Session

from ..auth import get_current_user
from ..config import settings
from ..database import get_db
from ..models import AuditLog, PaymentRecord, User

router = APIRouter(prefix="/api/v1/payments", tags=["Payments"])


class CreateOrderRequest(BaseModel):
    amount: float = Field(..., gt=0)
    currency: str = Field(default="INR", max_length=8)
    idempotency_key: str = Field(..., min_length=8, max_length=128)


class VerifyPaymentRequest(BaseModel):
    razorpay_order_id: str
    razorpay_payment_id: str
    razorpay_signature: str


@router.post("/create-order")
def create_order(
    payload: CreateOrderRequest,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    existing = (
        db.query(PaymentRecord)
        .filter(PaymentRecord.idempotency_key == payload.idempotency_key)
        .first()
    )
    if existing:
        return existing

    if not settings.razorpay_key_id or not settings.razorpay_key_secret:
        raise HTTPException(
            status_code=503,
            detail="Razorpay sandbox keys not configured in backend .env.",
        )

    client = razorpay.Client(
        auth=(settings.razorpay_key_id, settings.razorpay_key_secret)
    )
    order = client.order.create(
        {
            "amount": int(payload.amount * 100),
            "currency": payload.currency,
            "payment_capture": 1,
        }
    )

    record = PaymentRecord(
        user_id=user.id,
        idempotency_key=payload.idempotency_key,
        provider="razorpay",
        provider_order_id=order["id"],
        amount=payload.amount,
        currency=payload.currency,
        status="created",
    )
    db.add(record)
    db.add(AuditLog(user_id=user.id, action="payment_order_created", resource=order["id"]))
    db.commit()
    db.refresh(record)
    return record


@router.post("/verify")
def verify_payment(
    payload: VerifyPaymentRequest,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    record = (
        db.query(PaymentRecord)
        .filter(
            PaymentRecord.provider_order_id == payload.razorpay_order_id,
            PaymentRecord.user_id == user.id,
        )
        .first()
    )
    if not record:
        raise HTTPException(status_code=404, detail="Payment order not found.")

    body = f"{payload.razorpay_order_id}|{payload.razorpay_payment_id}".encode()
    expected_sig = hmac.new(
        settings.razorpay_key_secret.encode(), body, hashlib.sha256
    ).hexdigest()

    if not hmac.compare_digest(expected_sig, payload.razorpay_signature):
        record.status = "failed"
        db.commit()
        raise HTTPException(status_code=400, detail="Invalid payment signature.")

    record.provider_payment_id = payload.razorpay_payment_id
    record.status = "paid"
    db.add(AuditLog(user_id=user.id, action="payment_verified", resource=record.provider_order_id))
    db.commit()
    return {"status": "paid", "order_id": record.provider_order_id}


@router.post("/webhook")
async def razorpay_webhook(
    request: Request,
    x_razorpay_signature: str = Header(default=""),
):
    raw_body = await request.body()
    expected = hmac.new(
        settings.razorpay_webhook_secret.encode(), raw_body, hashlib.sha256
    ).hexdigest()
    if not hmac.compare_digest(expected, x_razorpay_signature):
        raise HTTPException(status_code=400, detail="Invalid webhook signature.")
    return {"status": "ok"}


@router.get("/history")
def payment_history(
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    return (
        db.query(PaymentRecord)
        .filter(PaymentRecord.user_id == user.id)
        .order_by(PaymentRecord.created_at.desc())
        .all()
    )
