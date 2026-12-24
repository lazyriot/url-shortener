from database import engine, Base, get_db
from models import User
from fastapi import FastAPI, Depends
from sqlalchemy.orm import Session
from routes import registration
from security import get_current_user

Base.metadata.create_all(bind = engine)
app = FastAPI()
app.include_router(registration.router)

@app.get("/users/me")
def test(current_user: User = Depends(get_current_user)):
    return {
        "id": current_user.id,
        "username": current_user.username,
        "email": current_user.email
    }