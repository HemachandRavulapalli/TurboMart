from pydantic import BaseModel, Field
from typing import List, Dict, Optional
from datetime import datetime

class CartItem(BaseModel):
    product_id: str
    quantity: int

class AddToCartRequest(BaseModel):
    user_id: str
    product_id: str
    quantity: int

class RemoveFromCartRequest(BaseModel):
    user_id: str
    product_id: str

class CartResponse(BaseModel):
    user_id: str
    items: List[CartItem]

class OrderCreate(BaseModel):
    user_id: str

class OrderResponse(BaseModel):
    id: str = Field(alias="_id")
    user_id: str
    items: List[dict]
    total_amount: float
    created_at: datetime
    
    class Config:
        populate_by_name = True
