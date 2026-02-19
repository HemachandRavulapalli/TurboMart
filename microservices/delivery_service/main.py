from fastapi import FastAPI
from database import get_db
import os
from datetime import datetime
from pydantic import BaseModel

app = FastAPI()

MONGO_URI = os.getenv("MONGO_URI", "mongodb://mongo:27017")
DB_NAME = "delivery_db"

class StatusUpdate(BaseModel):
    status: str

@app.post("/order/{order_id}/init")
async def init_status(order_id: str):
    db = get_db(MONGO_URI, DB_NAME)
    if db.deliveries.find_one({"order_id": order_id}):
        return {"message": "Already tracking"}
    
    db.deliveries.insert_one({
        "order_id": order_id,
        "status": "PLACED",
        "updated_at": datetime.now()
    })
    return {"message": "Tracking started"}

@app.get("/order/{order_id}/status")
async def get_status(order_id: str):
    db = get_db(MONGO_URI, DB_NAME)
    status_obj = db.deliveries.find_one({"order_id": order_id})
    if not status_obj:
        return {"status": "UNKNOWN"}
    return {"status": status_obj["status"], "updated_at": status_obj["updated_at"]}

@app.post("/order/{order_id}/update-status")
async def update_status(order_id: str, update: StatusUpdate):
    db = get_db(MONGO_URI, DB_NAME)
    db.deliveries.update_one(
        {"order_id": order_id},
        {"$set": {"status": update.status, "updated_at": datetime.now()}},
        upsert=True
    )
    return {"message": "Status updated"}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8004)
