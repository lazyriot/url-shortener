import secrets
import string
from models import Url
from sqlalchemy.orm import Session

def generate_short_code(length:int = 8):
    character = string.ascii_letters + string.digits
    short_code = "".join(secrets.choice(character) for _ in range(length))
    return short_code

# if __name__ == "__main__":
#     print(generate_short_code)

def unique_code(db:Session):
    while True:
        code = generate_short_code()
        existing_url = db.query(Url).filter(Url.short_code == code).first()

        if existing_url is None:
            return code