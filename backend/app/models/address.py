from sqlalchemy import Column, Integer, String, Float, Boolean, ForeignKey, DateTime, func
from sqlalchemy.orm import relationship
from app.db.database import Base


class Address(Base):
    __tablename__ = "addresses"

    id                    = Column(Integer, primary_key=True, index=True)
    user_id               = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    address               = Column(String(500), nullable=False)
    latitude              = Column(Float, nullable=True)
    longitude             = Column(Float, nullable=True)
    contact_person_name   = Column(String(100), nullable=True)
    contact_person_number = Column(String(20), nullable=True)
    is_default            = Column(Boolean, default=False)
    created_at            = Column(DateTime, server_default=func.now())

    user = relationship("User", backref="addresses")
