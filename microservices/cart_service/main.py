from fastapi import FastAPI, HTTPException, status
from typing import List
from schemas import CartItem, AddToCartRequest, RemoveFromCartRequest, CartResponse, OrderCreate, OrderResponse
from database import get_db
import os
from datetime import datetime
import requests

app = FastAPI()

MONGO_URI = os.getenv("MONGO_URI", "mongodb://mongo:27017")
DB_NAME = "cart_db"
PRODUCT_SERVICE_URL = os.getenv("PRODUCT_SERVICE_URL", "http://product-service:8002")
DELIVERY_SERVICE_URL = os.getenv("DELIVERY_SERVICE_URL", "http://delivery-service:8004")

# Internal helper to communicate with Product Service to get price
def get_product_price(product_id: str):
    # In a real K8s env, use service name. For local Docker, use service name.
    # For now, just return a dummy price if we can't reach the service, or mock it.
    try:
        response = requests.get(f"{PRODUCT_SERVICE_URL}/products/{product_id}")
        if response.status_code == 200:
            data = response.json()
            return data.get("price", 0.0)
    except:
        pass
    return 10.0 # Default fallback for testing if service not reachable

@app.post("/cart/add")
async def add_to_cart(item: AddToCartRequest):
    db = get_db(MONGO_URI, DB_NAME)
    cart_collection = db["carts"]
    
    # Check if user has a cart
    cart = cart_collection.find_one({"user_id": item.user_id})
    if not cart:
        cart = {"user_id": item.user_id, "items": []}
    
    # Check if item content exists
    found = False
    for i in cart["items"]:
        if i["product_id"] == item.product_id:
            i["quantity"] += item.quantity
            found = True
            break
    
    if not found:
        cart["items"].append({"product_id": item.product_id, "quantity": item.quantity})
        
    cart_collection.update_one(
        {"user_id": item.user_id}, 
        {"$set": {"items": cart["items"]}},
        upsert=True
    )
    return {"message": "Item added to cart"}

@app.post("/cart/remove")
async def remove_from_cart(item: RemoveFromCartRequest):
    db = get_db(MONGO_URI, DB_NAME)
    cart_collection = db["carts"]
    
    cart = cart_collection.find_one({"user_id": item.user_id})
    if cart:
        new_items = [i for i in cart["items"] if i["product_id"] != item.product_id]
        cart_collection.update_one({"user_id": item.user_id}, {"$set": {"items": new_items}})
        
    return {"message": "Item removed from cart"}

@app.get("/cart/{user_id}", response_model=CartResponse)
async def get_cart(user_id: str):
    db = get_db(MONGO_URI, DB_NAME)
    cart = db.carts.find_one({"user_id": user_id})
    if not cart:
        return {"user_id": user_id, "items": []}
    return cart

@app.post("/order/create", response_model=OrderResponse)
async def create_order(order_req: OrderCreate):
    db = get_db(MONGO_URI, DB_NAME)
    cart = db.carts.find_one({"user_id": order_req.user_id})
    
    if not cart or not cart["items"]:
        raise HTTPException(status_code=400, detail="Cart is empty")
        
    total_amount = 0.0
    order_items = []
    
    # Calculate total and snapshot items
    for item in cart["items"]:
        price = get_product_price(item["product_id"])
        total_amount += price * item["quantity"]
        order_items.append({
            "product_id": item["product_id"],
            "quantity": item["quantity"],
            "price_at_purchase": price
        })
        
    new_order = {
        "user_id": order_req.user_id,
        "items": order_items,
        "total_amount": total_amount,
        "created_at": datetime.now(),
        "status": "PLACED"
    }
    
    result = db.orders.insert_one(new_order)
    new_order["_id"] = str(result.inserted_id)
    
    # Clear cart
    db.carts.delete_one({"user_id": order_req.user_id})
    
    # Call delivery service to init status
    try:
        requests.post(f"{DELIVERY_SERVICE_URL}/order/{new_order['_id']}/init")
    except:
        pass
    
    return new_order

@app.get("/orders/{user_id}")
async def get_orders(user_id: str):
    db = get_db(MONGO_URI, DB_NAME)
    orders = []
    for o in db.orders.find({"user_id": user_id}):
        o["_id"] = str(o["_id"])
        orders.append(o)
    return orders

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8003)
