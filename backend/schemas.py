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