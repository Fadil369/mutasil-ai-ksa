#!/usr/bin/env python3
"""
BRAINSAIT: Mutasil AI Customer Care Backend API
MEDICAL: HIPAA compliant with comprehensive audit logging
BILINGUAL: Arabic-first NLP with advanced language processing
NEURAL: RAG + Fine-tuned GPT integration with BrainSAIT standards

FastAPI backend providing AI-powered customer service for Mutasil platform.
"""

from fastapi import FastAPI, HTTPException, Depends, UploadFile, File, BackgroundTasks
from fastapi.middleware.cors import CORSMiddleware
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from pydantic import BaseModel, Field
from typing import List, Dict, Optional, Any
import logging
from datetime import datetime, timedelta
import hashlib
import json
import numpy as np
from pathlib import Path
import asyncio
import aioredis
import asyncpg
import openai
from sentence_transformers import SentenceTransformer
import speech_recognition as sr
import pydub
from io import BytesIO
import uuid

# BRAINSAIT: Setup comprehensive logging with audit trail
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('mutasil_ai_api.log', encoding='utf-8'),
        logging.StreamHandler()
    ]
)
logger = logging.getLogger(__name__)

# NEURAL: Initialize FastAPI with BrainSAIT configuration
app = FastAPI(
    title="Mutasil AI Customer Care API",
    description="BRAINSAIT-powered AI customer service for Saudi government services",
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc"
)

# BRAINSAIT: CORS configuration for secure cross-origin requests
app.add_middleware(
    CORSMiddleware,
    allow_origins=["https://mutasil.ai", "https://mutasilbus.cst.gov.sa"],
    allow_credentials=True,
    allow_methods=["GET", "POST", "PUT", "DELETE"],
    allow_headers=["*"],
)

# MEDICAL: Security configuration
security = HTTPBearer()
OPENAI_API_KEY = "your-openai-api-key"  # Load from environment
openai.api_key = OPENAI_API_KEY

# NEURAL: Initialize Arabic language models
arabic_embedder = SentenceTransformer('sentence-transformers/paraphrase-multilingual-MiniLM-L12-v2')
speech_recognizer = sr.Recognizer()

# BRAINSAIT: Data models with compliance validation
class UserQuery(BaseModel):
    """BILINGUAL: User query model with language detection"""
    query: str = Field(..., min_length=1, max_length=1000)
    language: str = Field(default="ar", regex="^(ar|en)$")
    session_id: str = Field(..., min_length=8)
    user_role: Optional[str] = Field(default="citizen")
    compliance_level: str = Field(default="HIPAA")

class RAGRetrievalRequest(BaseModel):
    """NEURAL: RAG retrieval request model"""
    query: str = Field(..., min_length=1)
    language: str = Field(default="ar")
    top_k: int = Field(default=5, ge=1, le=20)
    similarity_threshold: float = Field(default=0.7, ge=0.0, le=1.0)
    filters: Optional[Dict[str, Any]] = Field(default_factory=dict)

class AIGenerationRequest(BaseModel):
    """AGENT: AI generation request with conversation context"""
    model: str = Field(default="gpt-4-turbo")
    messages: List[Dict[str, str]]
    max_tokens: int = Field(default=300, ge=50, le=1000)
    temperature: float = Field(default=0.1, ge=0.0, le=1.0)
    session_id: str

class AuditLogEntry(BaseModel):
    """BRAINSAIT: Comprehensive audit log entry"""
    timestamp: datetime
    session_id: str
    action: str
    details: Dict[str, Any]
    user_agent: Optional[str] = None
    compliance_checked: bool = True

class ServiceChunk(BaseModel):
    """NEURAL: RAG service chunk with embeddings"""
    id: str
    text: str
    metadata: Dict[str, Any]
    embedding_vector: Optional[List[float]] = None

# BRAINSAIT: Global state and connections
redis_pool = None
db_pool = None
audit_logger = logging.getLogger('audit')

@app.on_event("startup")
async def startup_event():
    """BRAINSAIT: Initialize database connections and services"""
    global redis_pool, db_pool
    
    try:
        # Initialize Redis for caching
        redis_pool = aioredis.from_url("redis://localhost:6379", decode_responses=True)
        
        # Initialize PostgreSQL for data storage
        db_pool = await asyncpg.create_pool(
            "postgresql://user:password@localhost:5432/mutasil_ai",
            min_size=10,
            max_size=20
        )
        
        logger.info("BRAINSAIT: Successfully initialized all services")
        
    except Exception as e:
        logger.error(f"BRAINSAIT: Startup failed: {e}")
        raise

@app.on_event("shutdown") 
async def shutdown_event():
    """BRAINSAIT: Cleanup resources"""
    global redis_pool, db_pool
    
    if redis_pool:
        await redis_pool.close()
    if db_pool:
        await db_pool.close()
    
    logger.info("BRAINSAIT: Successfully closed all connections")

# BRAINSAIT: Authentication and authorization
async def verify_token(credentials: HTTPAuthorizationCredentials = Depends(security)):
    """MEDICAL: Token verification with HIPAA compliance"""
    token = credentials.credentials
    
    # Implement your token verification logic
    # This should validate JWT tokens and check permissions
    
    if not token:
        raise HTTPException(status_code=401, detail="Missing authentication token")
    
    # Simplified validation - implement proper JWT verification
    if len(token) < 32:
        raise HTTPException(status_code=401, detail="Invalid authentication token")
    
    return {"user_id": "authenticated_user", "role": "citizen"}

# BRAINSAIT: Audit logging endpoint
@app.post("/api/audit")
async def log_audit_event(audit_entry: AuditLogEntry):
    """BRAINSAIT: Comprehensive audit logging for compliance"""
    try:
        # Store in database for long-term retention
        async with db_pool.acquire() as conn:
            await conn.execute("""
                INSERT INTO audit_logs 
                (timestamp, session_id, action, details, user_agent, compliance_checked)
                VALUES ($1, $2, $3, $4, $5, $6)
            """, 
            audit_entry.timestamp,
            audit_entry.session_id, 
            audit_entry.action,
            json.dumps(audit_entry.details),
            audit_entry.user_agent,
            audit_entry.compliance_checked
            )
        
        # Cache recent events in Redis
        await redis_pool.setex(
            f"audit:{audit_entry.session_id}:{audit_entry.timestamp.isoformat()}",
            3600,  # 1 hour TTL
            json.dumps(audit_entry.dict(), default=str)
        )
        
        audit_logger.info(f"AUDIT: {audit_entry.action} - {audit_entry.details}")
        return {"status": "logged", "timestamp": audit_entry.timestamp}
        
    except Exception as e:
        logger.error(f"BRAINSAIT: Audit logging failed: {e}")
        raise HTTPException(status_code=500, detail="Audit logging failed")

# NEURAL: RAG retrieval endpoint
@app.post("/api/rag/retrieve")
async def retrieve_context(
    request: RAGRetrievalRequest,
    user: Dict = Depends(verify_token)
):
    """NEURAL: Advanced RAG retrieval with semantic search"""
    try:
        start_time = datetime.now()
        
        # Generate query embedding
        query_embedding = arabic_embedder.encode([request.query])[0]
        
        # Retrieve similar chunks from vector database
        async with db_pool.acquire() as conn:
            # Use pgvector for similarity search
            results = await conn.fetch("""
                SELECT 
                    id, 
                    text, 
                    metadata,
                    1 - (embedding <=> $1::vector) AS similarity_score
                FROM service_chunks 
                WHERE 
                    (metadata->>'language' = $2)
                    AND (1 - (embedding <=> $1::vector)) >= $3
                ORDER BY similarity_score DESC
                LIMIT $4
            """, 
            query_embedding.tolist(),
            request.language,
            request.similarity_threshold,
            request.top_k
            )
        
        # Format results
        chunks = []
        for row in results:
            chunks.append({
                "id": row["id"],
                "text": row["text"], 
                "score": float(row["similarity_score"]),
                "metadata": json.loads(row["metadata"])
            })
        
        query_time_ms = (datetime.now() - start_time).total_seconds() * 1000
        
        # Cache results for performance
        cache_key = f"rag:{hashlib.md5(request.query.encode()).hexdigest()}"
        await redis_pool.setex(
            cache_key,
            300,  # 5 minutes TTL
            json.dumps(chunks, ensure_ascii=False)
        )
        
        logger.info(f"NEURAL: RAG retrieval completed - {len(chunks)} chunks in {query_time_ms:.1f}ms")
        
        return {
            "chunks": chunks,
            "total_retrieved": len(chunks),
            "query_time_ms": round(query_time_ms, 2)
        }
        
    except Exception as e:
        logger.error(f"NEURAL: RAG retrieval failed: {e}")
        raise HTTPException(status_code=500, detail="Context retrieval failed")

# AGENT: AI response generation endpoint  
@app.post("/api/ai/generate")
async def generate_ai_response(
    request: AIGenerationRequest,
    background_tasks: BackgroundTasks,
    user: Dict = Depends(verify_token)
):
    """AGENT: Fine-tuned GPT response generation with guardrails"""
    try:
        start_time = datetime.now()
        
        # BRAINSAIT: Validate request for compliance
        if len(request.messages) == 0:
            raise HTTPException(status_code=400, detail="No messages provided")
        
        # Add safety guardrails to system message
        if request.messages[0]["role"] == "system":
            safety_addendum = """

تذكر: 
- لا تقدم مشورة طبية أو قانونية
- التزم بالمعلومات الرسمية المتاحة فقط
- في حالة عدم التأكد، وجّه المستخدم للتواصل مع الدعم المختص"""
            
            request.messages[0]["content"] += safety_addendum
        
        # Call OpenAI API with fine-tuned model
        response = await openai.ChatCompletion.acreate(
            model=request.model,
            messages=request.messages,
            max_tokens=request.max_tokens,
            temperature=request.temperature,
            presence_penalty=0.1,
            frequency_penalty=0.1,
            user=request.session_id
        )
        
        ai_response = response.choices[0].message.content
        generation_time_ms = (datetime.now() - start_time).total_seconds() * 1000
        
        # Background task for analytics and improvement
        background_tasks.add_task(
            analyze_conversation,
            request.messages,
            ai_response,
            request.session_id
        )
        
        logger.info(f"AGENT: AI generation completed in {generation_time_ms:.1f}ms")
        
        return {
            "choices": [{
                "message": {
                    "role": "assistant",
                    "content": ai_response
                },
                "finish_reason": response.choices[0].finish_reason
            }],
            "usage": response.usage,
            "generation_time_ms": round(generation_time_ms, 2)
        }
        
    except Exception as e:
        logger.error(f"AGENT: AI generation failed: {e}")
        raise HTTPException(status_code=500, detail="AI response generation failed")

# BILINGUAL: Speech-to-text endpoint
@app.post("/api/speech/transcribe")
async def transcribe_speech(
    audio: UploadFile = File(...),
    language: str = "ar",
    user: Dict = Depends(verify_token)
):
    """BILINGUAL: Arabic speech recognition with high accuracy"""
    try:
        if not audio.content_type.startswith('audio/'):
            raise HTTPException(status_code=400, detail="Invalid audio file format")
        
        # Read audio file
        audio_data = await audio.read()
        
        # Convert to WAV format if needed
        if audio.content_type != 'audio/wav':
            audio_segment = pydub.AudioSegment.from_file(BytesIO(audio_data))
            wav_buffer = BytesIO()
            audio_segment.export(wav_buffer, format='wav')
            audio_data = wav_buffer.getvalue()
        
        # Perform speech recognition
        with sr.AudioFile(BytesIO(audio_data)) as source:
            audio_content = speech_recognizer.record(source)
            
        # Use Google Speech Recognition with Arabic support
        try:
            if language == "ar":
                text = speech_recognizer.recognize_google(
                    audio_content, 
                    language="ar-SA"
                )
            else:
                text = speech_recognizer.recognize_google(
                    audio_content,
                    language="en-US" 
                )
            
            # Confidence estimation (simplified)
            confidence = 0.85 if len(text) > 5 else 0.6
            
            logger.info(f"BILINGUAL: Speech transcribed - {len(text)} chars, confidence: {confidence}")
            
            return {
                "text": text,
                "confidence": confidence,
                "language": language
            }
            
        except sr.UnknownValueError:
            return {
                "text": "",
                "confidence": 0.0,
                "error": "Could not understand audio"
            }
            
    except Exception as e:
        logger.error(f"BILINGUAL: Speech transcription failed: {e}")
        raise HTTPException(status_code=500, detail="Speech transcription failed")

# NEURAL: Embed and index new service data
@app.post("/api/data/index")
async def index_service_data(
    service_data: List[ServiceChunk],
    background_tasks: BackgroundTasks,
    user: Dict = Depends(verify_token)
):
    """NEURAL: Index new service data for RAG retrieval"""
    try:
        indexed_count = 0
        
        for chunk in service_data:
            # Generate embedding if not provided
            if not chunk.embedding_vector:
                embedding = arabic_embedder.encode([chunk.text])[0]
                chunk.embedding_vector = embedding.tolist()
            
            # Store in database
            async with db_pool.acquire() as conn:
                await conn.execute("""
                    INSERT INTO service_chunks (id, text, metadata, embedding)
                    VALUES ($1, $2, $3, $4::vector)
                    ON CONFLICT (id) DO UPDATE SET
                        text = EXCLUDED.text,
                        metadata = EXCLUDED.metadata,
                        embedding = EXCLUDED.embedding,
                        updated_at = NOW()
                """,
                chunk.id,
                chunk.text,
                json.dumps(chunk.metadata, ensure_ascii=False),
                chunk.embedding_vector
                )
                
            indexed_count += 1
        
        # Background task to update search indices
        background_tasks.add_task(refresh_search_indices)
        
        logger.info(f"NEURAL: Indexed {indexed_count} service chunks")
        
        return {
            "status": "success",
            "indexed_count": indexed_count,
            "message": f"Successfully indexed {indexed_count} service chunks"
        }
        
    except Exception as e:
        logger.error(f"NEURAL: Data indexing failed: {e}")
        raise HTTPException(status_code=500, detail="Data indexing failed")

# BRAINSAIT: Analytics and monitoring endpoint
@app.get("/api/analytics/dashboard")
async def get_analytics_dashboard(user: Dict = Depends(verify_token)):
    """BRAINSAIT: Comprehensive analytics dashboard"""
    try:
        async with db_pool.acquire() as conn:
            # Get conversation statistics
            stats = await conn.fetchrow("""
                SELECT 
                    COUNT(DISTINCT session_id) as total_sessions,
                    COUNT(*) as total_interactions,
                    AVG(CASE WHEN action = 'ai_response' THEN 
                        CAST(details->>'response_length' AS INTEGER) 
                    END) as avg_response_length,
                    COUNT(CASE WHEN action = 'error' THEN 1 END) as error_count
                FROM audit_logs 
                WHERE timestamp >= NOW() - INTERVAL '24 hours'
            """)
            
            # Get popular queries
            popular_queries = await conn.fetch("""
                SELECT 
                    details->>'query' as query,
                    COUNT(*) as frequency
                FROM audit_logs 
                WHERE action = 'user_query' 
                    AND timestamp >= NOW() - INTERVAL '7 days'
                GROUP BY details->>'query'
                ORDER BY frequency DESC
                LIMIT 10
            """)
            
        return {
            "period": "24h",
            "statistics": {
                "total_sessions": stats["total_sessions"],
                "total_interactions": stats["total_interactions"], 
                "avg_response_length": round(stats["avg_response_length"] or 0, 1),
                "error_rate": round((stats["error_count"] / stats["total_interactions"]) * 100, 2) if stats["total_interactions"] > 0 else 0
            },
            "popular_queries": [
                {"query": row["query"], "frequency": row["frequency"]}
                for row in popular_queries
            ]
        }
        
    except Exception as e:
        logger.error(f"BRAINSAIT: Analytics dashboard failed: {e}")
        raise HTTPException(status_code=500, detail="Analytics dashboard failed")

# Background tasks
async def analyze_conversation(messages: List[Dict], response: str, session_id: str):
    """AGENT: Background conversation analysis for improvement"""
    try:
        # Extract conversation insights
        insights = {
            "message_count": len(messages),
            "response_length": len(response),
            "contains_arabic": bool(re.search(r'[\u0600-\u06FF]', response)),
            "session_id": session_id,
            "timestamp": datetime.now().isoformat()
        }
        
        # Store insights for ML training
        await redis_pool.lpush("conversation_insights", json.dumps(insights, ensure_ascii=False))
        
    except Exception as e:
        logger.error(f"AGENT: Conversation analysis failed: {e}")

async def refresh_search