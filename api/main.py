#!/usr/bin/env python3
"""
Mutasil AI Customer Care Backend API
Production-ready FastAPI backend for Saudi government services
"""

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import List, Optional
import logging
from datetime import datetime
import json

# Setup logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = FastAPI(
    title="Mutasil AI API",
    description="AI customer service for Saudi government services",
    version="1.0.0"
)

# CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Models
class ChatMessage(BaseModel):
    message: str
    language: Optional[str] = "ar"
    user_id: Optional[str] = None

class ChatResponse(BaseModel):
    response: str
    timestamp: datetime
    language: str

# In-memory storage for demo (replace with database in production)
services_data = {
    "passport": {
        "ar": "خدمات الجوازات - تجديد الجواز، إصدار جواز جديد، تأشيرات",
        "en": "Passport Services - Renewal, New Passport, Visas"
    },
    "civil_affairs": {
        "ar": "الأحوال المدنية - شهادات الميلاد، الوفاة، الزواج",
        "en": "Civil Affairs - Birth, Death, Marriage Certificates"
    },
    "labor": {
        "ar": "وزارة العمل - تصاريح العمل، التأمينات الاجتماعية",
        "en": "Ministry of Labor - Work Permits, Social Insurance"
    }
}

@app.get("/")
async def root():
    return {"message": "Mutasil AI API is running"}

@app.get("/health")
async def health_check():
    return {"status": "healthy", "timestamp": datetime.now()}

@app.post("/chat", response_model=ChatResponse)
async def chat(message: ChatMessage):
    try:
        # Simple response logic (replace with AI model in production)
        response_text = process_message(message.message, message.language)
        
        return ChatResponse(
            response=response_text,
            timestamp=datetime.now(),
            language=message.language or "ar"
        )
    except Exception as e:
        logger.error(f"Chat error: {str(e)}")
        raise HTTPException(status_code=500, detail="Internal server error")

@app.get("/services")
async def get_services():
    return services_data

def process_message(message: str, language: str = "ar") -> str:
    """Process user message and return appropriate response"""
    message_lower = message.lower()
    
    # Simple keyword matching (replace with AI model)
    if any(word in message_lower for word in ["جواز", "passport"]):
        return services_data["passport"][language]
    elif any(word in message_lower for word in ["أحوال", "civil"]):
        return services_data["civil_affairs"][language]
    elif any(word in message_lower for word in ["عمل", "labor"]):
        return services_data["labor"][language]
    else:
        if language == "ar":
            return "مرحباً بك في متصل AI. كيف يمكنني مساعدتك اليوم؟"
        else:
            return "Welcome to Mutasil AI. How can I help you today?"

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
