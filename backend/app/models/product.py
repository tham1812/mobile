from sqlalchemy import Column, Integer, String, Float, DateTime, func
from app.db.database import Base


class Product(Base):
    __tablename__ = "products"

    id          = Column(Integer, primary_key=True, index=True)
    name        = Column(String(200), nullable=False)
    description = Column(String(1000), nullable=True, default="")
    price       = Column(Float, nullable=False)
    stars       = Column(Integer, default=5)
    img         = Column(String(500), nullable=True, default="")
    location    = Column(String(200), nullable=True, default="Hà Nội")
    type_id     = Column(Integer, default=1)   # 1=popular, 2=recommended
    created_at  = Column(DateTime, server_default=func.now())
    updated_at  = Column(DateTime, server_default=func.now(), onupdate=func.now())
