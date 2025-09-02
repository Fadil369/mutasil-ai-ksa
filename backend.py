#!/usr/bin/env python3
"""
Mutasil AI Backend - Production Version
"""

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from datetime import datetime
import uvicorn

class ChatMessage(BaseModel):
    message: str
    language: str = "ar"

class ChatResponse(BaseModel):
    response: str
    confidence: float = 0.85

app = FastAPI(title="Mutasil AI API", version="2.0.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/")
async def root():
    return {"message": "Mutasil AI API v2.0", "status": "active"}

@app.get("/health")
async def health():
    return {"status": "healthy", "timestamp": datetime.now().isoformat()}

@app.post("/api/chat")
async def chat(message: ChatMessage):
    if "أبشر" in message.message:
        response = "أبشر هي منصة إلكترونية موحدة للخدمات الحكومية السعودية."
    elif "جواز" in message.message:
        response = "خدمات الجوازات متاحة عبر أبشر ومكاتب الجوازات."
    else:
        response = f"شكراً لاستفسارك: {message.message}. كيف يمكنني مساعدتك؟"
    
    return ChatResponse(response=response)

if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8000)
