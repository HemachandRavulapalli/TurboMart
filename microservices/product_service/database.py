from pymongo import MongoClient
import os

_client = None

def get_db(uri, db_name):
    global _client
    if _client is None:
        _client = MongoClient(uri)
    return _client[db_name]
