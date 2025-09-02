#!/bin/bash

# BRAINSAIT: Mutasil AI Deployment Script
# MEDICAL: HIPAA compliant deployment with security checks
# BILINGUAL: Arabic-first AI customer care system

set -e

echo "🚀 BRAINSAIT: Deploying Mutasil AI Customer Care System"

# NEURAL: Environment setup
if [ ! -f .env ]; then
    echo "📝 Creating environment configuration..."
    cat > .env << EOF
OPENAI_API_KEY=your_openai_api_key_here
REDIS_URL=redis://localhost:6379
DATABASE_URL=postgresql://postgres:password@localhost:5432/mutasil
SECRET_KEY=$(openssl rand -hex 32)
ENVIRONMENT=production
EOF
    echo "⚠️  Please update .env with your actual API keys"
fi

# MEDICAL: Security checks
echo "🔒 Running security validation..."
if [ -f .env ]; then
    if grep -q "your_openai_api_key_here" .env; then
        echo "❌ Please set your OpenAI API key in .env file"
        exit 1
    fi
fi

# BILINGUAL: Install dependencies
echo "📦 Installing Python dependencies..."
pip install -r requirements.txt

# NEURAL: Download AI models
echo "🧠 Downloading AI models..."
python -c "
from sentence_transformers import SentenceTransformer
print('Downloading multilingual model...')
SentenceTransformer('sentence-transformers/paraphrase-multilingual-MiniLM-L12-v2')
print('✅ Models downloaded successfully')
"

# BRAINSAIT: Database setup
echo "🗄️  Setting up database..."
docker-compose up -d postgres redis
sleep 10

# AGENT: Start services
echo "🚀 Starting Mutasil AI services..."
docker-compose up -d

# MEDICAL: Health checks
echo "🏥 Running health checks..."
sleep 30

if curl -f http://localhost:8000/health > /dev/null 2>&1; then
    echo "✅ Mutasil AI is running successfully!"
    echo "📱 Chat interface: http://localhost:8000/docs"
    echo "🔧 API documentation: http://localhost:8000/redoc"
else
    echo "❌ Health check failed. Check logs:"
    docker-compose logs mutasil-ai
    exit 1
fi

echo "🎉 BRAINSAIT: Mutasil AI deployment completed successfully!"
echo "🌐 Access your AI customer care system at: http://localhost"
