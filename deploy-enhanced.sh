#!/bin/bash

echo "🚀 Deploying Enhanced Mutasil AI with BrainSAIT..."

# Stop existing services
echo "🛑 Stopping existing services..."
docker-compose down
pkill -f "npm start"

# Clean up
echo "🧹 Cleaning up..."
docker system prune -f

# Build and deploy with Docker Compose
echo "🐳 Building and deploying containers..."
docker-compose up -d --build

# Wait for services to be ready
echo "⏳ Waiting for services to start..."
sleep 30

# Check health
echo "🔍 Checking service health..."
curl -f http://localhost:3000 > /dev/null && echo "✅ Frontend: OK" || echo "❌ Frontend: Failed"
curl -f http://localhost:8000/health > /dev/null && echo "✅ Backend: OK" || echo "❌ Backend: Failed"

echo "✅ Enhanced Mutasil AI deployment complete!"
echo "🌐 Frontend: http://localhost:3000"
echo "🔧 Backend: http://localhost:8000"
