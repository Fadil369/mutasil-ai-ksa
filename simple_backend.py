#!/usr/bin/env python3
"""
Simple Mutasil AI Backend API
Minimal version for demonstration
"""

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from datetime import datetime
import uvicorn
import os

# Pydantic models
class ChatMessage(BaseModel):
    message: str
    language: str = "ar"
    user_id: str = None

class ChatResponse(BaseModel):
    response: str
    confidence: float = 0.85
    sources: list = []
    suggestions: list = []

# FastAPI app
app = FastAPI(
    title="Mutasil AI API",
    description="Simple AI customer care for Saudi government services",
    version="2.0.0"
)

# CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/")
async def root():
    return {
        "message": "Mutasil AI API v2.0 - Simple Version", 
        "status": "active",
        "timestamp": datetime.now().isoformat()
    }

@app.get("/health")
async def health_check():
    return {
        "status": "healthy",
        "timestamp": datetime.now().isoformat(),
        "version": "2.0.0"
    }

@app.post("/api/chat", response_model=ChatResponse)
async def chat_endpoint(message: ChatMessage):
    """Simple chat endpoint"""
    try:
        # Simple response logic
        user_message = message.message.lower()
        
        if "أبشر" in message.message or "absher" in user_message:
            response_text = "أبشر هي منصة إلكترونية موحدة تقدم الخدمات الحكومية للمواطنين والمقيمين في المملكة العربية السعودية. يمكنك الوصول إليها عبر الموقع الإلكتروني أو التطبيق المحمول."
            suggestions = ["كيف أسجل في أبشر؟", "ما هي الخدمات المتاحة؟", "مشاكل تسجيل الدخول"]
        elif "جواز" in message.message or "passport" in user_message:
            response_text = "خدمات الجوازات تشمل إصدار وتجديد الجوازات السعودية وتأشيرات الدخول والخروج. يمكنك تقديم الطلبات عبر منصة أبشر أو زيارة مكاتب الجوازات."
            suggestions = ["تجديد الجواز", "إصدار جواز جديد", "رسوم الجواز"]
        elif "هوية" in message.message or "id" in user_message:
            response_text = "الأحوال المدنية تقدم خدمات الهوية الوطنية وشهادات الميلاد والوفاة والزواج. يمكنك الحصول على هذه الخدمات عبر أبشر أو زيارة مكاتب الأحوال المدنية."
            suggestions = ["تجديد الهوية", "استخراج شهادة ميلاد", "تحديث البيانات"]
        else:
            response_text = f"شكراً لك على استفسارك: '{message.message}'. نحن هنا لمساعدتك في جميع الخدمات الحكومية السعودية. يرجى تحديد نوع الخدمة التي تحتاجها."
            suggestions = ["خدمات أبشر", "خدمات الجوازات", "خدمات الأحوال المدنية"]
        
        return ChatResponse(
            response=response_text,
            confidence=0.85,
            sources=["منصة أبشر", "وزارة الداخلية"],
            suggestions=suggestions
        )
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"خطأ في معالجة الطلب: {str(e)}")

@app.post("/api/services/search")
async def search_services(query: dict):
    """Search government services"""
    try:
        search_query = query.get("query", "").lower()
        
        services = []
        if "أبشر" in search_query or "absher" in search_query:
            services.append({
                "title": "منصة أبشر",
                "description": "منصة إلكترونية موحدة للخدمات الحكومية",
                "category": "digital_services",
                "relevance": 0.95
            })
        
        if "جواز" in search_query or "passport" in search_query:
            services.append({
                "title": "خدمات الجوازات",
                "description": "إصدار وتجديد الجوازات والتأشيرات",
                "category": "passport_services", 
                "relevance": 0.90
            })
            
        if not services:
            services = [
                {
                    "title": "الخدمات العامة",
                    "description": "جميع الخدمات الحكومية متاحة عبر أبشر",
                    "category": "general",
                    "relevance": 0.70
                }
            ]
        
        return {"services": services, "total": len(services)}
    
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"خطأ في البحث: {str(e)}")

if __name__ == "__main__":
    # Create logs directory
    os.makedirs("logs", exist_ok=True)
    
    # Run the server
    uvicorn.run(
        "simple_backend:app",
        host="0.0.0.0",
        port=8000,
        reload=True,
        log_level="info"
    )
