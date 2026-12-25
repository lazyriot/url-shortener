from fastapi import APIRouter, Depends, HTTPException, status
from models import Url, User
from database import get_db
from sqlalchemy.orm import Session
from schemas import UrlResponse, UrlCreate
from security import get_current_user
from utils import unique_code
from fastapi.responses import RedirectResponse

router = APIRouter(prefix="/urls", tags=["shortened url"])

@router.post("/", response_model= UrlResponse)
def create_url(url: UrlCreate ,current_user:User = Depends(get_current_user), db:Session = Depends(get_db)):
    code = unique_code(db)
    new_url = Url(
        original_url = url.original_url,
        user_id = current_user.id,
        short_code = code
    )
    db.add(new_url)
    db.commit()
    db.refresh(new_url)
    return new_url

@router.get("/", response_model= list[UrlResponse])
def get_url(db:Session = Depends(get_db), current_user:User = Depends(get_current_user)):
    urls = db.query(Url).filter(Url.user_id == current_user.id).all()
    if urls is None:
        raise HTTPException(status_code= status.HTTP_404_NOT_FOUND, detail="url not found")
    return urls

@router.delete("/{url_id}")
def delete_url(url_id : int, db:Session = Depends(get_db), current_user:User = Depends(get_current_user)):
    url = db.query(Url).filter(Url.id == url_id, Url.user_id == current_user.id).first()
    if url is None:
            raise HTTPException(status_code= status.HTTP_404_NOT_FOUND, detail="url not found")
    db.delete(url)
    db.commit()
    return {"Message": "url deleted successfully"}



public_router = APIRouter()

@public_router.get("/{short_code}")
def redirect_url(short_code:str, db:Session = Depends(get_db)):
     url = db.query(Url).filter(Url.short_code == short_code).first()
     if url is None:
          raise HTTPException(status_code= status.HTTP_404_NOT_FOUND, detail="url not found")
     url.clicks +=1
     db.commit()
     return RedirectResponse(url =url.original_url, status_code= 302 )