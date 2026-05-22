from pydantic import BaseModel
from typing import Optional, List, Any
from datetime import datetime


class AddressIn(BaseModel):
    address: str
    latitude: Optional[float] = None
    longitude: Optional[float] = None
    contact_person_name: Optional[str] = ""
    contact_person_number: Optional[str] = ""
    is_default: Optional[bool] = False


class AddressOut(AddressIn):
    id: int
    user_id: int

    class Config:
        from_attributes = True


class OrderPlace(BaseModel):
    cart: List[Any] = []
    order_amount: float = 0
    order_note: Optional[str] = ""
    delivery_charge: Optional[float] = 0
    address: Optional[str] = ""
    latitude: Optional[float] = None
    longitude: Optional[float] = None
    contact_person_name: Optional[str] = ""
    contact_person_number: Optional[str] = ""


class OrderStatusUpdate(BaseModel):
    order_status: str


class OrderOut(BaseModel):
    id: int
    user_id: Optional[int] = None
    order_amount: float
    order_status: str
    payment_status: str
    order_note: Optional[str] = ""
    delivery_charge: Optional[float] = 0
    details_count: int = 0
    cart: Optional[List[Any]] = []
    delivery_address: Optional[Any] = {}
    created_at: Optional[datetime] = None
    updated_at: Optional[datetime] = None

    class Config:
        from_attributes = True
