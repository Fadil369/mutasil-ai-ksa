// BRAINSAIT: Type definitions for Mutasil AI Chat System
// NEURAL: Comprehensive type safety for AI components
// BILINGUAL: Arabic and English language support
// MEDICAL: HIPAA compliant data structures

export interface Message {
  id: string;
  role: 'user' | 'assistant' | 'system';
  content: string;
  timestamp: Date;
  language: 'ar' | 'en';
  type: 'text' | 'voice' | 'file' | 'image' | 'code' | 'suggestion';
  audio_url?: string;
  file_url?: string;
  reactions?: MessageReaction[];
  isEdited?: boolean;
  isStreaming?: boolean;
  suggestions?: string[];
  metadata?: MessageMetadata;
}

export interface MessageReaction {
  emoji: string;
  count: number;
  users: string[];
}

export interface MessageMetadata {
  service_id?: string;
  confidence_score?: number;
  source_references?: string[];
  compliance_level?: 'HIPAA' | 'NPHIES';
  processing_time?: number;
  model_used?: string;
  tokens_used?: number;
  cost?: number;
}

export interface ChatState {
  messages: Message[];
  isLoading: boolean;
  isTyping: boolean;
  isConnected: boolean;
  theme: 'light' | 'dark' | 'auto';
  language: 'ar' | 'en';
  voiceEnabled: boolean;
  notificationsEnabled: boolean;
  compactMode: boolean;
  showSidebar: boolean;
  isFullscreen: boolean;
}

export interface VoiceState {
  isListening: boolean;
  isPlaying: boolean;
  isProcessing: boolean;
  volume: number;
  language: 'ar' | 'en';
  quality: 'low' | 'medium' | 'high';
}

export interface UserSession {
  id: string;
  userId?: string;
  startTime: Date;
  lastActivity: Date;
  messageCount: number;
  language: 'ar' | 'en';
  userAgent: string;
  ipAddress?: string;
  location?: {
    country: string;
    city: string;
    region: string;
  };
}

export interface ServiceData {
  id: string;
  name_ar: string;
  name_en: string;
  summary_ar: string;
  summary_en: string;
  fees_ar?: string;
  fees_en?: string;
  sla_ar?: string;
  sla_en?: string;
  channels_ar?: string;
  channels_en?: string;
  beneficiaries_ar?: string;
  beneficiaries_en?: string;
  docs_ar?: string;
  docs_en?: string;
  steps_ar?: string;
  steps_en?: string;
  conditions_ar?: string;
  conditions_en?: string;
  category: string;
  department: string;
  isActive: boolean;
  lastUpdated: Date;
}

export interface RAGChunk {
  id: string;
  text: string;
  score: number;
  metadata: {
    service_id: string;
    section: string;
    language: 'ar' | 'en';
    chunk_index: number;
    source_file?: string;
    last_updated: string;
  };
}

export interface AIModelConfig {
  name: string;
  provider: 'openai' | 'anthropic' | 'google' | 'local';
  maxTokens: number;
  temperature: number;
  topP: number;
  frequencyPenalty: number;
  presencePenalty: number;
  stopSequences?: string[];
  systemPrompt: string;
  isDefault: boolean;
}

export interface FileUpload {
  id: string;
  name: string;
  size: number;
  type: string;
  url: string;
  thumbnail?: string;
  status: 'uploading' | 'processing' | 'ready' | 'error';
  progress: number;
  error?: string;
  extractedText?: string;
  metadata?: Record<string, any>;
}

export interface NotificationSettings {
  enabled: boolean;
  sound: boolean;
  vibration: boolean;
  desktop: boolean;
  mobile: boolean;
  email: boolean;
  types: {
    newMessage: boolean;
    mentions: boolean;
    reactions: boolean;
    systemUpdates: boolean;
  };
}

export interface AccessibilitySettings {
  highContrast: boolean;
  fontSize: 'small' | 'medium' | 'large' | 'extra-large';
  reducedMotion: boolean;
  screenReader: boolean;
  keyboardNavigation: boolean;
  voiceCommands: boolean;
  colorBlindMode: 'none' | 'protanopia' | 'deuteranopia' | 'tritanopia';
}

export interface PerformanceMetrics {
  messageLatency: number;
  aiResponseTime: number;
  voiceProcessingTime: number;
  fileUploadTime: number;
  totalMemoryUsage: number;
  networkQuality: 'excellent' | 'good' | 'fair' | 'poor';
  errorRate: number;
  successRate: number;
}

export interface Analytics {
  sessionDuration: number;
  messagesSent: number;
  messagesReceived: number;
  voiceInteractions: number;
  filesUploaded: number;
  reactionsGiven: number;
  servicesQueried: number;
  errorEncountered: number;
  satisfactionRating?: number;
  feedback?: string;
}

export interface Feedback {
  id: string;
  messageId: string;
  sessionId: string;
  rating: 1 | 2 | 3 | 4 | 5;
  category: 'accuracy' | 'helpfulness' | 'speed' | 'language' | 'technical' | 'other';
  comment?: string;
  timestamp: Date;
  resolved: boolean;
  adminResponse?: string;
}

export interface SystemStatus {
  overall: 'operational' | 'degraded' | 'outage';
  services: {
    api: 'operational' | 'degraded' | 'outage';
    ai: 'operational' | 'degraded' | 'outage';
    voice: 'operational' | 'degraded' | 'outage';
    search: 'operational' | 'degraded' | 'outage';
    database: 'operational' | 'degraded' | 'outage';
  };
  lastChecked: Date;
  uptime: number;
  responseTime: number;
}

export interface ErrorInfo {
  code: string;
  message: string;
  details?: any;
  timestamp: Date;
  context?: {
    component: string;
    action: string;
    userId?: string;
    sessionId: string;
  };
  stack?: string;
  userAgent?: string;
}

// API Response Types
export interface APIResponse<T = any> {
  success: boolean;
  data: T;
  message?: string;
  error?: string;
  timestamp: string;
  requestId: string;
}

export interface PaginatedResponse<T> extends APIResponse<T[]> {
  pagination: {
    page: number;
    limit: number;
    total: number;
    hasNext: boolean;
    hasPrevious: boolean;
  };
}

export interface RAGResponse {
  chunks: RAGChunk[];
  total_retrieved: number;
  query_time_ms: number;
  confidence_threshold: number;
}

export interface AIResponse {
  choices: Array<{
    message: {
      role: string;
      content: string;
    };
    finish_reason: string;
    index: number;
  }>;
  usage: {
    prompt_tokens: number;
    completion_tokens: number;
    total_tokens: number;
  };
  model: string;
  generation_time_ms: number;
  cost_usd?: number;
}

export interface TranscriptionResponse {
  text: string;
  language: string;
  confidence: number;
  duration: number;
  words?: Array<{
    word: string;
    start: number;
    end: number;
    confidence: number;
  }>;
}

export interface SearchResponse {
  services: ServiceData[];
  total: number;
  query_time_ms: number;
  suggestions: string[];
  filters_applied: Record<string, any>;
}

// WebSocket Message Types
export interface WebSocketMessage {
  type: 'message' | 'typing' | 'reaction' | 'status' | 'error';
  data: any;
  timestamp: string;
  sessionId: string;
}

export interface TypingIndicator {
  userId: string;
  isTyping: boolean;
  timestamp: Date;
}

// Theme and UI Types
export interface ThemeConfig {
  mode: 'light' | 'dark' | 'auto';
  primaryColor: string;
  secondaryColor: string;
  accentColor: string;
  fontFamily: string;
  fontSize: number;
  borderRadius: number;
  shadows: boolean;
  animations: boolean;
}

export interface UIPreferences {
  theme: ThemeConfig;
  layout: 'comfortable' | 'compact' | 'spacious';
  sidebar: 'visible' | 'hidden' | 'auto';
  messageGrouping: boolean;
  showTimestamps: boolean;
  showAvatars: boolean;
  showReactions: boolean;
  enableEmojis: boolean;
  previewLinks: boolean;
}

// Authentication and Security Types
export interface AuthToken {
  token: string;
  refreshToken: string;
  expiresAt: Date;
  tokenType: 'Bearer';
  scope: string[];
}

export interface User {
  id: string;
  email?: string;
  name?: string;
  avatar?: string;
  role: 'user' | 'admin' | 'moderator';
  language: 'ar' | 'en';
  timezone: string;
  lastLogin: Date;
  preferences: UIPreferences;
  permissions: string[];
}

// Export utility types
export type MessageRole = Message['role'];
export type MessageType = Message['type'];
export type ChatLanguage = Message['language'];
export type ThemeMode = ThemeConfig['mode'];
export type ServiceStatus = SystemStatus['overall'];

// Validation schemas (for runtime type checking)
export const MESSAGE_ROLES = ['user', 'assistant', 'system'] as const;
export const MESSAGE_TYPES = ['text', 'voice', 'file', 'image', 'code', 'suggestion'] as const;
export const LANGUAGES = ['ar', 'en'] as const;
export const THEMES = ['light', 'dark', 'auto'] as const;