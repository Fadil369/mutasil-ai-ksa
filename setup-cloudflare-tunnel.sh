#!/bin/bash

# Cloudflare Tunnel Setup Script for Mutasil AI
# Exposes local services through secure Cloudflare tunnels

set -e

echo "☁️ Setting up Cloudflare Tunnel for Mutasil AI..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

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

# Check if cloudflared is installed
if ! command -v cloudflared &> /dev/null; then
    print_status "Installing Cloudflare Tunnel (cloudflared)..."
    
    # Download and install cloudflared
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        # Linux
        wget -q https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64.deb
        sudo dpkg -i cloudflared-linux-amd64.deb
        rm cloudflared-linux-amd64.deb
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS
        brew install cloudflared
    else
        print_error "Unsupported operating system. Please install cloudflared manually."
        exit 1
    fi
    
    print_success "Cloudflared installed successfully!"
fi

# Check if user is authenticated
print_status "Checking Cloudflare authentication..."
if ! cloudflared tunnel list &> /dev/null; then
    print_status "Please authenticate with Cloudflare..."
    cloudflared tunnel login
fi

# Get tunnel name
TUNNEL_NAME="mutasil-ai-tunnel"
read -p "Enter tunnel name (default: $TUNNEL_NAME): " input_tunnel_name
if [ ! -z "$input_tunnel_name" ]; then
    TUNNEL_NAME="$input_tunnel_name"
fi

# Create tunnel
print_status "Creating Cloudflare tunnel: $TUNNEL_NAME"
TUNNEL_ID=$(cloudflared tunnel create $TUNNEL_NAME | grep -o '[a-f0-9-]\{36\}' | head -1)

if [ -z "$TUNNEL_ID" ]; then
    print_error "Failed to create tunnel. It might already exist."
    # Try to get existing tunnel ID
    TUNNEL_ID=$(cloudflared tunnel list | grep "$TUNNEL_NAME" | awk '{print $1}')
    if [ ! -z "$TUNNEL_ID" ]; then
        print_warning "Using existing tunnel: $TUNNEL_ID"
    else
        print_error "Could not find or create tunnel."
        exit 1
    fi
else
    print_success "Tunnel created with ID: $TUNNEL_ID"
fi

# Get domain name
echo ""
echo "🌐 Domain Configuration"
echo "You need a domain name to use with Cloudflare Tunnel."
echo "If you don't have one, you can:"
echo "1. Use a free subdomain from Cloudflare"
echo "2. Register a domain through Cloudflare or another registrar"
echo "3. Use an existing domain (must be managed by Cloudflare)"
echo ""

read -p "Enter your domain name (e.g., mutasil-ai.example.com): " DOMAIN_NAME

if [ -z "$DOMAIN_NAME" ]; then
    print_error "Domain name is required."
    exit 1
fi

# Create tunnel configuration
print_status "Creating tunnel configuration..."
cat > tunnel-config.yml << EOF
tunnel: $TUNNEL_ID
credentials-file: /home/ubuntu/.cloudflared/$TUNNEL_ID.json

ingress:
  # Main application (frontend)
  - hostname: $DOMAIN_NAME
    service: http://localhost:3000
    originRequest:
      httpHostHeader: $DOMAIN_NAME
  
  # API endpoints
  - hostname: api.$DOMAIN_NAME
    service: http://localhost:8000
    originRequest:
      httpHostHeader: api.$DOMAIN_NAME
  
  # WebSocket connections
  - hostname: ws.$DOMAIN_NAME
    service: http://localhost:8000
    originRequest:
      httpHostHeader: ws.$DOMAIN_NAME
      noTLSVerify: true
  
  # Admin panel (if needed)
  - hostname: admin.$DOMAIN_NAME
    service: http://localhost:3000/admin
    originRequest:
      httpHostHeader: admin.$DOMAIN_NAME
  
  # Catch-all rule (required)
  - service: http_status:404
EOF

# Create DNS records
print_status "Creating DNS records..."
cloudflared tunnel route dns $TUNNEL_ID $DOMAIN_NAME
cloudflared tunnel route dns $TUNNEL_ID api.$DOMAIN_NAME
cloudflared tunnel route dns $TUNNEL_ID ws.$DOMAIN_NAME
cloudflared tunnel route dns $TUNNEL_ID admin.$DOMAIN_NAME

print_success "DNS records created!"

# Create systemd service for tunnel
print_status "Creating systemd service..."
sudo tee /etc/systemd/system/cloudflared-$TUNNEL_NAME.service > /dev/null << EOF
[Unit]
Description=Cloudflare Tunnel - $TUNNEL_NAME
After=network.target

[Service]
Type=simple
User=ubuntu
WorkingDirectory=/home/ubuntu/Mutasil-KSA
ExecStart=/usr/local/bin/cloudflared tunnel --config /home/ubuntu/Mutasil-KSA/tunnel-config.yml run
Restart=always
RestartSec=5
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF

# Enable and start the service
sudo systemctl daemon-reload
sudo systemctl enable cloudflared-$TUNNEL_NAME.service
sudo systemctl start cloudflared-$TUNNEL_NAME.service

# Create management scripts
print_status "Creating tunnel management scripts..."

# Start tunnel script
cat > start-tunnel.sh << 'EOF'
#!/bin/bash
echo "🚀 Starting Cloudflare tunnel..."
sudo systemctl start cloudflared-mutasil-ai-tunnel.service
sudo systemctl status cloudflared-mutasil-ai-tunnel.service --no-pager
EOF

# Stop tunnel script
cat > stop-tunnel.sh << 'EOF'
#!/bin/bash
echo "🛑 Stopping Cloudflare tunnel..."
sudo systemctl stop cloudflared-mutasil-ai-tunnel.service
echo "✅ Tunnel stopped"
EOF

# Status tunnel script
cat > tunnel-status.sh << 'EOF'
#!/bin/bash
echo "📊 Cloudflare Tunnel Status"
echo "=========================="
sudo systemctl status cloudflared-mutasil-ai-tunnel.service --no-pager
echo ""
echo "🌐 Tunnel Information:"
cloudflared tunnel info mutasil-ai-tunnel
echo ""
echo "📋 Active Tunnels:"
cloudflared tunnel list
EOF

# Logs script
cat > tunnel-logs.sh << 'EOF'
#!/bin/bash
echo "📋 Cloudflare Tunnel Logs"
echo "========================="
sudo journalctl -u cloudflared-mutasil-ai-tunnel.service -f
EOF

# Make scripts executable
chmod +x start-tunnel.sh stop-tunnel.sh tunnel-status.sh tunnel-logs.sh

# Create tunnel info file
cat > tunnel-info.txt << EOF
Cloudflare Tunnel Information
============================

Tunnel Name: $TUNNEL_NAME
Tunnel ID: $TUNNEL_ID
Domain: $DOMAIN_NAME

URLs:
- Main App: https://$DOMAIN_NAME
- API: https://api.$DOMAIN_NAME
- WebSocket: wss://ws.$DOMAIN_NAME
- Admin: https://admin.$DOMAIN_NAME

Management Commands:
- Start: ./start-tunnel.sh
- Stop: ./stop-tunnel.sh
- Status: ./tunnel-status.sh
- Logs: ./tunnel-logs.sh

Configuration File: tunnel-config.yml
Service File: /etc/systemd/system/cloudflared-$TUNNEL_NAME.service

Notes:
- Tunnel runs automatically on system boot
- All traffic is encrypted and secured by Cloudflare
- No need to open firewall ports
- Automatic SSL/TLS certificates
EOF

# Test tunnel
print_status "Testing tunnel connection..."
sleep 5

if sudo systemctl is-active --quiet cloudflared-$TUNNEL_NAME.service; then
    print_success "Tunnel service is running!"
else
    print_warning "Tunnel service might not be running properly. Check logs with: ./tunnel-logs.sh"
fi

# Final success message
print_success "🎉 Cloudflare Tunnel setup completed!"
echo ""
echo "📋 Tunnel Details:"
echo "   Name: $TUNNEL_NAME"
echo "   ID: $TUNNEL_ID"
echo "   Domain: $DOMAIN_NAME"
echo ""
echo "🌐 Your application is now accessible at:"
echo "   Main App: https://$DOMAIN_NAME"
echo "   API: https://api.$DOMAIN_NAME"
echo "   API Docs: https://api.$DOMAIN_NAME/docs"
echo "   WebSocket: wss://ws.$DOMAIN_NAME"
echo ""
echo "🔧 Management Commands:"
echo "   Start: ./start-tunnel.sh"
echo "   Stop: ./stop-tunnel.sh"
echo "   Status: ./tunnel-status.sh"
echo "   Logs: ./tunnel-logs.sh"
echo ""
echo "📁 Important Files:"
echo "   Config: tunnel-config.yml"
echo "   Info: tunnel-info.txt"
echo "   Credentials: ~/.cloudflared/$TUNNEL_ID.json"
echo ""
print_success "Your Mutasil AI app is now publicly accessible! 🚀"

# Update environment variables
print_status "Updating environment variables..."
if [ -f .env.local ]; then
    # Add public URLs to environment
    echo "" >> .env.local
    echo "# Cloudflare Tunnel URLs" >> .env.local
    echo "NEXT_PUBLIC_DOMAIN=$DOMAIN_NAME" >> .env.local
    echo "NEXT_PUBLIC_API_DOMAIN=api.$DOMAIN_NAME" >> .env.local
    echo "NEXT_PUBLIC_WS_DOMAIN=ws.$DOMAIN_NAME" >> .env.local
    echo "NEXT_PUBLIC_PUBLIC_URL=https://$DOMAIN_NAME" >> .env.local
    echo "NEXT_PUBLIC_API_URL=https://api.$DOMAIN_NAME" >> .env.local
    echo "NEXT_PUBLIC_WS_URL=wss://ws.$DOMAIN_NAME" >> .env.local
    
    print_success "Environment variables updated!"
fi

echo ""
print_warning "Important Notes:"
echo "1. Make sure your Mutasil AI services are running (./deploy-complete.sh)"
echo "2. DNS propagation may take a few minutes"
echo "3. SSL certificates are automatically managed by Cloudflare"
echo "4. The tunnel will automatically start on system reboot"
echo "5. Monitor tunnel status with: ./tunnel-status.sh"
