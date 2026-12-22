from database import Base
from sqlalchemy import Integer, Column, String, DateTime, ForeignKey
from sqlalchemy.sql import func

class User(Base):
    __tablename__ = "users"

    id = Column(Integer, primary_key = True, index = True)
    username = Column(String, nullable = False)
    email = Column(String(50), unique = True, nullable = False)
    hashed_pass = Column(String(255), nullable = False)
    created_at = Column(DateTime(timezone=True), server_default = func.now())

class Url(Base):
    __tablename__ = "urls"

    id = Column(Integer, primary_key = True, index = True)
    original_url = Column(String, nullable=False)
    short_code = Column(String(8), nullable= False, unique= True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable= False)
    clicks = Column(Integer, nullable = False, default=0)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    expires_at = Column(DateTime(timezone=True), nullable= True)