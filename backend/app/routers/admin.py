from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel
from sqlalchemy.orm import Session
from app.db.database import get_db
from app.models.product import Product
from app.models.order import Order
from app.models.user import User
from app.models.admin import Admin
from app.schemas.product import ProductCreate, ProductUpdate
from app.schemas.order import OrderStatusUpdate
from app.core.admin_security import create_admin_token, get_current_admin
from datetime import datetime
import bcrypt

router = APIRouter(prefix="/api/v1/admin", tags=["admin"])

VALID_STATUSES = {"pending", "preparing", "delivering", "delivered", "cancelled"}



class AdminLogin(BaseModel):
    username: str
    password: str

class AdminCreate(BaseModel):
    username: str
    email: str
    password: str



@router.post("/login")
def admin_login(payload: AdminLogin, db: Session = Depends(get_db)):
    admin = db.query(Admin).filter(
        Admin.username == payload.username,
        Admin.is_active == True,
    ).first()

    if not admin:
        raise HTTPException(status_code=401, detail="Tên đăng nhập không tồn tại")

    if not bcrypt.checkpw(payload.password.encode("utf-8"), admin.password.encode("utf-8")):
        raise HTTPException(status_code=401, detail="Sai mật khẩu")

    token = create_admin_token(admin.id, admin.username)
    return {
        "status" : "success",
        "token"  : token,
        "admin"  : {
            "id"      : admin.id,
            "username": admin.username,
            "email"   : admin.email,
        },
    }


@router.post("/logout")
def admin_logout(current_admin: Admin = Depends(get_current_admin)):
    # JWT là stateless — logout xử lý ở client (xóa token)
    # Server chỉ xác nhận token hợp lệ rồi trả success
    return {"status": "success", "message": f"Tạm biệt, {current_admin.username}!"}


@router.get("/me")
def admin_me(current_admin: Admin = Depends(get_current_admin)):
    """Kiểm tra token còn hợp lệ không, trả về info admin."""
    return {
        "id"      : current_admin.id,
        "username": current_admin.username,
        "email"   : current_admin.email,
    }


# ── Products (protected) ──────────────────────────────────────────────────────

@router.get("/products")
def admin_list_products(
    db: Session = Depends(get_db),
    _: Admin = Depends(get_current_admin),
):
    products = db.query(Product).order_by(Product.id).all()
    return {"total": len(products), "products": products}


@router.post("/products", status_code=201)
def admin_create_product(
    data: ProductCreate,
    db: Session = Depends(get_db),
    _: Admin = Depends(get_current_admin),
):
    product = Product(**data.model_dump())
    db.add(product)
    db.commit()
    db.refresh(product)
    return {"status": "success", "product": product}


@router.put("/products/{product_id}")
def admin_update_product(
    product_id: int,
    data: ProductUpdate,
    db: Session = Depends(get_db),
    _: Admin = Depends(get_current_admin),
):
    product = db.query(Product).filter(Product.id == product_id).first()
    if not product:
        raise HTTPException(status_code=404, detail="Không tìm thấy món ăn")
    for k, v in data.model_dump().items():
        setattr(product, k, v)
    product.updated_at = datetime.utcnow()
    db.commit()
    db.refresh(product)
    return {"status": "success", "product": product}


@router.delete("/products/{product_id}")
def admin_delete_product(
    product_id: int,
    db: Session = Depends(get_db),
    _: Admin = Depends(get_current_admin),
):
    product = db.query(Product).filter(Product.id == product_id).first()
    if not product:
        raise HTTPException(status_code=404, detail="Không tìm thấy món ăn")
    db.delete(product)
    db.commit()
    return {"status": "success", "message": "Đã xóa món ăn"}


# ── Orders (protected) ────────────────────────────────────────────────────────

@router.get("/orders")
def admin_list_orders(
    db: Session = Depends(get_db),
    _: Admin = Depends(get_current_admin),
):
    orders = db.query(Order).order_by(Order.created_at.desc()).all()
    return {"status": "success", "total": len(orders), "orders": orders}


@router.put("/orders/{order_id}/status")
def admin_update_order_status(
    order_id: int,
    data: OrderStatusUpdate,
    db: Session = Depends(get_db),
    _: Admin = Depends(get_current_admin),
):
    if data.order_status not in VALID_STATUSES:
        raise HTTPException(
            status_code=400,
            detail=f"Trạng thái không hợp lệ. Chọn một trong: {sorted(VALID_STATUSES)}",
        )
    order = db.query(Order).filter(Order.id == order_id).first()
    if not order:
        raise HTTPException(status_code=404, detail="Không tìm thấy đơn hàng")
    order.order_status = data.order_status
    order.updated_at   = datetime.utcnow()
    db.commit()
    db.refresh(order)
    return {"status": "success", "message": "Cập nhật thành công", "order": order}



@router.get("/stats")
def admin_stats(
    db: Session = Depends(get_db),
    _: Admin = Depends(get_current_admin),
):
    total_orders   = db.query(Order).count()
    total_users    = db.query(User).count()
    total_products = db.query(Product).count()

    delivered_orders = db.query(Order).filter(Order.order_status == "delivered").all()
    total_revenue    = sum(o.order_amount for o in delivered_orders)

    status_counts = {}
    for o in db.query(Order).all():
        status_counts[o.order_status] = status_counts.get(o.order_status, 0) + 1

    return {
        "status"             : "success",
        "total_orders"       : total_orders,
        "total_users"        : total_users,
        "total_products"     : total_products,
        "total_revenue"      : total_revenue,
        "order_status_counts": status_counts,
    }
