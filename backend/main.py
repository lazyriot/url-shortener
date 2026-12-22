from database import engine, Base, get_db
import models
from fastapi import FastAPI, Depends
from sqlalchemy.orm import Session
from routes import registration

Base.metadata.create_all(bind = engine)
app = FastAPI()
app.include_router(registration.router)

@app.get("/")
def test(db:Session = Depends(get_db)):
    return "hello"