# DBFood Admin Panel

Giao diện admin quản lý cho hệ thống đặt đồ ăn DBFood.
Viết bằng **React + Vite**, kết nối với **FastAPI** backend.

---

## Cấu trúc

```
dbfood-admin/
├── src/
│   ├── components/
│   │   ├── Layout.jsx        # Wrapper layout có sidebar
│   │   ├── Sidebar.jsx       # Navigation sidebar
│   │   └── UI.jsx            # Các component dùng chung (Card, Badge, Btn, Modal...)
│   ├── pages/
│   │   ├── Dashboard.jsx     # Tổng quan + biểu đồ
│   │   ├── Products.jsx      # Quản lý món ăn (thêm/sửa/xóa)
│   │   └── Orders.jsx        # Quản lý đơn hàng + cập nhật trạng thái
│   ├── services/
│   │   └── api.js            # Axios calls tới FastAPI
│   ├── App.jsx
│   ├── main.jsx
│   └── index.css
├── admin_routes.py           # ← Copy file này vào thư mục chứa main.py
├── package.json
└── vite.config.js
```

---

## Bước 1 — Cập nhật FastAPI backend

**Copy `admin_routes.py`** vào cùng thư mục với `main.py`, sau đó thêm 2 dòng này vào `main.py`:

```python
# Thêm ở đầu file, sau các import khác
from admin_routes import router as admin_router

# Thêm ngay sau khi tạo app = FastAPI()
app.include_router(admin_router)
```

Khởi động lại FastAPI. Các endpoint mới:

| Method | URL | Mô tả |
|--------|-----|-------|
| GET    | `/api/v1/admin/products` | Lấy tất cả món ăn |
| POST   | `/api/v1/admin/products` | Thêm món mới |
| PUT    | `/api/v1/admin/products/{id}` | Sửa món ăn |
| DELETE | `/api/v1/admin/products/{id}` | Xóa món ăn |
| GET    | `/api/v1/admin/orders` | Lấy tất cả đơn hàng |
| PUT    | `/api/v1/admin/orders/{id}/status` | Cập nhật trạng thái đơn |
| GET    | `/api/v1/admin/stats` | Thống kê tổng quan |

---

## Bước 2 — Chạy React Admin

```bash
cd dbfood-admin
npm install
npm run dev
```

Mở trình duyệt: http://localhost:3000

> Vite proxy đã được cấu hình: mọi request `/api/*` và `/images/*`
> sẽ tự forward đến `http://localhost:8000` (FastAPI).

---

## Tính năng

### Dashboard
- Thống kê: tổng đơn, đơn chờ, doanh thu, số user
- Biểu đồ phân bổ trạng thái đơn hàng
- Danh sách đơn hàng gần đây

### Quản lý món ăn
- Xem danh sách tất cả món với ảnh
- Tìm kiếm theo tên
- **Thêm** món mới (tên, mô tả, giá, sao, ảnh, loại)
- **Sửa** thông tin món
- **Xóa** món (có xác nhận)
- Phân loại: Phổ biến (type_id=1) / Gợi ý (type_id=2)

### Quản lý đơn hàng
- Xem tất cả đơn hàng của mọi người dùng
- Lọc theo trạng thái
- Tìm kiếm theo mã đơn / tên khách
- Xem chi tiết: địa chỉ, danh sách món, tổng tiền
- **Cập nhật trạng thái**: pending → preparing → delivering → delivered / cancelled

---

## Trạng thái đơn hàng

```
pending → preparing → delivering → delivered
                   ↘ cancelled
```
