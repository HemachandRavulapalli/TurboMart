from fastapi import FastAPI, Depends, HTTPException, status, Header
from fastapi.security import OAuth2PasswordRequestForm
from schemas import UserCreate, UserResponse, Token
from database import get_db
from passlib.context import CryptContext
from datetime import datetime
import os
from bson.objectid import ObjectId

app = FastAPI()

pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

MONGO_URI = os.getenv("MONGO_URI", "mongodb://mongo:27017")
DB_NAME = "user_db"

def get_password_hash(password):
    return pwd_context.hash(password)

def verify_password(plain_password, hashed_password):
    return pwd_context.verify(plain_password, hashed_password)

@app.post("/register", response_model=UserResponse)
async def register(user: UserCreate):
    db = get_db(MONGO_URI, DB_NAME)
    users_collection = db["users"]
    
    existing_user = users_collection.find_one({"email": user.email})
    if existing_user:
        raise HTTPException(status_code=400, detail="User already registered")
    
    hashed_password = get_password_hash(user.password)
    new_user = {
        "email": user.email,
        "name": user.name,
        "hashed_password": hashed_password,
        "created_at": datetime.now()
    }
    
    result = users_collection.insert_one(new_user)
    new_user["_id"] = str(result.inserted_id)
    return new_user

@app.post("/login", response_model=Token)
async def login(form_data: OAuth2PasswordRequestForm = Depends()):
    db = get_db(MONGO_URI, DB_NAME)
    users_collection = db["users"]
    
    user = users_collection.find_one({"email": form_data.username})
    if not user or not verify_password(form_data.password, user["hashed_password"]):
        raise HTTPException(status_code=400, detail="Incorrect email or password")
    
    # Simple token for now - just returning user ID
    return {"access_token": str(user["_id"]), "token_type": "bearer"}

@app.get("/profile", response_model=UserResponse)
async def get_profile(authorization: str = Header(None)):
    if not authorization:
        raise HTTPException(status_code=401, detail="Missing token")
    
    token = authorization.replace("Bearer ", "")
    
    db = get_db(MONGO_URI, DB_NAME)
    users_collection = db["users"]
    
    try:
        user_id = ObjectId(token)
    except:
        raise HTTPException(status_code=400, detail="Invalid user ID format in token")

    user = users_collection.find_one({"_id": user_id})
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
        
    user["_id"] = str(user["_id"])
    return user

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8001)
