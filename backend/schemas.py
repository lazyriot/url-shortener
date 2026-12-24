from pydantic import BaseModel, EmailStr

class Signup(BaseModel):
    username: str
    email: EmailStr
    password: str

class Signin(BaseModel):
    username: str
    password: str

class UserResponse(BaseModel):
    id: int
    username: str
    email: EmailStr

    model_config = {"from_attributes": True}







class UrlCreate(BaseModel):
    original_url: str


class UrlResponse(BaseModel):
    id: int
    original_url: str
    short_code: str

    model_config = {"from_attributes": True}