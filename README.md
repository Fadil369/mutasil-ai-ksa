# 🧠 Mutasil AI - Advanced Chat Interface

[![Next.js](https://img.shields.io/badge/Next.js-14.0-black?style=for-the-badge&logo=next.js)](https://nextjs.org/)
[![TypeScript](https://img.shields.io/badge/TypeScript-5.2-blue?style=for-the-badge&logo=typescript)](https://www.typescriptlang.org/)
[![React](https://img.shields.io/badge/React-18.2-61DAFB?style=for-the-badge&logo=react)](https://reactjs.org/)
[![Tailwind CSS](https://img.shields.io/badge/Tailwind-3.3-38B2AC?style=for-the-badge&logo=tailwind-css)](https://tailwindcss.com/)
[![Framer Motion](https://img.shields.io/badge/Framer%20Motion-10.16-ff69b4?style=for-the-badge&logo=framer)](https://www.framer.com/motion/)

## 🌟 Overview

**Mutasil AI** is a cutting-edge, AI-powered customer service chat interface designed specifically for Saudi government services. Built with modern web technologies and Arabic-first design principles, it provides an intuitive, accessible, and powerful conversational experience.

### 🎯 Key Features

#### 🎨 **Modern UI/UX Design**
- **Glassmorphism Effects**: Beautiful backdrop blur and transparency effects
- **Smooth Animations**: Framer Motion powered micro-interactions and transitions
- **Dark/Light Themes**: Automatic theme switching with system preference detection
- **Arabic-first Design**: RTL layout support with proper Arabic typography
- **Responsive Layout**: Mobile-first design that works perfectly on all devices

#### 🤖 **Advanced AI Integration**
- **RAG (Retrieval Augmented Generation)**: Context-aware responses using vector search
- **Fine-tuned Models**: Custom GPT models trained on Saudi government services
- **Real-time Processing**: WebSocket connections for instant AI responses
- **Multi-language Support**: Seamless Arabic and English conversation switching
- **Intelligent Suggestions**: Contextual quick replies and follow-up questions

#### 🎙️ **Voice Capabilities**
- **Speech-to-Text**: High-quality Arabic voice recognition
- **Text-to-Speech**: Natural Arabic voice synthesis
- **Voice Commands**: Hands-free interaction support
- **Real-time Transcription**: Live voice-to-text conversion

#### 📱 **Progressive Web App (PWA)**
- **Offline Support**: Service worker for offline functionality
- **Push Notifications**: Real-time message notifications
- **App-like Experience**: Install as native app on mobile devices
- **Background Sync**: Automatic sync when connection is restored

#### ♿ **Accessibility & Compliance**
- **WCAG 2.1 AA Compliant**: Full accessibility standards compliance
- **HIPAA Compliant**: Medical-grade data protection and audit logging
- **Screen Reader Support**: Full compatibility with assistive technologies
- **High Contrast Mode**: Enhanced visibility for users with visual impairments
- **Keyboard Navigation**: Complete functionality via keyboard shortcuts

#### 🔧 **Developer Experience**
- **TypeScript First**: Full type safety and IntelliSense support
- **Component-based Architecture**: Reusable and maintainable components
- **Performance Optimized**: Code splitting, lazy loading, and caching
- **Error Boundaries**: Graceful error handling and recovery
- **Comprehensive Testing**: Unit, integration, and e2e test coverage

## 🚀 Quick Start

### Prerequisites

- Node.js 18+ and npm/yarn
- Python 3.9+ (for backend API)
- Modern web browser with WebRTC support

### Installation

1. **Clone the repository**
```bash
git clone https://github.com/your-org/mutasil-ai-chat.git
cd mutasil-ai-chat
```

2. **Install dependencies**
```bash
npm install
# or
yarn install
```

3. **Set up environment variables**
```bash
cp .env.example .env.local
```

Edit `.env.local`:
```env
NEXT_PUBLIC_API_URL=http://localhost:8000
OPENAI_API_KEY=your_openai_api_key
GOOGLE_CLOUD_API_KEY=your_google_cloud_key
```

4. **Start the development server**
```bash
npm run dev
# or
yarn dev
```

5. **Open your browser**
Navigate to `http://localhost:3000` to see the chat interface.

## 🏗️ Architecture

### Frontend Stack
- **Next.js 14**: React framework with App Router
- **TypeScript**: Type-safe JavaScript
- **Tailwind CSS**: Utility-first CSS framework
- **Framer Motion**: Animation library
- **Radix UI**: Accessible component primitives
- **Lucide React**: Beautiful icon library

### Backend Integration
- **FastAPI**: Python web framework (see `mutasil_backend_api.py`)
- **WebSocket**: Real-time bidirectional communication
- **Redis**: Caching and session management
- **PostgreSQL**: Data persistence
- **Vector Database**: Embeddings storage for RAG

### Key Components

#### 🧩 Core Components

**`MutasilAIChatbot`**: Main chat interface component
- Manages chat state and user interactions
- Handles theme switching and preferences
- Coordinates with API services

**`MessageBubble`**: Individual message component
- Supports text, voice, file, and code messages
- Interactive reactions and quick actions
- Accessibility features and keyboard navigation

**`ChatInput`**: Advanced input interface
- Auto-resizing textarea with emoji picker
- Voice recording with visual feedback
- File upload with drag-and-drop support
- Real-time character count and validation

**`AnimatedBackground`**: Dynamic background component
- Floating gradient orbs with smooth animations
- Theme-aware color transitions
- Performance-optimized rendering

#### 🔌 Services

**`MutasilAPIService`**: Comprehensive API client
- HTTP client with retry logic and error handling
- WebSocket manager for real-time features
- File upload with progress tracking
- Automatic language detection

#### 🎨 UI Components

**Button, Badge, Tooltip, Avatar**: Reusable UI primitives
- Consistent design system
- Accessibility features built-in
- Dark/light theme support
- Smooth animations and hover effects

## 📱 Mobile Optimization

### Touch-Friendly Design
- **44px minimum touch targets** for accessibility
- **Gesture support** for common actions (swipe, pinch, etc.)
- **Optimized keyboard** with Arabic layout support
- **Haptic feedback** for interactive elements

### Performance Features
- **Lazy loading** for images and components
- **Virtual scrolling** for long message lists
- **Memory optimization** with message cleanup
- **Network-aware loading** with adaptive quality

### PWA Features
- **App-like experience** with fullscreen mode
- **Offline functionality** with service worker
- **Background synchronization** for message queue
- **Push notifications** for new messages

## 🎯 Advanced Features

### AI-Powered Interactions

#### **Context-Aware Responses**
```typescript
// RAG integration for contextual responses
const context = await apiService.retrieveContext(query, 'ar', 5);
const response = await apiService.generateResponse([...messages], 'gpt-4-turbo');
```

#### **Smart Suggestions**
- Dynamic quick replies based on conversation context
- Service-specific suggestion templates
- User behavior learning for personalized suggestions

### Real-time Features

#### **WebSocket Integration**
```typescript
// Real-time message streaming
const wsManager = apiService.initializeRealTimeConnection();
wsManager.on('message', (data) => {
  // Handle incoming real-time messages
});
```

#### **Typing Indicators**
- Real-time typing status display
- Multi-user typing awareness
- Debounced typing detection

### File Handling

#### **Drag & Drop Upload**
- Multi-file selection support
- File type validation and preview
- Progress tracking with cancellation
- Automatic text extraction from documents

#### **Voice Processing**
- Real-time voice recording with visualization
- Automatic speech recognition (ASR)
- Voice activity detection (VAD)
- Noise reduction and audio enhancement

## 🔧 Configuration

### Theme Customization

```typescript
// Custom theme configuration
const customTheme = {
  mode: 'dark',
  primaryColor: '#3b82f6',
  secondaryColor: '#1e40af',
  accentColor: '#06b6d4',
  fontFamily: 'Tajawal',
  fontSize: 16,
  borderRadius: 12,
  shadows: true,
  animations: true,
};
```

### API Configuration

```typescript
// API service configuration
const apiConfig = {
  baseURL: process.env.NEXT_PUBLIC_API_URL,
  timeout: 30000,
  retryAttempts: 3,
  retryDelay: 1000,
};
```

### PWA Settings

```json
// manifest.json customization
{
  "name": "Mutasil AI",
  "short_name": "Mutasil",
  "description": "AI-powered government services assistant",
  "display": "standalone",
  "orientation": "portrait-primary",
  "theme_color": "#3b82f6",
  "background_color": "#000000"
}
```

## 🧪 Testing

### Unit Tests
```bash
npm run test
# or
yarn test
```

### Integration Tests
```bash
npm run test:integration
# or
yarn test:integration
```

### E2E Tests
```bash
npm run test:e2e
# or
yarn test:e2e
```

### Performance Testing
```bash
npm run lighthouse
# or
yarn lighthouse
```

## 📊 Performance Metrics

### Core Web Vitals
- **LCP (Largest Contentful Paint)**: < 2.5s
- **FID (First Input Delay)**: < 100ms
- **CLS (Cumulative Layout Shift)**: < 0.1

### Chat Performance
- **Message Send Latency**: < 200ms
- **AI Response Time**: < 3s
- **Voice Processing**: < 1s
- **File Upload Speed**: 10MB/s+

## 🔒 Security & Privacy

### Data Protection
- **End-to-end encryption** for sensitive conversations
- **HIPAA compliance** for medical information
- **GDPR compliance** for EU users
- **Data retention policies** with automatic cleanup

### Authentication
- **JWT token-based authentication**
- **Refresh token rotation**
- **Session management** with automatic timeout
- **Multi-factor authentication** support

## 🌍 Internationalization

### Language Support
- **Arabic (Primary)**: Right-to-left layout, Arabic numerals, cultural context
- **English (Secondary)**: Left-to-right layout, fallback language
- **Dynamic language switching** within conversations
- **Automatic language detection** for user input

### Cultural Adaptation
- **Saudi-specific terminology** and government service references
- **Cultural context awareness** in AI responses
- **Local time zones** and calendar systems
- **Regional compliance** with Saudi regulations

## 🚀 Deployment

### Production Build
```bash
npm run build
npm run start
```

### Docker Deployment
```bash
docker build -t mutasil-ai-chat .
docker run -p 3000:3000 mutasil-ai-chat
```

### Vercel Deployment
```bash
npm install -g vercel
vercel --prod
```

### Environment Variables
```env
# Production environment
NEXT_PUBLIC_API_URL=https://api.mutasil.ai
OPENAI_API_KEY=your_production_openai_key
GOOGLE_CLOUD_API_KEY=your_production_google_key
REDIS_URL=redis://your_redis_instance
DATABASE_URL=postgresql://your_database_url
```

## 📈 Analytics & Monitoring

### Performance Monitoring
- **Real User Monitoring (RUM)** with Core Web Vitals
- **Error tracking** with Sentry integration
- **Performance budgets** with automated alerts
- **Synthetic testing** with continuous monitoring

### User Analytics
- **Conversation analytics** with privacy protection
- **User satisfaction metrics** and feedback collection
- **A/B testing** for UI improvements
- **Usage patterns** and feature adoption tracking

## 🤝 Contributing

We welcome contributions! Please see our [Contributing Guide](CONTRIBUTING.md) for details.

### Development Workflow
1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new features
5. Submit a pull request

### Code Standards
- **TypeScript** for type safety
- **ESLint + Prettier** for code formatting
- **Conventional Commits** for commit messages
- **Jest + Testing Library** for testing

## 📜 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🆘 Support

### Documentation
- [User Guide](docs/user-guide.md)
- [API Reference](docs/api-reference.md)
- [Deployment Guide](docs/deployment.md)
- [Troubleshooting](docs/troubleshooting.md)

### Community
- [GitHub Discussions](https://github.com/your-org/mutasil-ai-chat/discussions)
- [Discord Server](https://discord.gg/mutasil-ai)
- [Stack Overflow](https://stackoverflow.com/questions/tagged/mutasil-ai)

### Enterprise Support
For enterprise support, custom development, or consultation services, please contact us at [enterprise@mutasil.ai](mailto:enterprise@mutasil.ai).

---

<div align="center">

**Built with ❤️ by the BrainSAIT Team**

[Website](https://mutasil.ai) • [Documentation](https://docs.mutasil.ai) • [Twitter](https://twitter.com/mutasil_ai) • [LinkedIn](https://linkedin.com/company/mutasil-ai)

</div>