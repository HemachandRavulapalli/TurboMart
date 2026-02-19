from fastapi import FastAPI, HTTPException
from typing import List, Optional
from schemas import Product, ProductCreate
from database import get_db
import os
from bson.objectid import ObjectId

app = FastAPI()

MONGO_URI = os.getenv("MONGO_URI", "mongodb://mongo:27017")
DB_NAME = "product_db"

@app.get("/products", response_model=List[Product])
async def get_products(category: Optional[str] = None):
    db = get_db(MONGO_URI, DB_NAME)
    query = {}
    if category:
        query["category"] = category
    
    products = []
    for p in db.products.find(query):
        p["_id"] = str(p["_id"])
        products.append(p)
    return products

@app.get("/products/{product_id}", response_model=Product)
async def get_product(product_id: str):
    db = get_db(MONGO_URI, DB_NAME)
    try:
        obj_id = ObjectId(product_id)
    except:
        raise HTTPException(status_code=400, detail="Invalid ID")
        
    p = db.products.find_one({"_id": obj_id})
    if not p:
        raise HTTPException(status_code=404, detail="Product not found")
    
    p["_id"] = str(p["_id"])
    return p

@app.get("/categories")
async def get_categories():
    db = get_db(MONGO_URI, DB_NAME)
    return db.products.distinct("category")

@app.post("/seed")
async def seed_products():
    db = get_db(MONGO_URI, DB_NAME)
    if db.products.count_documents({}) > 0:
        return {"message": "Data already seeded"}
        
    sample_products = [
        {"name": "Milk", "description": "Fresh Milk", "price": 50.0, "category": "Dairy", "image_url": "https://via.placeholder.com/150", "available": True},
        {"name": "Bread", "description": "Whole Wheat Bread", "price": 40.0, "category": "Bakery", "image_url": "https://via.placeholder.com/150", "available": True},
        {"name": "Eggs", "description": "Dozen Eggs", "price": 60.0, "category": "Dairy", "image_url": "https://via.placeholder.com/150", "available": True},
        {"name": "Coke", "description": "Coca Cola 500ml", "price": 40.0, "category": "Beverages", "image_url": "https://via.placeholder.com/150", "available": True},
        {"name": "Chips", "description": "Potato Chips", "price": 20.0, "category": "Snacks", "image_url": "https://via.placeholder.com/150", "available": True},
    ]
    db.products.insert_many(sample_products)
    return {"message": "Seeded"}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8002)
