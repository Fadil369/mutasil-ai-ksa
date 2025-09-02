#!/bin/bash

# Mutasil AI - Complete Fix and Enhancement Script
# BRAINSAIT Integration with Advanced Features

set -e

echo "🚀 Starting Mutasil AI Complete Enhancement..."

# 1. Fix package.json dependencies
echo "📦 Fixing package.json dependencies..."
cat > package.json << 'EOF'
{
  "name": "mutasil-ai-chatbot",
  "version": "2.0.0",
  "description": "BRAINSAIT-powered AI customer care for Saudi government services",
  "scripts": {
    "dev": "next dev",
    "build": "next build",
    "start": "next start",
    "lint": "next lint",
    "test": "jest",
    "test:watch": "jest --watch",
    "deploy": "./deploy.sh",
    "docker:build": "docker build -t mutasil-ai .",
    "docker:run": "docker-compose up -d"
  },
  "dependencies": {
    "next": "14.0.3",
    "react": "18.2.0",
    "react-dom": "18.2.0",
    "typescript": "5.2.2",
    "@types/node": "20.8.10",
    "@types/react": "18.2.37",
    "@types/react-dom": "18.2.15",
    "framer-motion": "10.16.5",
    "lucide-react": "0.294.0",
    "tailwindcss": "3.3.5",
    "autoprefixer": "10.4.16",
    "postcss": "8.4.31",
    "@radix-ui/react-avatar": "^1.0.4",
    "@radix-ui/react-button": "^0.1.0",
    "@radix-ui/react-dialog": "^1.0.5",
    "@radix-ui/react-dropdown-menu": "^2.0.6",
    "@radix-ui/react-tooltip": "^1.0.7",
    "class-variance-authority": "^0.7.0",
    "clsx": "^2.0.0",
    "tailwind-merge": "^2.0.0",
    "socket.io-client": "^4.7.4",
    "axios": "^1.6.0"
  },
  "devDependencies": {
    "eslint": "8.53.0",
    "eslint-config-next": "14.0.3",
    "@types/jest": "^29.5.8",
    "jest": "^29.7.0",
    "jest-environment-jsdom": "^29.7.0"
  },
  "keywords": ["ai", "chatbot", "arabic", "government", "customer-service", "brainsait"],
  "author": "BrainSAIT Team",
  "license": "MIT"
}
EOF

# 2. Fix environment configuration
echo "🔧 Setting up environment configuration..."
cat > .env.local << 'EOF'
NEXT_PUBLIC_API_URL=http://localhost:8000
NEXT_PUBLIC_WS_URL=ws://localhost:8000
OPENAI_API_KEY=sk-your-actual-openai-api-key-here
REDIS_URL=redis://localhost:6379
DATABASE_URL=postgresql://postgres:password@localhost:5432/mutasil
SECRET_KEY=00f521fa14b2cba13ff26f1a64edd2bb7a7b33af82b324a92740aa7b3ae51659
ENVIRONMENT=development
NEXT_PUBLIC_APP_NAME=Mutasil AI
NEXT_PUBLIC_APP_VERSION=2.0.0
EOF

# 3. Create enhanced Dockerfile
echo "🐳 Creating enhanced Dockerfile..."
cat > Dockerfile << 'EOF'
# Multi-stage build for optimized production image
FROM node:18-alpine AS base

# Install dependencies only when needed
FROM base AS deps
RUN apk add --no-cache libc6-compat
WORKDIR /app

# Install dependencies based on the preferred package manager
COPY package.json package-lock.json* ./
RUN npm ci --only=production

# Rebuild the source code only when needed
FROM base AS builder
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY . .

# Build the application
RUN npm run build

# Production image, copy all the files and run next
FROM base AS runner
WORKDIR /app

ENV NODE_ENV production

RUN addgroup --system --gid 1001 nodejs
RUN adduser --system --uid 1001 nextjs

COPY --from=builder /app/public ./public

# Set the correct permission for prerender cache
RUN mkdir .next
RUN chown nextjs:nodejs .next

# Automatically leverage output traces to reduce image size
COPY --from=builder --chown=nextjs:nodejs /app/.next/standalone ./
COPY --from=builder --chown=nextjs:nodejs /app/.next/static ./.next/static

USER nextjs

EXPOSE 3000

ENV PORT 3000
ENV HOSTNAME "0.0.0.0"

CMD ["node", "server.js"]
EOF

# 4. Update docker-compose with proper configuration
echo "🐳 Updating docker-compose configuration..."
cat > docker-compose.yml << 'EOF'
services:
  # Frontend - Next.js Application
  frontend:
    build: .
    ports:
      - "3000:3000"
    environment:
      - NEXT_PUBLIC_API_URL=http://backend:8000
      - NEXT_PUBLIC_WS_URL=ws://backend:8000
    depends_on:
      - backend
      - redis
      - postgres
    restart: unless-stopped
    networks:
      - mutasil-network

  # Backend - Python FastAPI
  backend:
    build:
      context: .
      dockerfile: Dockerfile.backend
    ports:
      - "8000:8000"
    environment:
      - OPENAI_API_KEY=${OPENAI_API_KEY}
      - REDIS_URL=redis://redis:6379
      - DATABASE_URL=postgresql://postgres:password@postgres:5432/mutasil
      - SECRET_KEY=${SECRET_KEY}
    depends_on:
      - redis
      - postgres
    volumes:
      - ./logs:/app/logs
    restart: unless-stopped
    networks:
      - mutasil-network

  # Redis for caching and sessions
  redis:
    image: redis:7-alpine
    ports:
      - "6379:6379"
    volumes:
      - redis_data:/data
    restart: unless-stopped
    networks:
      - mutasil-network

  # PostgreSQL for data persistence
  postgres:
    image: postgres:15-alpine
    environment:
      - POSTGRES_DB=mutasil
      - POSTGRES_USER=postgres
      - POSTGRES_PASSWORD=password
    ports:
      - "5432:5432"
    volumes:
      - postgres_data:/var/lib/postgresql/data
    restart: unless-stopped
    networks:
      - mutasil-network

  # Nginx reverse proxy
  nginx:
    image: nginx:alpine
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx.conf:/etc/nginx/nginx.conf:ro
      - ./ssl:/etc/nginx/ssl:ro
    depends_on:
      - frontend
      - backend
    restart: unless-stopped
    networks:
      - mutasil-network

volumes:
  redis_data:
  postgres_data:

networks:
  mutasil-network:
    driver: bridge
EOF

# 5. Create backend Dockerfile
echo "🐍 Creating backend Dockerfile..."
cat > Dockerfile.backend << 'EOF'
FROM python:3.11-slim

WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    gcc \
    g++ \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements and install Python dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY mutasil_ai_enhanced.py .
COPY mutasil_backend_api.py .
COPY mutasil_ai_pipeline.py .

# Create logs directory
RUN mkdir -p logs

# Expose port
EXPOSE 8000

# Run the application
CMD ["python", "mutasil_backend_api.py"]
EOF

# 6. Update requirements.txt
echo "📋 Updating Python requirements..."
cat > requirements.txt << 'EOF'
fastapi==0.104.1
uvicorn[standard]==0.24.0
websockets==12.0
openai==1.3.5
sentence-transformers==2.2.2
chromadb==0.4.18
redis==5.0.1
psycopg2-binary==2.9.9
sqlalchemy==2.0.23
pydantic==2.5.0
python-multipart==0.0.6
aiofiles==23.2.1
python-jose[cryptography]==3.3.0
passlib[bcrypt]==1.7.4
speech-recognition==3.10.0
gtts==2.4.0
pandas==2.1.3
numpy==1.25.2
scikit-learn==1.3.2
transformers==4.35.2
torch==2.1.1
torchaudio==2.1.1
librosa==0.10.1
soundfile==0.12.1
python-dotenv==1.0.0
httpx==0.25.2
asyncpg==0.29.0
alembic==1.12.1
celery==5.3.4
flower==2.0.1
prometheus-client==0.19.0
structlog==23.2.0
EOF

echo "✅ Basic fixes completed!"
echo "🔄 Installing dependencies..."

# Install Node.js dependencies
npm install

echo "🎉 Enhancement script completed successfully!"
echo "Next steps:"
echo "1. Run: npm run build"
echo "2. Run: docker-compose up -d"
echo "3. Test the application"
