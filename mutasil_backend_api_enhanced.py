#!/usr/bin/env python3
"""
Enhanced Mutasil AI Backend API
BRAINSAIT Integration with Advanced Features
"""

import asyncio
import json
import logging
import os
from datetime import datetime
from typing import Dict, List, Optional, Any
from pathlib import Path

import uvicorn
from fastapi import FastAPI, WebSocket, WebSocketDisconnect, HTTPException, UploadFile, File
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from pydantic import BaseModel
import redis
import openai
from sentence_transformers import SentenceTransformer
import chromadb

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('logs/mutasil_ai.log'),
        logging.StreamHandler()
    ]
)
logger = logging.getLogger(__name__)

# Pydantic models
class ChatMessage(BaseModel):
    message: str
    language: str = "ar"
    user_id: Optional[str] = None
    session_id: Optional[str] = None

class ChatResponse(BaseModel):
    response: str
    confidence: float
    sources: List[str] = []
    suggestions: List[str] = []

class ServiceQuery(BaseModel):
    query: str
    category: Optional[str] = None
    language: str = "ar"

# Enhanced AI Engine
class EnhancedMutasilAI:
    def __init__(self):
        self.embeddings_model = SentenceTransformer('sentence-transformers/paraphrase-multilingual-MiniLM-L12-v2')
        self.chroma_client = chromadb.Client()
        
        # Initialize collections
        try:
            self.services_collection = self.chroma_client.get_collection("mutasil_services")
        except:
            self.services_collection = self.chroma_client.create_collection("mutasil_services")
            self._initialize_knowledge_base()
        
        # Redis connection
        self.redis_client = redis.Redis(
            host=os.getenv('REDIS_HOST', 'localhost'),
            port=int(os.getenv('REDIS_PORT', 6379)),
            decode_responses=True
        )
        
        # OpenAI configuration
        openai.api_key = os.getenv('OPENAI_API_KEY')
        
    def _initialize_knowledge_base(self):
        """Initialize the knowledge base with Saudi government services"""
        services_data = [
            {
                "id": "absher_1",
                "text": "أبشر هي منصة إلكترونية موحدة تقدم الخدمات الحكومية للمواطنين والمقيمين في المملكة العربية السعودية",
                "category": "digital_services",
                "metadata": {"service": "absher", "type": "platform"}
            },
            {
                "id": "passport_1", 
                "text": "خدمات الجوازات تشمل إصدار وتجديد الجوازات السعودية وتأشيرات الدخول والخروج",
                "category": "passport_services",
                "metadata": {"service": "passport", "type": "document"}
            },
            {
                "id": "civil_affairs_1",
                "text": "الأحوال المدنية تقدم خدمات الهوية الوطنية وشهادات الميلاد والوفاة والزواج",
                "category": "civil_affairs",
                "metadata": {"service": "civil_affairs", "type": "document"}
            }
        ]
        
        for service in services_data:
            embedding = self.embeddings_model.encode([service["text"]])
            self.services_collection.add(
                embeddings=embedding.tolist(),
                documents=[service["text"]],
                metadatas=[service["metadata"]],
                ids=[service["id"]]
            )
    
    async def process_query(self, query: str, language: str = "ar", user_id: str = None) -> ChatResponse:
        """Process user query with RAG and generate response"""
        try:
            # Get query embedding
            query_embedding = self.embeddings_model.encode([query])
            
            # Retrieve relevant context
            results = self.services_collection.query(
                query_embeddings=query_embedding.tolist(),
                n_results=3
            )
            
            context = ""
            sources = []
            if results['documents'] and results['documents'][0]:
                context = "\n".join(results['documents'][0])
                sources = [f"مصدر {i+1}" for i in range(len(results['documents'][0]))]
            
            # Generate AI response
            system_prompt = f"""أنت مساعد ذكي لمنصة متصل الحكومية السعودية. 

السياق المتاح:
{context}

قواعد الإجابة:
- استخدم العربية الفصحى الواضحة
- كن مختصراً ومفيداً
- اذكر المصادر المتاحة
- قدم اقتراحات إضافية إن أمكن
- إذا لم تجد معلومات كافية، اطلب توضيحاً"""

            response = await openai.ChatCompletion.acreate(
                model="gpt-3.5-turbo",
                messages=[
                    {"role": "system", "content": system_prompt},
                    {"role": "user", "content": query}
                ],
                max_tokens=500,
                temperature=0.7
            )
            
            ai_response = response.choices[0].message.content
            
            # Generate suggestions
            suggestions = await self._generate_suggestions(query, context)
            
            # Cache response
            if user_id:
                cache_key = f"user:{user_id}:last_query"
                self.redis_client.setex(cache_key, 3600, json.dumps({
                    "query": query,
                    "response": ai_response,
                    "timestamp": datetime.now().isoformat()
                }))
            
            return ChatResponse(
                response=ai_response,
                confidence=0.85,
                sources=sources,
                suggestions=suggestions
            )
            
        except Exception as e:
            logger.error(f"Error processing query: {str(e)}")
            return ChatResponse(
                response="عذراً، حدث خطأ في معالجة استفسارك. يرجى المحاولة مرة أخرى.",
                confidence=0.0,
                sources=[],
                suggestions=["تحقق من صياغة السؤال", "جرب استخدام كلمات مختلفة"]
            )
    
    async def _generate_suggestions(self, query: str, context: str) -> List[str]:
        """Generate contextual suggestions"""
        suggestions = [
            "كيف يمكنني التسجيل في أبشر؟",
            "ما هي المستندات المطلوبة؟",
            "أين أجد رقم الطلب؟"
        ]
        return suggestions[:3]

# FastAPI app
app = FastAPI(
    title="Mutasil AI API",
    description="BRAINSAIT-powered AI customer care for Saudi government services",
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

# Initialize AI engine
ai_engine = EnhancedMutasilAI()

# WebSocket connection manager
class ConnectionManager:
    def __init__(self):
        self.active_connections: List[WebSocket] = []
    
    async def connect(self, websocket: WebSocket):
        await websocket.accept()
        self.active_connections.append(websocket)
    
    def disconnect(self, websocket: WebSocket):
        self.active_connections.remove(websocket)
    
    async def send_personal_message(self, message: str, websocket: WebSocket):
        await websocket.send_text(message)

manager = ConnectionManager()

# API Routes
@app.get("/")
async def root():
    return {"message": "Mutasil AI API v2.0 - BRAINSAIT Enhanced", "status": "active"}

@app.get("/health")
async def health_check():
    return {
        "status": "healthy",
        "timestamp": datetime.now().isoformat(),
        "version": "2.0.0"
    }

@app.post("/api/chat", response_model=ChatResponse)
async def chat_endpoint(message: ChatMessage):
    """Main chat endpoint"""
    try:
        response = await ai_engine.process_query(
            query=message.message,
            language=message.language,
            user_id=message.user_id
        )
        return response
    except Exception as e:
        logger.error(f"Chat endpoint error: {str(e)}")
        raise HTTPException(status_code=500, detail="Internal server error")

@app.post("/api/services/search")
async def search_services(query: ServiceQuery):
    """Search government services"""
    try:
        # Search in knowledge base
        query_embedding = ai_engine.embeddings_model.encode([query.query])
        results = ai_engine.services_collection.query(
            query_embeddings=query_embedding.tolist(),
            n_results=5
        )
        
        services = []
        if results['documents'] and results['documents'][0]:
            for i, doc in enumerate(results['documents'][0]):
                services.append({
                    "title": f"خدمة {i+1}",
                    "description": doc,
                    "category": query.category or "general",
                    "relevance": 0.9 - (i * 0.1)
                })
        
        return {"services": services, "total": len(services)}
    
    except Exception as e:
        logger.error(f"Service search error: {str(e)}")
        raise HTTPException(status_code=500, detail="Search error")

@app.websocket("/ws/chat")
async def websocket_endpoint(websocket: WebSocket):
    """WebSocket endpoint for real-time chat"""
    await manager.connect(websocket)
    try:
        while True:
            data = await websocket.receive_text()
            message_data = json.loads(data)
            
            # Process message
            response = await ai_engine.process_query(
                query=message_data.get("message", ""),
                language=message_data.get("language", "ar"),
                user_id=message_data.get("user_id")
            )
            
            # Send response
            await manager.send_personal_message(
                json.dumps({
                    "type": "response",
                    "data": response.dict()
                }),
                websocket
            )
            
    except WebSocketDisconnect:
        manager.disconnect(websocket)
    except Exception as e:
        logger.error(f"WebSocket error: {str(e)}")
        await manager.send_personal_message(
            json.dumps({
                "type": "error",
                "message": "حدث خطأ في الاتصال"
            }),
            websocket
        )

@app.post("/api/upload")
async def upload_file(file: UploadFile = File(...)):
    """File upload endpoint"""
    try:
        # Create uploads directory
        upload_dir = Path("uploads")
        upload_dir.mkdir(exist_ok=True)
        
        # Save file
        file_path = upload_dir / file.filename
        with open(file_path, "wb") as buffer:
            content = await file.read()
            buffer.write(content)
        
        return {
            "filename": file.filename,
            "size": len(content),
            "type": file.content_type,
            "message": "تم رفع الملف بنجاح"
        }
    
    except Exception as e:
        logger.error(f"File upload error: {str(e)}")
        raise HTTPException(status_code=500, detail="File upload failed")

if __name__ == "__main__":
    # Create logs directory
    Path("logs").mkdir(exist_ok=True)
    Path("uploads").mkdir(exist_ok=True)
    
    # Run the server
    uvicorn.run(
        "mutasil_backend_api_enhanced:app",
        host="0.0.0.0",
        port=8000,
        reload=True,
        log_level="info"
    )
