from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from app.db.database import get_db
from app.models.product import Product

router = APIRouter(prefix="/api/v1/products", tags=["products"])


@router.get("/popular")
def get_popular(db: Session = Depends(get_db)):
    products = db.query(Product).filter(Product.type_id == 1).order_by(Product.id).all()
    return {
        "total_size": len(products),
        "type_id"   : 1,
        "offset"    : 0,
        "products"  : products,
    }


@router.get("/recommended")
def get_recommended(db: Session = Depends(get_db)):
    products = db.query(Product).filter(Product.type_id == 2).order_by(Product.id).all()
    return {
        "total_size": len(products),
        "type_id"   : 2,
        "offset"    : 0,
        "products"  : products,
    }
