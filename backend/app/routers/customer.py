from fastapi import APIRouter, Depends, HTTPException
from fastapi.responses import JSONResponse
from sqlalchemy.orm import Session
from app.db.database import get_db
from app.models.user import User
from app.models.address import Address
from app.models.order import Order
from app.schemas.user import UserOut
from app.schemas.order import AddressIn, AddressOut, OrderPlace, OrderOut
from app.core.security import get_current_user_email
from datetime import datetime

router = APIRouter(prefix="/api/v1/customer", tags=["customer"])


def _get_user(email: str, db: Session) -> User:
    user = db.query(User).filter(User.email == email).first()
    if not user:
        raise HTTPException(status_code=404, detail="Không tìm thấy người dùng")
    return user



@router.get("/info", response_model=UserOut)
def customer_info(
    email: str = Depends(get_current_user_email),
    db: Session = Depends(get_db),
):
    return _get_user(email, db)



@router.post("/address/add")
def add_address(
    payload: AddressIn,
    email: str = Depends(get_current_user_email),
    db: Session = Depends(get_db),
):
    user = _get_user(email, db)
    addr = Address(
        user_id               = user.id,
        address               = payload.address,
        latitude              = payload.latitude,
        longitude             = payload.longitude,
        contact_person_name   = payload.contact_person_name,
        contact_person_number = payload.contact_person_number,
        is_default            = payload.is_default,
    )
    db.add(addr)
    db.commit()
    db.refresh(addr)
    return {"status": "success", "message": "Address added", "address": addr}


@router.get("/address/list")
def list_addresses(
    email: str = Depends(get_current_user_email),
    db: Session = Depends(get_db),
):
    user = _get_user(email, db)
    addrs = db.query(Address).filter(Address.user_id == user.id).all()
    return addrs



@router.post("/order/place")
def place_order(
    payload: OrderPlace,
    email: str = Depends(get_current_user_email),
    db: Session = Depends(get_db),
):
    user = _get_user(email, db)

    order = Order(
        user_id        = user.id,
        order_amount   = payload.order_amount,
        order_status   = "pending",
        payment_status = "pending",
        order_note     = payload.order_note or "",
        delivery_charge= payload.delivery_charge or 0,
        details_count  = len(payload.cart),
        cart           = payload.cart,
        delivery_address = {
            "address"               : payload.address,
            "latitude"              : payload.latitude,
            "longitude"             : payload.longitude,
            "contact_person_name"   : payload.contact_person_name,
            "contact_person_number" : payload.contact_person_number,
        },
    )
    db.add(order)

    user.oder_count = (user.oder_count or 0) + 1
    db.commit()
    db.refresh(order)

    return {
        "status"   : "success",
        "message"  : "Order placed successfully",
        "order_id" : order.id,
    }


@router.get("/order/list")
def list_orders(
    email: str = Depends(get_current_user_email),
    db: Session = Depends(get_db),
):
    user = _get_user(email, db)
    orders = (
        db.query(Order)
        .filter(Order.user_id == user.id)
        .order_by(Order.created_at.desc())
        .all()
    )
    return {"status": "success", "orders": orders}
