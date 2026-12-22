from pwdlib import PasswordHash

password_hash = PasswordHash.recommended()

def hash_password(password: str):
    return password_hash.hash(password)

def verify_password(original_pass:str, hashed_pass:str):
    return password_hash.verify(original_pass, hashed_pass)