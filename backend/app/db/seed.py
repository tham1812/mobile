"""
Chạy một lần để seed dữ liệu mẫu:
    python -m app.db.seed
"""
from app.db.database import SessionLocal, engine, Base
import app.models 

from app.models.product import Product

PRODUCTS = [
    # type_id=1 popular
    {"name":"Phở bò đặc biệt","description":"Phở bò đầy đủ tái, chín, gầu, nước dùng đậm đà","price":70000,"stars":5,"img":"/images/pho_bo.png","location":"Hà Nội","type_id":1},
    {"name":"Bún chả Hà Nội","description":"Bún chả nướng than hoa, nước mắm chua ngọt","price":55000,"stars":5,"img":"/images/bun_cha.png","location":"Hà Nội","type_id":1},
    {"name":"Cơm tấm sườn bì chả","description":"Cơm tấm Sài Gòn với sườn nướng, bì và chả trứng","price":80000,"stars":5,"img":"/images/com_tam.png","location":"Hà Nội","type_id":1},
    {"name":"Bún bò Huế","description":"Bún bò cay nhẹ, nước dùng đậm vị miền Trung","price":65000,"stars":5,"img":"/images/bun_bo.png","location":"Hà Nội","type_id":1},
    {"name":"Hủ tiếu Nam Vang","description":"Hủ tiếu với tôm, thịt bằm, trứng cút","price":60000,"stars":4,"img":"/images/hu_tieu.png","location":"Hà Nội","type_id":1},
    {"name":"Cơm gà xối mỡ","description":"Gà chiên giòn ăn kèm cơm và nước mắm","price":55000,"stars":4,"img":"/images/com_ga.png","location":"Hà Nội","type_id":1},
    {"name":"Miến gà","description":"Miến nước gà xé, thanh nhẹ, dễ ăn","price":50000,"stars":4,"img":"/images/mien_ga.png","location":"Hà Nội","type_id":1},
    {"name":"Cơm sườn nướng","description":"Cơm sườn nướng than, thơm và đậm vị","price":58000,"stars":4,"img":"/images/com_suon.png","location":"Hà Nội","type_id":1},
    # type_id=2 recommended
    {"name":"Cơm gà xối mỡ","description":"Cơm gà chiên giòn, ăn kèm dưa leo và nước mắm","price":55000,"stars":4,"img":"/images/com_ga.png","location":"Hà Nội","type_id":2},
    {"name":"Phở bò tái","description":"Phở bò truyền thống với nước dùng đậm đà","price":60000,"stars":5,"img":"/images/pho_bo.png","location":"Hà Nội","type_id":2},
    {"name":"Bún chả","description":"Bún ăn kèm chả nướng và nước mắm chua ngọt","price":50000,"stars":5,"img":"/images/bun_cha.png","location":"Hà Nội","type_id":2},
    {"name":"Cơm sườn nướng","description":"Cơm sườn nướng than, ăn kèm trứng và bì","price":52000,"stars":4,"img":"/images/com_suon.png","location":"Hà Nội","type_id":2},
    {"name":"Hủ tiếu Nam Vang","description":"Hủ tiếu nước với tôm, thịt và trứng cút","price":58000,"stars":4,"img":"/images/hu_tieu.png","location":"Hà Nội","type_id":2},
    {"name":"Bún bò Huế","description":"Bún bò cay nhẹ, nước dùng đậm vị miền Trung","price":65000,"stars":5,"img":"/images/bun_bo.png","location":"Hà Nội","type_id":2},
    {"name":"Cơm tấm sườn bì chả","description":"Cơm tấm đặc trưng Sài Gòn","price":60000,"stars":5,"img":"/images/com_tam_suon_bi_cha.png","location":"Hà Nội","type_id":2},
    {"name":"Miến gà","description":"Miến nước với thịt gà xé và hành phi","price":45000,"stars":4,"img":"/images/mien_ga.png","location":"Hà Nội","type_id":2},
]


def seed():
    Base.metadata.create_all(bind=engine)  
    db = SessionLocal()
    try:
        if db.query(Product).count() == 0:
            db.bulk_insert_mappings(Product, PRODUCTS)
            db.commit()
            print(f"✅ Seeded {len(PRODUCTS)} products")
        else:
            print("ℹ️  Products already seeded, skipping")
    finally:
        db.close()


if __name__ == "__main__":
    seed()
