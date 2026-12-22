from fastapi import FastAPI, APIRouter, Depends
from models import User
from database import get_db
from sqlalchemy.orm import Session
import schemas
from security import hash_password, verify_password

router = APIRouter(prefix="/auth", tags=["Authentication"])

@router.post("/signup", response_model= schemas.UserResponse)
def signup(user: schemas.Signup, db:Session = Depends(get_db)):
    hashed_password = hash_password(user.password)
    new_user = User(
        username = user.username,
        email = user.email,
        hashed_pass = hashed_password
    )
    db.add(new_user)    
    db.commit()
    db.refresh(new_user)
    return new_user
