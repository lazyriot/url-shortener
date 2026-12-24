from fastapi import FastAPI, APIRouter, Depends, HTTPException, status
from models import User
from database import get_db
from sqlalchemy.orm import Session
import schemas
from security import hash_password, verify_password, create_access_token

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

@router.post("/signin")
def signin(user: schemas.Signin, db:Session = Depends(get_db)):
    existing_user = db.query(User).filter(User.username == user.username).first()
    if existing_user is None:
        raise HTTPException(status_code=401, detail="Invalid credential")
    if not verify_password(user.password, existing_user.hashed_pass):
        raise HTTPException(status_code=401, detail= "Invalid credential")

    access_token = create_access_token(data= {"sub" : str(existing_user.id)})
    return {"Message" : "Login successfull", "acess_toke": access_token, "token_type": "bearer"}
