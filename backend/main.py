from database import engine, Base, get_db
from models import User
from fastapi import FastAPI, Depends
# from sqlalchemy.orm import Session
from routes import registration, urls
from security import get_current_user
from fastapi.middleware.cors import CORSMiddleware

Base.metadata.create_all(bind = engine)
app = FastAPI()
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
app.include_router(registration.router)
app.include_router(urls.router)
app.include_router(urls.public_router)

# @app.get("/users/me")
# def test(current_user: User = Depends(get_current_user)):
#     return {
#         "id": current_user.id,
#         "username": current_user.username,
#         "email": current_user.email
# }
@app.get("/")
def test():
    return {
        "message" : "hello world"
    }