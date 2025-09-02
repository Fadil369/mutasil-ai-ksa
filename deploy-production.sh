#!/bin/bash

# Mutasil AI - Production Deployment Script
set -e

echo "🚀 Starting Mutasil AI Production Deployment..."

# Install Python dependencies
echo "📦 Installing Python dependencies..."
source venv/bin/activate
pip install -r requirements.txt

# Build Next.js application
echo "🔨 Building Next.js application..."
npm run build

# Start backend service
echo "🐍 Starting backend service..."
python mutasil_backend_api_enhanced.py &
echo $! > backend.pid

# Wait for backend
sleep 5

# Start frontend service
echo "⚛️ Starting frontend service..."
npm start &
echo $! > frontend.pid

# Wait for services to start
sleep 10

# Test services
echo "🧪 Testing services..."
if curl -f http://localhost:8000/health > /dev/null 2>&1; then
    echo "✅ Backend is healthy!"
else
    echo "❌ Backend health check failed!"
    exit 1
fi

if curl -f http://localhost:3000 > /dev/null 2>&1; then
    echo "✅ Frontend is running!"
else
    echo "❌ Frontend test failed!"
    exit 1
fi

echo "🎉 Production deployment completed successfully!"
echo "Frontend: http://localhost:3000"
echo "Backend: http://localhost:8000"
echo "API Docs: http://localhost:8000/docs"
