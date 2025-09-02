#!/bin/bash

# Mutasil AI - Complete Deployment Script
# BRAINSAIT Enhanced with Full Stack Deployment

set -e

echo "🚀 Starting Mutasil AI Complete Deployment..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if running as root
if [[ $EUID -eq 0 ]]; then
   print_warning "Running as root. Consider using a non-root user for security."
fi

# Create necessary directories
print_status "Creating necessary directories..."
mkdir -p logs uploads ssl

# 1. Environment Setup
print_status "Setting up environment..."
if [ ! -f .env.local ]; then
    print_warning ".env.local not found. Creating from template..."
    cp .env .env.local
fi

# 2. Install Python dependencies
print_status "Installing Python dependencies..."
if [ ! -d "venv" ]; then
    python3 -m venv venv
fi

source venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt

# 3. Install Node.js dependencies
print_status "Installing Node.js dependencies..."
npm install

# 4. Build Next.js application
print_status "Building Next.js application..."
npm run build

# 5. Setup database
print_status "Setting up database..."
if command -v docker &> /dev/null; then
    print_status "Starting database services with Docker..."
    docker-compose up -d postgres redis
    
    # Wait for database to be ready
    print_status "Waiting for database to be ready..."
    sleep 10
    
    # Initialize database
    if [ -f "init.sql" ]; then
        print_status "Initializing database..."
        docker-compose exec -T postgres psql -U postgres -d mutasil < init.sql || true
    fi
else
    print_warning "Docker not found. Please ensure PostgreSQL and Redis are running manually."
fi

# 6. Start backend services
print_status "Starting backend services..."
python mutasil_backend_api_enhanced.py &
BACKEND_PID=$!
echo $BACKEND_PID > backend.pid

# Wait for backend to start
sleep 5

# 7. Test backend health
print_status "Testing backend health..."
if curl -f http://localhost:8000/health > /dev/null 2>&1; then
    print_success "Backend is healthy!"
else
    print_error "Backend health check failed!"
    exit 1
fi

# 8. Start frontend
print_status "Starting frontend..."
npm start &
FRONTEND_PID=$!
echo $FRONTEND_PID > frontend.pid

# Wait for frontend to start
sleep 10

# 9. Test frontend
print_status "Testing frontend..."
if curl -f http://localhost:3000 > /dev/null 2>&1; then
    print_success "Frontend is running!"
else
    print_error "Frontend test failed!"
    exit 1
fi

# 10. Setup Nginx (if available)
if command -v nginx &> /dev/null; then
    print_status "Setting up Nginx reverse proxy..."
    
    cat > nginx.conf << 'EOF'
events {
    worker_connections 1024;
}

http {
    upstream frontend {
        server localhost:3000;
    }
    
    upstream backend {
        server localhost:8000;
    }
    
    server {
        listen 80;
        server_name localhost;
        
        location / {
            proxy_pass http://frontend;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
        }
        
        location /api/ {
            proxy_pass http://backend;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
        }
        
        location /ws/ {
            proxy_pass http://backend;
            proxy_http_version 1.1;
            proxy_set_header Upgrade $http_upgrade;
            proxy_set_header Connection "upgrade";
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
        }
    }
}
EOF
    
    # Test nginx configuration
    nginx -t -c $(pwd)/nginx.conf
    if [ $? -eq 0 ]; then
        print_success "Nginx configuration is valid!"
        nginx -c $(pwd)/nginx.conf
        print_success "Nginx started successfully!"
    else
        print_error "Nginx configuration test failed!"
    fi
fi

# 11. Create monitoring script
print_status "Creating monitoring script..."
cat > monitor.sh << 'EOF'
#!/bin/bash

# Monitor Mutasil AI services
check_service() {
    local service_name=$1
    local url=$2
    local pid_file=$3
    
    if [ -f "$pid_file" ]; then
        local pid=$(cat $pid_file)
        if ps -p $pid > /dev/null; then
            if curl -f $url > /dev/null 2>&1; then
                echo "✅ $service_name is running and healthy"
                return 0
            else
                echo "⚠️  $service_name is running but not responding"
                return 1
            fi
        else
            echo "❌ $service_name process not found"
            return 1
        fi
    else
        echo "❌ $service_name PID file not found"
        return 1
    fi
}

echo "🔍 Mutasil AI Service Status Check"
echo "=================================="

check_service "Backend" "http://localhost:8000/health" "backend.pid"
check_service "Frontend" "http://localhost:3000" "frontend.pid"

# Check database connections
if command -v docker &> /dev/null; then
    if docker-compose ps postgres | grep -q "Up"; then
        echo "✅ PostgreSQL is running"
    else
        echo "❌ PostgreSQL is not running"
    fi
    
    if docker-compose ps redis | grep -q "Up"; then
        echo "✅ Redis is running"
    else
        echo "❌ Redis is not running"
    fi
fi

echo "=================================="
echo "📊 Resource Usage:"
echo "Memory: $(free -h | awk '/^Mem:/ {print $3 "/" $2}')"
echo "Disk: $(df -h . | awk 'NR==2 {print $3 "/" $2 " (" $5 " used)"}')"
echo "Load: $(uptime | awk -F'load average:' '{print $2}')"
EOF

chmod +x monitor.sh

# 12. Create stop script
print_status "Creating stop script..."
cat > stop.sh << 'EOF'
#!/bin/bash

echo "🛑 Stopping Mutasil AI services..."

# Stop frontend
if [ -f "frontend.pid" ]; then
    kill $(cat frontend.pid) 2>/dev/null || true
    rm -f frontend.pid
    echo "✅ Frontend stopped"
fi

# Stop backend
if [ -f "backend.pid" ]; then
    kill $(cat backend.pid) 2>/dev/null || true
    rm -f backend.pid
    echo "✅ Backend stopped"
fi

# Stop nginx
if command -v nginx &> /dev/null; then
    nginx -s quit 2>/dev/null || true
    echo "✅ Nginx stopped"
fi

# Stop docker services
if command -v docker-compose &> /dev/null; then
    docker-compose down
    echo "✅ Docker services stopped"
fi

echo "🎉 All services stopped successfully!"
EOF

chmod +x stop.sh

# 13. Create restart script
print_status "Creating restart script..."
cat > restart.sh << 'EOF'
#!/bin/bash

echo "🔄 Restarting Mutasil AI services..."

# Stop services
./stop.sh

# Wait a moment
sleep 3

# Start services
./deploy-complete.sh

echo "🎉 Services restarted successfully!"
EOF

chmod +x restart.sh

# 14. Final health check
print_status "Performing final health check..."
sleep 5

# Test all endpoints
HEALTH_CHECK_PASSED=true

if ! curl -f http://localhost:8000/health > /dev/null 2>&1; then
    print_error "Backend health check failed!"
    HEALTH_CHECK_PASSED=false
fi

if ! curl -f http://localhost:3000 > /dev/null 2>&1; then
    print_error "Frontend health check failed!"
    HEALTH_CHECK_PASSED=false
fi

if [ "$HEALTH_CHECK_PASSED" = true ]; then
    print_success "🎉 Deployment completed successfully!"
    echo ""
    echo "📋 Service URLs:"
    echo "   Frontend: http://localhost:3000"
    echo "   Backend API: http://localhost:8000"
    echo "   API Docs: http://localhost:8000/docs"
    echo "   Health Check: http://localhost:8000/health"
    echo ""
    echo "🔧 Management Commands:"
    echo "   Monitor: ./monitor.sh"
    echo "   Stop: ./stop.sh"
    echo "   Restart: ./restart.sh"
    echo ""
    echo "📁 Important Files:"
    echo "   Logs: ./logs/"
    echo "   Uploads: ./uploads/"
    echo "   Config: ./.env.local"
    echo ""
    print_success "Mutasil AI is now running! 🚀"
else
    print_error "Deployment completed with errors. Check the logs for details."
    exit 1
fi
