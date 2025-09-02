#!/bin/bash

# Clean Production Deployment
set -e

echo "🚀 Mutasil AI - Clean Production Deployment"

# Kill existing processes
pkill -f "mutasil" 2>/dev/null || true
pkill -f "next" 2>/dev/null || true
sleep 2

# Start backend
echo "🐍 Starting backend..."
cd /home/ubuntu/Mutasil-KSA
source venv/bin/activate
nohup python mutasil_backend_api_enhanced.py > logs/backend.log 2>&1 &
echo $! > backend.pid

# Start frontend
echo "⚛️ Starting frontend..."
nohup npm start > logs/frontend.log 2>&1 &
echo $! > frontend.pid

sleep 8

# Test
echo "🧪 Testing..."
if curl -s http://localhost:8000/health | grep -q "healthy"; then
    echo "✅ Backend OK"
else
    echo "❌ Backend failed"
fi

if curl -s http://localhost:3000 > /dev/null; then
    echo "✅ Frontend OK"
else
    echo "❌ Frontend failed"
fi

echo "🎉 Deployment complete!"
echo "Frontend: http://localhost:3000"
echo "Backend: http://localhost:8000"
