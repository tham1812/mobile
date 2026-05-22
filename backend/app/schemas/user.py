from pydantic import BaseModel, EmailStr
from typing import Optional
from datetime import datetime


class UserRegister(BaseModel):
    email: str
    password: str
    f_name: Optional[str] = None
    phone: Optional[str] = None


class UserLogin(BaseModel):
    email: str
    password: str


class UserOut(BaseModel):
    id: int
    f_name: str
    email: str
    phone: Optional[str] = None
    oder_count: int = 0

    class Config:
        from_attributes = True


class TokenResponse(BaseModel):
    token: str
    user: UserOut
