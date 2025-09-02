#!/bin/bash

echo "🚀 Deploying Mutasil AI with containers..."

# Stop existing services
pkill -f "next" && pkill -f "python"

# Build and run backend container
echo "🐍 Building backend container..."
docker build -f Dockerfile.backend -t mutasil-backend .
docker run -d --name mutasil-backend -p 8000:8000 --restart unless-stopped mutasil-backend

# Build and run frontend (simple approach)
echo "⚛️ Starting frontend..."
npm run build
PORT=3000 npm start &

echo "✅ Deployment complete!"
echo "Frontend: http://localhost:3000"
echo "Backend: http://localhost:8000"
