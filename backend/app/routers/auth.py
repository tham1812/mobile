from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from app.db.database import get_db
from app.models.user import User
from app.schemas.user import UserRegister, UserLogin, UserOut, TokenResponse
from app.core.security import hash_password, verify_password, create_access_token

router = APIRouter(prefix="/api/v1/auth", tags=["auth"])


def _default_name(email: str) -> str:
    return email.split("@")[0].replace(".", " ").replace("_", " ").title()


def _default_phone(email: str) -> str:
    s = sum(ord(c) for c in email) % 1_000_000_000
    return f"0{s:09d}"


@router.post("/register", response_model=TokenResponse)
def register(payload: UserRegister, db: Session = Depends(get_db)):
    existing = db.query(User).filter(User.email == payload.email).first()
    if existing:
        raise HTTPException(status_code=400, detail="Email đã được đăng ký")

    user = User(
        email    = payload.email,
        password = hash_password(payload.password),
        f_name   = payload.f_name or _default_name(payload.email),
        phone    = payload.phone  or _default_phone(payload.email),
    )
    db.add(user)
    db.commit()
    db.refresh(user)

    token = create_access_token({"sub": user.email})
    return {"token": token, "user": user}


@router.post("/login", response_model=TokenResponse)
def login(payload: UserLogin, db: Session = Depends(get_db)):
    user = db.query(User).filter(User.email == payload.email).first()
    if not user:
        raise HTTPException(status_code=404, detail="Tài khoản không tồn tại")
    if not verify_password(payload.password, user.password):
        raise HTTPException(status_code=401, detail="Sai mật khẩu")

    token = create_access_token({"sub": user.email})
    return {"token": token, "user": user}
