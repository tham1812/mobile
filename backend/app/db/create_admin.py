import sys
import bcrypt
from app.db.database import SessionLocal, engine, Base
import app.models
from app.models.admin import Admin


def create_admin(username="admin", email="admin@gmail.com", password="Admin@123"):
    Base.metadata.create_all(bind=engine)
    db = SessionLocal()
    try:
        existing = db.query(Admin).filter(Admin.username == username).first()
        if existing:
            print(f"⚠️  Admin '{username}' đã tồn tại")
            return

        hashed = bcrypt.hashpw(password.encode("utf-8"), bcrypt.gensalt()).decode("utf-8")
        admin = Admin(username=username, email=email, password=hashed)
        db.add(admin)
        db.commit()
        print(f"✅ Đã tạo admin:")
        print(f"   Username : {username}")
        print(f"   Email    : {email}")
        print(f"   Password : {password}")
    finally:
        db.close()


if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser()
    parser.add_argument("--username", default="admin")
    parser.add_argument("--email",    default="admin@gmail.com")
    parser.add_argument("--password", default="Admin@123")
    args = parser.parse_args()
    create_admin(args.username, args.email, args.password)
