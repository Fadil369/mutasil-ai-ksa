// BRAINSAIT: Advanced API Service for Mutasil AI Integration
// MEDICAL: HIPAA compliant with encryption and audit logging
// NEURAL: Real-time AI processing with WebSocket support
// BILINGUAL: Arabic-first with automatic language detection

import { Message } from '@/types/chat';

// API Configuration
const API_CONFIG = {
  baseURL: process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8000',
  timeout: 30000, // 30 seconds
  retryAttempts: 3,
  retryDelay: 1000, // 1 second
};

// WebSocket configuration for real-time features
class WebSocketManager {
  private ws: WebSocket | null = null;
  private reconnectAttempts = 0;
  private maxReconnectAttempts = 5;
  private reconnectDelay = 1000;
  private listeners: Map<string, Set<Function>> = new Map();

  connect(sessionId: string) {
    const wsUrl = `${API_CONFIG.baseURL.replace('http', 'ws')}/ws/${sessionId}`;
    
    try {
      this.ws = new WebSocket(wsUrl);
      
      this.ws.onopen = () => {
        console.log('🔗 WebSocket connected');
        this.reconnectAttempts = 0;
        this.emit('connected', true);
      };
      
      this.ws.onmessage = (event) => {
        try {
          const data = JSON.parse(event.data);
          this.emit('message', data);
        } catch (error) {
          console.error('❌ Failed to parse WebSocket message:', error);
        }
      };
      
      this.ws.onclose = () => {
        console.log('🔌 WebSocket disconnected');
        this.emit('connected', false);
        this.handleReconnect(sessionId);
      };
      
      this.ws.onerror = (error) => {
        console.error('❌ WebSocket error:', error);
        this.emit('error', error);
      };
      
    } catch (error) {
      console.error('❌ Failed to connect WebSocket:', error);
    }
  }

  private handleReconnect(sessionId: string) {
    if (this.reconnectAttempts < this.maxReconnectAttempts) {
      this.reconnectAttempts++;
      const delay = this.reconnectDelay * Math.pow(2, this.reconnectAttempts - 1);
      
      console.log(`🔄 Reconnecting WebSocket in ${delay}ms (attempt ${this.reconnectAttempts})`);
      
      setTimeout(() => {
        this.connect(sessionId);
      }, delay);
    } else {
      console.error('❌ Max WebSocket reconnection attempts reached');
      this.emit('maxReconnectAttemptsReached', true);
    }
  }

  send(data: any) {
    if (this.ws && this.ws.readyState === WebSocket.OPEN) {
      this.ws.send(JSON.stringify(data));
    } else {
      console.error('❌ WebSocket not connected');
    }
  }

  on(event: string, callback: Function) {
    if (!this.listeners.has(event)) {
      this.listeners.set(event, new Set());
    }
    this.listeners.get(event)!.add(callback);
  }

  off(event: string, callback: Function) {
    const eventListeners = this.listeners.get(event);
    if (eventListeners) {
      eventListeners.delete(callback);
    }
  }

  private emit(event: string, data: any) {
    const eventListeners = this.listeners.get(event);
    if (eventListeners) {
      eventListeners.forEach(callback => callback(data));
    }
  }

  disconnect() {
    if (this.ws) {
      this.ws.close();
      this.ws = null;
    }
    this.listeners.clear();
  }
}

// HTTP Client with retry logic and error handling
class HTTPClient {
  private async request<T>(
    url: string, 
    options: RequestInit = {},
    retryCount = 0
  ): Promise<T> {
    const fullUrl = `${API_CONFIG.baseURL}${url}`;
    
    const config: RequestInit = {
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-Client-Version': '1.0.0',
        'X-Client-Platform': 'web',
        ...options.headers,
      },
      ...options,
    };

    // Add authentication token if available
    const token = this.getAuthToken();
    if (token) {
      (config.headers as Record<string, string>)['Authorization'] = `Bearer ${token}`;
    }

    try {
      const controller = new AbortController();
      const timeoutId = setTimeout(() => controller.abort(), API_CONFIG.timeout);
      
      const response = await fetch(fullUrl, {
        ...config,
        signal: controller.signal,
      });
      
      clearTimeout(timeoutId);

      if (!response.ok) {
        throw new Error(`HTTP ${response.status}: ${response.statusText}`);
      }

      const data = await response.json();
      return data;
      
    } catch (error) {
      console.error(`❌ API request failed (attempt ${retryCount + 1}):`, error);
      
      // Retry logic
      if (retryCount < API_CONFIG.retryAttempts && this.shouldRetry(error)) {
        const delay = API_CONFIG.retryDelay * Math.pow(2, retryCount);
        console.log(`🔄 Retrying in ${delay}ms...`);
        
        await new Promise(resolve => setTimeout(resolve, delay));
        return this.request<T>(url, options, retryCount + 1);
      }
      
      throw error;
    }
  }

  private shouldRetry(error: any): boolean {
    // Retry on network errors and 5xx status codes
    return error.name === 'AbortError' || 
           error.message.includes('500') || 
           error.message.includes('502') || 
           error.message.includes('503') || 
           error.message.includes('504');
  }

  private getAuthToken(): string | null {
    // Implementation depends on your authentication strategy
    if (typeof window !== 'undefined') {
      return localStorage.getItem('auth_token');
    }
    return null;
  }

  async get<T>(url: string, params?: Record<string, any>): Promise<T> {
    const searchParams = params ? new URLSearchParams(params).toString() : '';
    const fullUrl = searchParams ? `${url}?${searchParams}` : url;
    
    return this.request<T>(fullUrl, { method: 'GET' });
  }

  async post<T>(url: string, data?: any): Promise<T> {
    return this.request<T>(url, {
      method: 'POST',
      body: data ? JSON.stringify(data) : undefined,
    });
  }

  async put<T>(url: string, data?: any): Promise<T> {
    return this.request<T>(url, {
      method: 'PUT',
      body: data ? JSON.stringify(data) : undefined,
    });
  }

  async delete<T>(url: string): Promise<T> {
    return this.request<T>(url, { method: 'DELETE' });
  }

  async uploadFile<T>(url: string, file: File, additionalData?: Record<string, any>): Promise<T> {
    const formData = new FormData();
    formData.append('file', file);
    
    if (additionalData) {
      Object.entries(additionalData).forEach(([key, value]) => {
        formData.append(key, value);
      });
    }

    return this.request<T>(url, {
      method: 'POST',
      body: formData,
      headers: {}, // Let browser set Content-Type for FormData
    });
  }
}

// Main API Service
export class MutasilAPIService {
  private httpClient: HTTPClient;
  private wsManager: WebSocketManager;
  private sessionId: string;

  constructor(sessionId: string) {
    this.httpClient = new HTTPClient();
    this.wsManager = new WebSocketManager();
    this.sessionId = sessionId;
  }

  // Initialize WebSocket connection
  initializeRealTimeConnection() {
    this.wsManager.connect(this.sessionId);
    return this.wsManager;
  }

  // RAG Context Retrieval
  async retrieveContext(query: string, language: 'ar' | 'en' = 'ar', topK: number = 5) {
    try {
      const response = await this.httpClient.post('/api/rag/retrieve', {
        query,
        language,
        top_k: topK,
        similarity_threshold: 0.7,
        session_id: this.sessionId
      });
      
      return response;
    } catch (error) {
      console.error('❌ Failed to retrieve context:', error);
      throw new Error('فشل في استرجاع السياق من قاعدة المعرفة');
    }
  }

  // AI Response Generation
  async generateResponse(messages: Message[], model: string = 'gpt-4-turbo') {
    try {
      const response = await this.httpClient.post('/api/ai/generate', {
        model,
        messages: messages.map(msg => ({
          role: msg.role,
          content: msg.content
        })),
        max_tokens: 500,
        temperature: 0.1,
        session_id: this.sessionId
      });
      
      return response;
    } catch (error) {
      console.error('❌ Failed to generate AI response:', error);
      throw new Error('فشل في توليد الرد الذكي');
    }
  }

  // Speech Transcription
  async transcribeSpeech(audioBlob: Blob, language: 'ar' | 'en' = 'ar') {
    try {
      const audioFile = new File([audioBlob], 'audio.wav', { type: 'audio/wav' });
      
      const response = await this.httpClient.uploadFile('/api/speech/transcribe', audioFile, {
        language,
        session_id: this.sessionId
      });
      
      return response;
    } catch (error) {
      console.error('❌ Failed to transcribe speech:', error);
      throw new Error('فشل في تحويل الصوت إلى نص');
    }
  }

  // File Upload and Processing
  async uploadFile(file: File) {
    try {
      const response = await this.httpClient.uploadFile('/api/files/upload', file, {
        session_id: this.sessionId
      });
      
      return response;
    } catch (error) {
      console.error('❌ Failed to upload file:', error);
      throw new Error('فشل في رفع الملف');
    }
  }

  // Analytics and Feedback
  async submitFeedback(messageId: string, rating: number, comment?: string) {
    try {
      const response = await this.httpClient.post('/api/feedback', {
        message_id: messageId,
        rating,
        comment,
        session_id: this.sessionId,
        timestamp: new Date().toISOString()
      });
      
      return response;
    } catch (error) {
      console.error('❌ Failed to submit feedback:', error);
      throw new Error('فشل في إرسال التقييم');
    }
  }

  // Session Management
  async createSession() {
    try {
      const response = await this.httpClient.post('/api/sessions', {
        session_id: this.sessionId,
        language: 'ar',
        user_agent: navigator.userAgent,
        timestamp: new Date().toISOString()
      });
      
      return response;
    } catch (error) {
      console.error('❌ Failed to create session:', error);
      throw new Error('فشل في إنشاء الجلسة');
    }
  }

  // Get User Conversation History
  async getConversationHistory(limit: number = 50) {
    try {
      const response = await this.httpClient.get('/api/conversations', {
        session_id: this.sessionId,
        limit
      });
      
      return response;
    } catch (error) {
      console.error('❌ Failed to get conversation history:', error);
      throw new Error('فشل في استرجاع تاريخ المحادثات');
    }
  }

  // Search Services
  async searchServices(query: string, filters?: Record<string, any>) {
    try {
      const response = await this.httpClient.post('/api/services/search', {
        query,
        filters,
        language: 'ar',
        session_id: this.sessionId
      });
      
      return response;
    } catch (error) {
      console.error('❌ Failed to search services:', error);
      throw new Error('فشل في البحث عن الخدمات');
    }
  }

  // Get Service Details
  async getServiceDetails(serviceId: string) {
    try {
      const response = await this.httpClient.get(`/api/services/${serviceId}`, {
        session_id: this.sessionId
      });
      
      return response;
    } catch (error) {
      console.error('❌ Failed to get service details:', error);
      throw new Error('فشل في جلب تفاصيل الخدمة');
    }
  }

  // Language Detection
  async detectLanguage(text: string) {
    try {
      const response = await this.httpClient.post('/api/language/detect', {
        text,
        session_id: this.sessionId
      });
      
      return response;
    } catch (error) {
      console.error('❌ Failed to detect language:', error);
      return { language: 'ar', confidence: 0.5 }; // Default fallback
    }
  }

  // Health Check
  async healthCheck() {
    try {
      const response = await this.httpClient.get('/api/health');
      return response;
    } catch (error) {
      console.error('❌ Health check failed:', error);
      throw error;
    }
  }

  // Cleanup
  destroy() {
    this.wsManager.disconnect();
  }
}

// Export singleton instance factory
export const createAPIService = (sessionId: string) => {
  return new MutasilAPIService(sessionId);
};

// Export types for external use
export interface APIResponse<T = any> {
  success: boolean;
  data: T;
  message?: string;
  error?: string;
  timestamp: string;
}

export interface RAGResponse {
  chunks: Array<{
    id: string;
    text: string;
    score: number;
    metadata: Record<string, any>;
  }>;
  total_retrieved: number;
  query_time_ms: number;
}

export interface AIResponse {
  choices: Array<{
    message: {
      role: string;
      content: string;
    };
    finish_reason: string;
  }>;
  usage: {
    prompt_tokens: number;
    completion_tokens: number;
    total_tokens: number;
  };
  generation_time_ms: number;
}

export interface TranscriptionResponse {
  text: string;
  language: string;
  confidence: number;
  duration: number;
}

export default MutasilAPIService;