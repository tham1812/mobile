from datetime import datetime, timedelta
from jose import JWTError, jwt
from fastapi import Depends, HTTPException
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from sqlalchemy.orm import Session
from app.core.config import settings
from app.db.database import get_db

# Bearer scheme riêng cho admin (để tách biệt với user auth)
admin_bearer = HTTPBearer(auto_error=False)

ADMIN_TOKEN_EXPIRE_MINUTES = 60 * 8  # 8 giờ
ADMIN_TOKEN_TYPE = "admin"


def create_admin_token(admin_id: int, username: str) -> str:
    payload = {
        "sub"  : str(admin_id),
        "name" : username,
        "type" : ADMIN_TOKEN_TYPE,
        "exp"  : datetime.utcnow() + timedelta(minutes=ADMIN_TOKEN_EXPIRE_MINUTES),
    }
    return jwt.encode(payload, settings.SECRET_KEY, algorithm=settings.ALGORITHM)


def decode_admin_token(token: str) -> dict:
    try:
        data = jwt.decode(token, settings.SECRET_KEY, algorithms=[settings.ALGORITHM])
        if data.get("type") != ADMIN_TOKEN_TYPE:
            return {}
        return data
    except JWTError:
        return {}


def get_current_admin(
    credentials: HTTPAuthorizationCredentials = Depends(admin_bearer),
    db: Session = Depends(get_db),
):
    """Dependency: bảo vệ các admin route, trả về admin object."""
    from app.models.admin import Admin

    if not credentials:
        raise HTTPException(status_code=401, detail="Chưa đăng nhập")

    payload = decode_admin_token(credentials.credentials)
    admin_id = payload.get("sub")
    if not admin_id:
        raise HTTPException(status_code=401, detail="Token không hợp lệ")

    admin = db.query(Admin).filter(Admin.id == int(admin_id), Admin.is_active == True).first()
    if not admin:
        raise HTTPException(status_code=401, detail="Tài khoản admin không tồn tại hoặc đã bị khóa")

    return admin
