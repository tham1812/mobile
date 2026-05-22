from fastapi import APIRouter, HTTPException
from fastapi.responses import JSONResponse
from typing import Optional
from pydantic import BaseModel
import time
from datetime import datetime

router = APIRouter(prefix="/api/v1/admin", tags=["admin"])


_products = [
    {"id": 1,  "name": "Phở bò đặc biệt",      "description": "Phở bò đầy đủ tái, chín, gầu, nước dùng đậm đà",          "price": 70000, "stars": 5, "img": "/images/pho_bo.png",             "location": "Hà Nội", "type_id": 1, "created_at": "2026-01-17 10:09:08", "updated_at": "2026-02-01 08:27:22"},
    {"id": 2,  "name": "Bún chả Hà Nội",        "description": "Bún chả nướng than hoa, nước mắm chua ngọt",                "price": 55000, "stars": 5, "img": "/images/bun_cha.png",            "location": "Hà Nội", "type_id": 1, "created_at": "2026-01-17 10:09:08", "updated_at": "2026-02-01 08:27:22"},
    {"id": 3,  "name": "Cơm tấm sườn bì chả",   "description": "Cơm tấm Sài Gòn với sườn nướng, bì và chả trứng",          "price": 80000, "stars": 5, "img": "/images/com_tam.png",            "location": "Hà Nội", "type_id": 1, "created_at": "2026-02-01 10:00:00", "updated_at": "2026-02-01 10:00:00"},
    {"id": 4,  "name": "Bún bò Huế",             "description": "Bún bò cay nhẹ, nước dùng đậm vị miền Trung",               "price": 65000, "stars": 5, "img": "/images/bun_bo.png",             "location": "Hà Nội", "type_id": 1, "created_at": "2026-02-10 09:30:00", "updated_at": "2026-02-10 09:30:00"},
    {"id": 5,  "name": "Hủ tiếu Nam Vang",       "description": "Hủ tiếu với tôm, thịt bằm, trứng cút",                      "price": 60000, "stars": 4, "img": "/images/hu_tieu.png",           "location": "Hà Nội", "type_id": 1, "created_at": "2026-02-20 08:00:00", "updated_at": "2026-02-20 08:00:00"},
    {"id": 6,  "name": "Cơm gà xối mỡ",          "description": "Gà chiên giòn ăn kèm cơm và nước mắm",                      "price": 55000, "stars": 4, "img": "/images/com_ga.png",            "location": "Hà Nội", "type_id": 1, "created_at": "2026-03-01 11:00:00", "updated_at": "2026-03-01 11:00:00"},
    {"id": 7,  "name": "Miến gà",                "description": "Miến nước gà xé, thanh nhẹ, dễ ăn",                          "price": 50000, "stars": 4, "img": "/images/mien_ga.png",           "location": "Hà Nội", "type_id": 1, "created_at": "2026-03-10 07:30:00", "updated_at": "2026-03-10 07:30:00"},
    {"id": 8,  "name": "Cơm sườn nướng",         "description": "Cơm sườn nướng than, thơm và đậm vị",                        "price": 58000, "stars": 4, "img": "/images/com_suon.png",          "location": "Hà Nội", "type_id": 1, "created_at": "2026-03-20 12:00:00", "updated_at": "2026-03-20 12:00:00"},
    {"id": 9,  "name": "Cơm tấm sườn bì chả",   "description": "Cơm tấm đặc trưng Sài Gòn với sườn, bì và chả",             "price": 60000, "stars": 5, "img": "/images/com_tam_suon_bi_cha.png","location": "Hà Nội", "type_id": 2, "created_at": "2026-03-20 13:00:00", "updated_at": "2026-03-20 13:00:00"},
    {"id": 10, "name": "Miến gà",                "description": "Miến nước với thịt gà xé và hành phi",                        "price": 45000, "stars": 4, "img": "/images/mien_ga.png",           "location": "Hà Nội", "type_id": 2, "created_at": "2026-04-01 07:30:00", "updated_at": "2026-04-01 07:30:00"},
]
_next_id = 11



class ProductCreate(BaseModel):
    name: str
    description: Optional[str] = ""
    price: float
    stars: Optional[int] = 5
    img: Optional[str] = ""
    location: Optional[str] = "Hà Nội"
    type_id: Optional[int] = 1

class ProductUpdate(ProductCreate):
    pass

class OrderStatusUpdate(BaseModel):
    order_status: str



@router.get("/products")
def admin_list_products():
    return {"total": len(_products), "products": _products}


@router.post("/products", status_code=201)
def admin_create_product(data: ProductCreate):
    global _next_id
    now = datetime.utcnow().strftime("%Y-%m-%d %H:%M:%S")
    product = {
        "id": _next_id,
        **data.dict(),
        "created_at": now,
        "updated_at": now,
    }
    _products.append(product)
    _next_id += 1
    return {"status": "success", "product": product}


@router.put("/products/{product_id}")
def admin_update_product(product_id: int, data: ProductUpdate):
    for i, p in enumerate(_products):
        if p["id"] == product_id:
            now = datetime.utcnow().strftime("%Y-%m-%d %H:%M:%S")
            _products[i] = {**p, **data.dict(), "id": product_id, "updated_at": now}
            return {"status": "success", "product": _products[i]}
    raise HTTPException(status_code=404, detail="Không tìm thấy món ăn")


@router.delete("/products/{product_id}")
def admin_delete_product(product_id: int):
    for i, p in enumerate(_products):
        if p["id"] == product_id:
            _products.pop(i)
            return {"status": "success", "message": "Đã xóa món ăn"}
    raise HTTPException(status_code=404, detail="Không tìm thấy món ăn")



def get_all_orders_ref():
    """Trả về reference đến orders dict trong main.py"""
    import main as _main
    return _main.orders

def get_users_ref():
    import main as _main
    return _main.users


@router.get("/orders")
def admin_list_orders():
    """Lấy tất cả đơn hàng của mọi user"""
    all_orders_dict = get_all_orders_ref()
    all_orders = []
    for email, user_orders in all_orders_dict.items():
        for o in user_orders:
            all_orders.append({**o, "_owner_email": email})
    all_orders.sort(key=lambda x: x.get("id", 0), reverse=True)
    return {"status": "success", "total": len(all_orders), "orders": all_orders}


@router.put("/orders/{order_id}/status")
def admin_update_order_status(order_id: int, data: OrderStatusUpdate):
    """Cập nhật trạng thái đơn hàng"""
    valid_statuses = ["pending", "preparing", "delivering", "delivered", "cancelled"]
    if data.order_status not in valid_statuses:
        raise HTTPException(status_code=400, detail=f"Trạng thái không hợp lệ. Dùng: {valid_statuses}")

    all_orders_dict = get_all_orders_ref()
    for email, user_orders in all_orders_dict.items():
        for i, o in enumerate(user_orders):
            if o.get("id") == order_id:
                now = datetime.utcnow().strftime("%Y-%m-%d %H:%M:%S")
                all_orders_dict[email][i]["order_status"] = data.order_status
                all_orders_dict[email][i]["updated_at"] = now
                return {"status": "success", "message": "Cập nhật thành công", "order": all_orders_dict[email][i]}
    raise HTTPException(status_code=404, detail="Không tìm thấy đơn hàng")



@router.get("/stats")
def admin_stats():
    all_orders_dict = get_all_orders_ref()
    users_dict = get_users_ref()

    all_orders = [o for user_orders in all_orders_dict.values() for o in user_orders]

    status_count = {}
    total_revenue = 0.0
    for o in all_orders:
        s = o.get("order_status", "pending")
        status_count[s] = status_count.get(s, 0) + 1
        if s == "delivered":
            total_revenue += float(o.get("order_amount", 0))

    return {
        "status": "success",
        "total_orders": len(all_orders),
        "total_users": len(users_dict),
        "total_revenue": total_revenue,
        "total_products": len(_products),
        "order_status_counts": status_count,
    }
