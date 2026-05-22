from sqlalchemy import Column, Integer, String, DateTime, func
from app.db.database import Base


class User(Base):
    __tablename__ = "users"

    id       = Column(Integer, primary_key=True, index=True)
    f_name   = Column(String(100), nullable=False)
    email    = Column(String(255), unique=True, index=True, nullable=False)
    phone    = Column(String(20), nullable=True)
    password = Column(String(255), nullable=False)   # bcrypt hash
    oder_count = Column(Integer, default=0)          
    created_at = Column(DateTime, server_default=func.now())
    updated_at = Column(DateTime, server_default=func.now(), onupdate=func.now())
