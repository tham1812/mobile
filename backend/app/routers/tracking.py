
import asyncio
import math
import json
from fastapi import APIRouter, WebSocket, WebSocketDisconnect, HTTPException
from sqlalchemy.orm import Session
from fastapi import Depends
from app.db.database import get_db
from app.models.order import Order

router = APIRouter(prefix="/api/v1/tracking", tags=["tracking"])

# ──  (điểm xuất phát của shipper) ─────────────────────────────
RESTAURANT_LAT = 21.0478  
RESTAURANT_LNG = 105.7826

# ── Active WebSocket connections: order_id → list[WebSocket] ─────────────────
_connections: dict[int, list[WebSocket]] = {}


def _interpolate_points(
    start_lat: float, start_lng: float,
    end_lat: float, end_lng: float,
    steps: int = 60,
) -> list[tuple[float, float]]:
    """Tạo danh sách điểm trung gian từ start → end (đường thẳng đơn giản)."""
    points = []
    for i in range(steps + 1):
        t = i / steps
        lat = start_lat + (end_lat - start_lat) * t
        lng = start_lng + (end_lng - start_lng) * t
        # Thêm noise nhỏ để trông tự nhiên hơn
        noise_lat = (math.sin(i * 0.5) * 0.0002)
        noise_lng = (math.cos(i * 0.3) * 0.0002)
        points.append((lat + noise_lat, lng + noise_lng))
    return points


# ── REST endpoint: lấy trạng thái ban đầu ────────────────────────────────────

@router.get("/order/{order_id}/info")
def get_tracking_info(order_id: int, db: Session = Depends(get_db)):
    """Trả về thông tin cần thiết để hiển thị bản đồ ban đầu."""
    order = db.query(Order).filter(Order.id == order_id).first()
    if not order:
        raise HTTPException(status_code=404, detail="Không tìm thấy đơn hàng")
    if order.order_status != "delivering":
        raise HTTPException(
            status_code=400,
            detail=f"Đơn hàng đang ở trạng thái '{order.order_status}', chưa được giao"
        )

    delivery = order.delivery_address or {}
    dest_lat = float(delivery.get("latitude") or 21.0245)
    dest_lng = float(delivery.get("longitude") or 105.8412)

    return {
        "order_id"       : order_id,
        "order_status"   : order.order_status,
        "restaurant"     : {"lat": RESTAURANT_LAT, "lng": RESTAURANT_LNG},
        "destination"    : {"lat": dest_lat, "lng": dest_lng},
        "delivery_address": delivery.get("address", ""),
        "contact_name"   : delivery.get("contact_person_name", ""),
    }


# ── WebSocket: stream vị trí shipper ─────────────────────────────────────────

@router.websocket("/order/{order_id}/ws")
async def tracking_websocket(
    websocket: WebSocket,
    order_id: int,
    db: Session = Depends(get_db),
):
    await websocket.accept()

    # Kiểm tra đơn hàng
    order = db.query(Order).filter(Order.id == order_id).first()
    if not order or order.order_status != "delivering":
        await websocket.send_json({
            "type"   : "error",
            "message": "Đơn hàng không hợp lệ hoặc chưa được giao",
        })
        await websocket.close()
        return

    # Lưu connection
    if order_id not in _connections:
        _connections[order_id] = []
    _connections[order_id].append(websocket)

    delivery   = order.delivery_address or {}
    dest_lat   = float(delivery.get("latitude")  or 21.0245)
    dest_lng   = float(delivery.get("longitude") or 105.8412)

    # Tạo lộ trình simulate: nhà hàng → điểm giữa → đích
    # Thêm waypoint trung gian để đường đi trông thực hơn
    mid_lat = (RESTAURANT_LAT + dest_lat) / 2 + 0.003
    mid_lng = (RESTAURANT_LNG + dest_lng) / 2 - 0.002

    route_part1 = _interpolate_points(RESTAURANT_LAT, RESTAURANT_LNG, mid_lat, mid_lng, steps=30)
    route_part2 = _interpolate_points(mid_lat, mid_lng, dest_lat, dest_lng, steps=30)
    full_route  = route_part1 + route_part2[1:]  # tránh trùng điểm giữa

    total_steps = len(full_route)

    try:
        # Gửi thông tin khởi tạo
        await websocket.send_json({
            "type"        : "init",
            "shipper_lat" : RESTAURANT_LAT,
            "shipper_lng" : RESTAURANT_LNG,
            "dest_lat"    : dest_lat,
            "dest_lng"    : dest_lng,
            "total_steps" : total_steps,
            "eta_seconds" : total_steps * 2,  # ~2 giây/bước
        })

        # Stream từng điểm
        for i, (lat, lng) in enumerate(full_route):
            # Kiểm tra client còn kết nối không
            try:
                await websocket.send_json({
                    "type"      : "location",
                    "lat"       : round(lat, 6),
                    "lng"       : round(lng, 6),
                    "step"      : i + 1,
                    "total"     : total_steps,
                    "progress"  : round((i + 1) / total_steps * 100, 1),
                    "eta_seconds": (total_steps - i - 1) * 2,
                })
            except Exception:
                break

            await asyncio.sleep(2)  # cập nhật mỗi 2 giây

        # Gửi thông báo đã đến nơi
        await websocket.send_json({
            "type"   : "arrived",
            "message": "Shipper đã đến nơi!",
            "lat"    : dest_lat,
            "lng"    : dest_lng,
        })

    except WebSocketDisconnect:
        pass
    finally:
        if order_id in _connections:
            _connections[order_id] = [
                ws for ws in _connections[order_id] if ws != websocket
            ]
            if not _connections[order_id]:
                del _connections[order_id]