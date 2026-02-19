from pydantic import BaseModel, Field
from typing import Optional, List

class Product(BaseModel):
    id: str = Field(alias="_id")
    name: str
    description: str
    price: float
    category: str
    image_url: str
    available: bool

    class Config:
        populate_by_name = True

class ProductCreate(BaseModel):
    name: str
    description: str
    price: float
    category: str
    image_url: str
    available: bool = True
