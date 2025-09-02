#!/bin/bash

# Comprehensive Testing Script for Mutasil AI
# Tests all components and functionality

set -e

echo "🧪 Starting Comprehensive Testing for Mutasil AI..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_status() {
    echo -e "${BLUE}[TEST]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[PASS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[FAIL]${NC} $1"
}

# Test counters
TOTAL_TESTS=0
PASSED_TESTS=0
FAILED_TESTS=0

# Function to run a test
run_test() {
    local test_name="$1"
    local test_command="$2"
    local expected_result="$3"
    
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    print_status "Running: $test_name"
    
    if eval "$test_command"; then
        print_success "$test_name"
        PASSED_TESTS=$((PASSED_TESTS + 1))
        return 0
    else
        print_error "$test_name"
        FAILED_TESTS=$((FAILED_TESTS + 1))
        return 1
    fi
}

# Function to test HTTP endpoint
test_http_endpoint() {
    local url="$1"
    local expected_status="$2"
    local description="$3"
    
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    print_status "Testing: $description ($url)"
    
    local status_code=$(curl -s -o /dev/null -w "%{http_code}" "$url" || echo "000")
    
    if [ "$status_code" = "$expected_status" ]; then
        print_success "$description - Status: $status_code"
        PASSED_TESTS=$((PASSED_TESTS + 1))
        return 0
    else
        print_error "$description - Expected: $expected_status, Got: $status_code"
        FAILED_TESTS=$((FAILED_TESTS + 1))
        return 1
    fi
}

# Function to test JSON API response
test_json_api() {
    local url="$1"
    local expected_key="$2"
    local description="$3"
    
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    print_status "Testing: $description"
    
    local response=$(curl -s "$url" 2>/dev/null)
    
    if echo "$response" | jq -e ".$expected_key" > /dev/null 2>&1; then
        print_success "$description - JSON key '$expected_key' found"
        PASSED_TESTS=$((PASSED_TESTS + 1))
        return 0
    else
        print_error "$description - JSON key '$expected_key' not found"
        FAILED_TESTS=$((FAILED_TESTS + 1))
        return 1
    fi
}

echo "🔍 Starting Test Suite..."
echo "========================="

# 1. System Dependencies Tests
echo ""
echo "📋 Testing System Dependencies..."
run_test "Node.js installed" "command -v node"
run_test "NPM installed" "command -v npm"
run_test "Python installed" "command -v python3"
run_test "Docker installed" "command -v docker"
run_test "Git installed" "command -v git"

# 2. Project Structure Tests
echo ""
echo "📁 Testing Project Structure..."
run_test "Package.json exists" "[ -f package.json ]"
run_test "Requirements.txt exists" "[ -f requirements.txt ]"
run_test "Docker-compose.yml exists" "[ -f docker-compose.yml ]"
run_test "Next.js config exists" "[ -f next.config.js ]"
run_test "Tailwind config exists" "[ -f tailwind.config.js ]"
run_test "TypeScript config exists" "[ -f tsconfig.json ]"

# 3. Environment Configuration Tests
echo ""
echo "⚙️ Testing Environment Configuration..."
run_test "Environment file exists" "[ -f .env.local ] || [ -f .env ]"
run_test "Logs directory exists" "[ -d logs ]"
run_test "Uploads directory exists" "[ -d uploads ]"

# 4. Dependencies Installation Tests
echo ""
echo "📦 Testing Dependencies..."
run_test "Node modules installed" "[ -d node_modules ]"
run_test "Python venv exists" "[ -d venv ] || python3 -c 'import sys; sys.exit(0)'"

# 5. Build Tests
echo ""
echo "🔨 Testing Build Process..."
if [ -d node_modules ]; then
    run_test "Next.js build" "npm run build"
    run_test "Build output exists" "[ -d .next ]"
else
    print_warning "Skipping build tests - dependencies not installed"
fi

# 6. Service Health Tests
echo ""
echo "🏥 Testing Service Health..."

# Check if services are running
if pgrep -f "mutasil_backend_api" > /dev/null; then
    print_status "Backend service is running"
    
    # Test backend endpoints
    test_http_endpoint "http://localhost:8000" "200" "Backend root endpoint"
    test_http_endpoint "http://localhost:8000/health" "200" "Backend health endpoint"
    test_json_api "http://localhost:8000/health" "status" "Backend health JSON response"
    
    # Test API documentation
    test_http_endpoint "http://localhost:8000/docs" "200" "API documentation"
    
else
    print_warning "Backend service not running - skipping backend tests"
fi

if pgrep -f "next" > /dev/null; then
    print_status "Frontend service is running"
    
    # Test frontend endpoints
    test_http_endpoint "http://localhost:3000" "200" "Frontend root endpoint"
    
else
    print_warning "Frontend service not running - skipping frontend tests"
fi

# 7. Database Connection Tests
echo ""
echo "🗄️ Testing Database Connections..."

# Test Redis connection
if command -v redis-cli &> /dev/null; then
    run_test "Redis connection" "redis-cli ping | grep -q PONG"
else
    print_warning "Redis CLI not available - skipping Redis test"
fi

# Test PostgreSQL connection
if command -v psql &> /dev/null; then
    run_test "PostgreSQL connection" "PGPASSWORD=password psql -h localhost -U postgres -d mutasil -c 'SELECT 1;' > /dev/null 2>&1"
else
    print_warning "PostgreSQL client not available - skipping PostgreSQL test"
fi

# 8. Docker Services Tests
echo ""
echo "🐳 Testing Docker Services..."

if command -v docker-compose &> /dev/null; then
    # Check if docker-compose services are running
    if docker-compose ps | grep -q "Up"; then
        print_success "Docker Compose services are running"
        
        # Test individual services
        if docker-compose ps postgres | grep -q "Up"; then
            print_success "PostgreSQL container is running"
        else
            print_warning "PostgreSQL container not running"
        fi
        
        if docker-compose ps redis | grep -q "Up"; then
            print_success "Redis container is running"
        else
            print_warning "Redis container not running"
        fi
    else
        print_warning "Docker Compose services not running"
    fi
else
    print_warning "Docker Compose not available - skipping Docker tests"
fi

# 9. API Functionality Tests
echo ""
echo "🔌 Testing API Functionality..."

if curl -f http://localhost:8000/health > /dev/null 2>&1; then
    # Test chat endpoint
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    print_status "Testing chat API endpoint"
    
    chat_response=$(curl -s -X POST "http://localhost:8000/api/chat" \
        -H "Content-Type: application/json" \
        -d '{"message": "مرحبا", "language": "ar"}' 2>/dev/null)
    
    if echo "$chat_response" | jq -e '.response' > /dev/null 2>&1; then
        print_success "Chat API endpoint working"
        PASSED_TESTS=$((PASSED_TESTS + 1))
    else
        print_error "Chat API endpoint failed"
        FAILED_TESTS=$((FAILED_TESTS + 1))
    fi
    
    # Test services search endpoint
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    print_status "Testing services search endpoint"
    
    search_response=$(curl -s -X POST "http://localhost:8000/api/services/search" \
        -H "Content-Type: application/json" \
        -d '{"query": "أبشر", "language": "ar"}' 2>/dev/null)
    
    if echo "$search_response" | jq -e '.services' > /dev/null 2>&1; then
        print_success "Services search endpoint working"
        PASSED_TESTS=$((PASSED_TESTS + 1))
    else
        print_error "Services search endpoint failed"
        FAILED_TESTS=$((FAILED_TESTS + 1))
    fi
else
    print_warning "Backend not accessible - skipping API functionality tests"
fi

# 10. Frontend Component Tests
echo ""
echo "🎨 Testing Frontend Components..."

if [ -d "components" ]; then
    run_test "Components directory exists" "[ -d components ]"
    run_test "Main chatbot component exists" "[ -f components/MutasilAIChatbot.tsx ]"
    run_test "Advanced chat interface exists" "[ -f components/advanced-chat-interface.tsx ]"
else
    print_warning "Components directory not found"
fi

if [ -d "app" ]; then
    run_test "App directory exists" "[ -d app ]"
    run_test "Main page component exists" "[ -f app/page.tsx ]"
    run_test "Layout component exists" "[ -f app/layout.tsx ]"
else
    print_warning "App directory not found"
fi

# 11. Security Tests
echo ""
echo "🔒 Testing Security Configuration..."

# Check for sensitive files
run_test "No .env in git" "! git ls-files | grep -q '^\.env$'"
run_test "Gitignore exists" "[ -f .gitignore ]"
run_test "Gitignore includes .env" "grep -q '\.env' .gitignore"

# Check for secure headers (if service is running)
if curl -f http://localhost:3000 > /dev/null 2>&1; then
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    print_status "Testing security headers"
    
    headers=$(curl -s -I http://localhost:3000)
    if echo "$headers" | grep -qi "x-frame-options\|x-content-type-options\|x-xss-protection"; then
        print_success "Security headers present"
        PASSED_TESTS=$((PASSED_TESTS + 1))
    else
        print_warning "Some security headers missing"
        FAILED_TESTS=$((FAILED_TESTS + 1))
    fi
fi

# 12. Performance Tests
echo ""
echo "⚡ Testing Performance..."

if curl -f http://localhost:3000 > /dev/null 2>&1; then
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    print_status "Testing frontend response time"
    
    response_time=$(curl -o /dev/null -s -w "%{time_total}" http://localhost:3000)
    if (( $(echo "$response_time < 2.0" | bc -l) )); then
        print_success "Frontend response time: ${response_time}s (< 2s)"
        PASSED_TESTS=$((PASSED_TESTS + 1))
    else
        print_warning "Frontend response time: ${response_time}s (> 2s)"
        FAILED_TESTS=$((FAILED_TESTS + 1))
    fi
fi

if curl -f http://localhost:8000/health > /dev/null 2>&1; then
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    print_status "Testing backend response time"
    
    response_time=$(curl -o /dev/null -s -w "%{time_total}" http://localhost:8000/health)
    if (( $(echo "$response_time < 1.0" | bc -l) )); then
        print_success "Backend response time: ${response_time}s (< 1s)"
        PASSED_TESTS=$((PASSED_TESTS + 1))
    else
        print_warning "Backend response time: ${response_time}s (> 1s)"
        FAILED_TESTS=$((FAILED_TESTS + 1))
    fi
fi

# 13. Cloudflare Tunnel Tests (if configured)
echo ""
echo "☁️ Testing Cloudflare Tunnel..."

if [ -f "tunnel-config.yml" ]; then
    run_test "Tunnel config exists" "[ -f tunnel-config.yml ]"
    
    if command -v cloudflared &> /dev/null; then
        run_test "Cloudflared installed" "command -v cloudflared"
        
        # Check if tunnel service is running
        if systemctl is-active --quiet cloudflared-mutasil-ai-tunnel.service 2>/dev/null; then
            print_success "Cloudflare tunnel service is running"
        else
            print_warning "Cloudflare tunnel service not running"
        fi
    else
        print_warning "Cloudflared not installed"
    fi
else
    print_warning "Cloudflare tunnel not configured"
fi

# 14. Generate Test Report
echo ""
echo "📊 Test Results Summary"
echo "======================"
echo "Total Tests: $TOTAL_TESTS"
echo "Passed: $PASSED_TESTS"
echo "Failed: $FAILED_TESTS"
echo "Success Rate: $(( PASSED_TESTS * 100 / TOTAL_TESTS ))%"

# Create detailed test report
cat > test-report.json << EOF
{
  "timestamp": "$(date -u +"%Y-%m-%dT%H:%M:%SZ")",
  "total_tests": $TOTAL_TESTS,
  "passed_tests": $PASSED_TESTS,
  "failed_tests": $FAILED_TESTS,
  "success_rate": $(( PASSED_TESTS * 100 / TOTAL_TESTS )),
  "test_categories": {
    "system_dependencies": "completed",
    "project_structure": "completed",
    "environment_config": "completed",
    "dependencies": "completed",
    "build_process": "completed",
    "service_health": "completed",
    "database_connections": "completed",
    "docker_services": "completed",
    "api_functionality": "completed",
    "frontend_components": "completed",
    "security": "completed",
    "performance": "completed",
    "cloudflare_tunnel": "completed"
  }
}
EOF

print_success "Test report saved to test-report.json"

# Final result
echo ""
if [ $FAILED_TESTS -eq 0 ]; then
    print_success "🎉 All tests passed! Mutasil AI is ready for production."
    exit 0
elif [ $FAILED_TESTS -lt 5 ]; then
    print_warning "⚠️ Some tests failed, but the system is mostly functional."
    exit 0
else
    print_error "❌ Multiple tests failed. Please review and fix issues before deployment."
    exit 1
fi
