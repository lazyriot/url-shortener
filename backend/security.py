from pwdlib import PasswordHash
import os
import jwt
from datetime import datetime, timedelta, timezone
from dotenv import load_dotenv
from fastapi.security import OAuth2PasswordBearer
from fastapi import Depends, HTTPException, status
from database import get_db
from sqlalchemy.orm import Session
from models import User


#PASSWORD HASHING----------

password_hash = PasswordHash.recommended()

def hash_password(password: str):
    return password_hash.hash(password)

def verify_password(original_pass:str, hashed_pass:str):
    return password_hash.verify(original_pass, hashed_pass)

load_dotenv()



#JWT TOKEN GENERATION------

SECRET_KEY = os.getenv("SECRET_KEY")
ALGORITHM = os.getenv("ALGORITHM")
ACCESS_TOKEN_EXPIRE_MINUTES = int(os.getenv("ACCESS_TOKEN_EXPIRE_MINUTES"))

def create_access_token(data: dict):
    to_encode = data.copy()

    expire = datetime.now(timezone.utc) + timedelta(minutes= ACCESS_TOKEN_EXPIRE_MINUTES)
    to_encode.update({"exp": expire})

    encode_jwt = jwt.encode(
        to_encode, SECRET_KEY, algorithm= ALGORITHM
    )
    return encode_jwt



#OAUTH2PASSWORDBEARER------(EXTRACTING THE TOKEN)
oauth2_scheme = OAuth2PasswordBearer(tokenUrl="/auth/signin")


#VERIFYING THE TOKEN-------
def verify_token(token: str):
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms= [ALGORITHM])
        return payload
    
    except jwt.InvalidTokenError:
        return None



def get_current_user(token:str = Depends(oauth2_scheme), db:Session = Depends(get_db)):
    
    payload = verify_token(token)
    if payload is None:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="could not verify credentials")
    
    user_id = payload.get("sub")
    if user_id is None:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="could not verify credentials")
    try:
        user_id = int(user_id)
    except (ValueError, TypeError):
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail= "could not verify credentials")

    user = db.query(User).filter(User.id == int(user_id)).first()
    if user is None:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="user not found")
    return user

