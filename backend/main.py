import os
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles

from app.db.database import engine, Base
import app.models 

from app.routers import auth, customer, products, config, admin, tracking

# đọc models để tạo bảng
Base.metadata.create_all(bind=engine)

app = FastAPI(
    title="DBFood API",
    version="2.0.0",
    description="Backend cho app đặt đồ ăn DBFood",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


app.mount("/images", StaticFiles(directory="images"), name="images")


app.include_router(auth.router)
app.include_router(customer.router)
app.include_router(products.router)
app.include_router(config.router)
app.include_router(admin.router)
app.include_router(tracking.router)


@app.get("/")
def root():
    return {"message": "DBFood API v2.0 — Running ✅"}




# BASE_DIR  = os.path.dirname(os.path.abspath(__file__))
# IMAGE_DIR = os.path.join(BASE_DIR, "..", "new", "images")
# if os.path.isdir(IMAGE_DIR):
#     app.mount("/images", StaticFiles(directory=IMAGE_DIR), name="images")