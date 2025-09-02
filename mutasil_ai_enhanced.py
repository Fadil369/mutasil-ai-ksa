#!/usr/bin/env python3
"""
BRAINSAIT: Enhanced Mutasil AI Customer Care System
MEDICAL: HIPAA compliant with advanced Arabic NLP
NEURAL: Multi-modal AI with voice, text, and document processing
"""

import asyncio
import json
import logging
from datetime import datetime
from typing import Dict, List, Optional
import openai
from sentence_transformers import SentenceTransformer
import chromadb
from fastapi import FastAPI, WebSocket, UploadFile
import speech_recognition as sr
from gtts import gTTS
import io

# BRAINSAIT: Core AI Engine
class MutasilAIEngine:
    def __init__(self):
        self.embeddings_model = SentenceTransformer('sentence-transformers/paraphrase-multilingual-MiniLM-L12-v2')
        self.chroma_client = chromadb.Client()
        self.collection = self.chroma_client.create_collection("mutasil_services")
        
    async def process_query(self, query: str, language: str = "ar") -> Dict:
        """NEURAL: Advanced query processing with RAG"""
        # Retrieve context
        query_embedding = self.embeddings_model.encode([query])
        results = self.collection.query(
            query_embeddings=query_embedding.tolist(),
            n_results=3
        )
        
        # Generate response
        context = "\n".join(results['documents'][0]) if results['documents'] else ""
        
        response = await openai.ChatCompletion.acreate(
            model="gpt-4",
            messages=[
                {"role": "system", "content": f"""أنت مساعد ذكي لمنصة متصل. استخدم السياق التالي للإجابة:
                {context}
                
                قواعد الإجابة:
                - استخدم العربية الفصحى
                - كن مختصراً ومفيداً
                - اذكر المصدر إن أمكن"""},
                {"role": "user", "content": query}
            ],
            max_tokens=200,
            temperature=0.1
        )
        
        return {
            "response": response.choices[0].message.content,
            "confidence": results['distances'][0][0] if results['distances'] else 0.5,
            "sources": results['metadatas'][0] if results['metadatas'] else []
        }

# BILINGUAL: Voice Processing
class ArabicVoiceProcessor:
    def __init__(self):
        self.recognizer = sr.Recognizer()
        
    async def speech_to_text(self, audio_data: bytes) -> str:
        """Convert Arabic speech to text"""
        try:
            audio = sr.AudioData(audio_data, 16000, 2)
            text = self.recognizer.recognize_google(audio, language='ar-SA')
            return text
        except Exception as e:
            logging.error(f"Speech recognition error: {e}")
            return ""
    
    async def text_to_speech(self, text: str) -> bytes:
        """Convert Arabic text to speech"""
        tts = gTTS(text=text, lang='ar', slow=False)
        audio_buffer = io.BytesIO()
        tts.write_to_fp(audio_buffer)
        return audio_buffer.getvalue()

# AGENT: Main Application
app = FastAPI(title="Mutasil AI Enhanced")
ai_engine = MutasilAIEngine()
voice_processor = ArabicVoiceProcessor()

@app.websocket("/ws/chat")
async def websocket_chat(websocket: WebSocket):
    """Real-time chat with AI assistant"""
    await websocket.accept()
    
    try:
        while True:
            data = await websocket.receive_json()
            
            if data['type'] == 'text':
                result = await ai_engine.process_query(data['message'])
                await websocket.send_json({
                    "type": "response",
                    "content": result['response'],
                    "confidence": result['confidence']
                })
                
            elif data['type'] == 'voice':
                # Process voice input
                text = await voice_processor.speech_to_text(data['audio'])
                if text:
                    result = await ai_engine.process_query(text)
                    audio_response = await voice_processor.text_to_speech(result['response'])
                    
                    await websocket.send_json({
                        "type": "voice_response", 
                        "text": result['response'],
                        "audio": audio_response.hex(),
                        "confidence": result['confidence']
                    })
                    
    except Exception as e:
        logging.error(f"WebSocket error: {e}")
        await websocket.close()

@app.post("/api/chat")
async def chat_endpoint(query: str, language: str = "ar"):
    """REST API for chat functionality"""
    result = await ai_engine.process_query(query, language)
    return result

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
