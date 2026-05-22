from sqlalchemy import (
    Column, Integer, String, Float, Boolean,
    ForeignKey, DateTime, JSON, func
)
from sqlalchemy.orm import relationship
from app.db.database import Base


class Order(Base):
    __tablename__ = "orders"

    id             = Column(Integer, primary_key=True, index=True)
    user_id        = Column(Integer, ForeignKey("users.id", ondelete="SET NULL"), nullable=True)
    order_amount   = Column(Float, nullable=False, default=0)
    order_status   = Column(String(50), nullable=False, default="pending")
    payment_status = Column(String(50), nullable=False, default="pending")
    order_note     = Column(String(500), nullable=True, default="")
    delivery_charge= Column(Float, default=0)
    details_count  = Column(Integer, default=0)

    # Lưu cart items và địa chỉ giao hàng dạng JSON
    # (linh hoạt, không cần thêm bảng order_items riêng lúc này)
    cart              = Column(JSON, nullable=True, default=list)
    delivery_address  = Column(JSON, nullable=True, default=dict)

    created_at = Column(DateTime, server_default=func.now())
    updated_at = Column(DateTime, server_default=func.now(), onupdate=func.now())

    user = relationship("User", backref="orders")
