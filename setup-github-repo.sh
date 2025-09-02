#!/bin/bash

# GitHub Repository Setup Script for Mutasil AI
# Creates remote repository and pushes code

set -e

echo "🐙 Setting up GitHub repository for Mutasil AI..."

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

# Check if git is installed
if ! command -v git &> /dev/null; then
    print_error "Git is not installed. Please install git first."
    exit 1
fi

# Check if GitHub CLI is installed
if ! command -v gh &> /dev/null; then
    print_warning "GitHub CLI not found. Installing..."
    
    # Install GitHub CLI
    if command -v apt &> /dev/null; then
        curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg
        echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null
        sudo apt update
        sudo apt install gh -y
    else
        print_error "Please install GitHub CLI manually: https://cli.github.com/"
        exit 1
    fi
fi

# Create .gitignore if it doesn't exist
if [ ! -f .gitignore ]; then
    print_status "Creating .gitignore file..."
    cat > .gitignore << 'EOF'
# Dependencies
node_modules/
venv/
__pycache__/
*.pyc
*.pyo
*.pyd
.Python

# Build outputs
.next/
out/
build/
dist/

# Environment variables
.env
.env.local
.env.development.local
.env.test.local
.env.production.local

# Logs
logs/
*.log
npm-debug.log*
yarn-debug.log*
yarn-error.log*

# Runtime data
pids/
*.pid
*.seed
*.pid.lock

# Coverage directory used by tools like istanbul
coverage/
*.lcov

# nyc test coverage
.nyc_output

# Dependency directories
jspm_packages/

# Optional npm cache directory
.npm

# Optional eslint cache
.eslintcache

# Microbundle cache
.rpt2_cache/
.rts2_cache_cjs/
.rts2_cache_es/
.rts2_cache_umd/

# Optional REPL history
.node_repl_history

# Output of 'npm pack'
*.tgz

# Yarn Integrity file
.yarn-integrity

# parcel-bundler cache (https://parceljs.org/)
.cache
.parcel-cache

# Next.js build output
.next

# Nuxt.js build / generate output
.nuxt
dist

# Gatsby files
.cache/
public

# Storybook build outputs
.out
.storybook-out

# Temporary folders
tmp/
temp/

# Editor directories and files
.vscode/
.idea/
*.swp
*.swo
*~

# OS generated files
.DS_Store
.DS_Store?
._*
.Spotlight-V100
.Trashes
ehthumbs.db
Thumbs.db

# SSL certificates
ssl/
*.pem
*.key
*.crt

# Database
*.db
*.sqlite

# Uploads
uploads/

# Docker
.dockerignore

# Cloudflare
.wrangler/

# Backup files
*.backup
*.bak

# IDE
.vscode/
.idea/

# Testing
coverage/
.nyc_output/

# Misc
.DS_Store
*.tgz
*.tar.gz
EOF
fi

# Initialize git repository if not already initialized
if [ ! -d .git ]; then
    print_status "Initializing Git repository..."
    git init
    git branch -M main
fi

# Configure git user if not set
if [ -z "$(git config user.name)" ]; then
    print_status "Setting up Git configuration..."
    read -p "Enter your Git username: " git_username
    read -p "Enter your Git email: " git_email
    git config user.name "$git_username"
    git config user.email "$git_email"
fi

# Add all files
print_status "Adding files to Git..."
git add .

# Create initial commit
if [ -z "$(git log --oneline 2>/dev/null)" ]; then
    print_status "Creating initial commit..."
    git commit -m "🚀 Initial commit: Mutasil AI v2.0 - BRAINSAIT Enhanced

Features:
- Next.js 14 frontend with Arabic support
- FastAPI backend with AI integration
- Real-time WebSocket communication
- Docker containerization
- Comprehensive deployment scripts
- Enhanced UI/UX with Framer Motion
- RAG-powered AI responses
- Multi-language support (Arabic/English)
- Progressive Web App capabilities
- Security and compliance features

Tech Stack:
- Frontend: Next.js, React, TypeScript, Tailwind CSS
- Backend: Python, FastAPI, OpenAI, ChromaDB
- Database: PostgreSQL, Redis
- Infrastructure: Docker, Nginx
- AI: OpenAI GPT, Sentence Transformers
- Deployment: Docker Compose, Cloudflare Tunnels"
fi

# Check if user is authenticated with GitHub
print_status "Checking GitHub authentication..."
if ! gh auth status &> /dev/null; then
    print_status "Please authenticate with GitHub..."
    gh auth login
fi

# Get repository name
REPO_NAME="mutasil-ai-ksa"
read -p "Enter repository name (default: $REPO_NAME): " input_repo_name
if [ ! -z "$input_repo_name" ]; then
    REPO_NAME="$input_repo_name"
fi

# Get repository description
REPO_DESC="🧠 Mutasil AI - Advanced Arabic AI Customer Service Platform for Saudi Government Services. Built with Next.js, FastAPI, and BRAINSAIT technology."
read -p "Enter repository description (press Enter for default): " input_desc
if [ ! -z "$input_desc" ]; then
    REPO_DESC="$input_desc"
fi

# Ask for repository visibility
echo "Repository visibility:"
echo "1) Public"
echo "2) Private"
read -p "Choose (1 or 2, default: 1): " visibility_choice

VISIBILITY_FLAG="--public"
if [ "$visibility_choice" = "2" ]; then
    VISIBILITY_FLAG="--private"
fi

# Create GitHub repository
print_status "Creating GitHub repository..."
gh repo create "$REPO_NAME" --description "$REPO_DESC" $VISIBILITY_FLAG --source=. --remote=origin --push

if [ $? -eq 0 ]; then
    print_success "Repository created successfully!"
    
    # Get the repository URL
    REPO_URL=$(gh repo view --json url --jq .url)
    
    print_success "🎉 Repository setup completed!"
    echo ""
    echo "📋 Repository Details:"
    echo "   Name: $REPO_NAME"
    echo "   URL: $REPO_URL"
    echo "   Description: $REPO_DESC"
    echo "   Visibility: $([ "$VISIBILITY_FLAG" = "--public" ] && echo "Public" || echo "Private")"
    echo ""
    echo "🔧 Next Steps:"
    echo "   1. Visit: $REPO_URL"
    echo "   2. Set up branch protection rules"
    echo "   3. Configure GitHub Actions (optional)"
    echo "   4. Add collaborators (if needed)"
    echo ""
    
    # Create README badges
    print_status "Creating README with badges..."
    cat > README.md << EOF
# 🧠 Mutasil AI - Advanced Arabic AI Platform

[![Next.js](https://img.shields.io/badge/Next.js-14.0-black?style=for-the-badge&logo=next.js)](https://nextjs.org/)
[![TypeScript](https://img.shields.io/badge/TypeScript-5.2-blue?style=for-the-badge&logo=typescript)](https://www.typescriptlang.org/)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.104-009688?style=for-the-badge&logo=fastapi)](https://fastapi.tiangolo.com/)
[![Python](https://img.shields.io/badge/Python-3.11-3776ab?style=for-the-badge&logo=python)](https://python.org/)
[![Docker](https://img.shields.io/badge/Docker-Ready-2496ed?style=for-the-badge&logo=docker)](https://docker.com/)
[![Arabic](https://img.shields.io/badge/Arabic-First-green?style=for-the-badge)](https://en.wikipedia.org/wiki/Arabic)

## 🌟 Overview

**Mutasil AI** is a cutting-edge, AI-powered customer service platform designed specifically for Saudi government services. Built with modern web technologies and Arabic-first design principles, it provides an intuitive, accessible, and powerful conversational experience powered by BRAINSAIT technology.

## 🚀 Quick Start

\`\`\`bash
# Clone the repository
git clone $REPO_URL.git
cd $REPO_NAME

# Run the deployment script
chmod +x deploy-complete.sh
./deploy-complete.sh
\`\`\`

## 🏗️ Architecture

- **Frontend**: Next.js 14 with TypeScript and Tailwind CSS
- **Backend**: FastAPI with OpenAI integration
- **Database**: PostgreSQL + Redis
- **AI**: OpenAI GPT + ChromaDB for RAG
- **Deployment**: Docker + Nginx + Cloudflare Tunnels

## 📱 Features

- 🤖 Advanced AI chat with Arabic support
- 🎙️ Voice recognition and synthesis
- 📄 Document processing and analysis
- 🔒 HIPAA compliant security
- 🌐 Progressive Web App (PWA)
- ♿ Full accessibility support
- 🚀 Real-time WebSocket communication

## 🛠️ Development

\`\`\`bash
# Install dependencies
npm install
pip install -r requirements.txt

# Start development servers
npm run dev          # Frontend (port 3000)
python mutasil_backend_api_enhanced.py  # Backend (port 8000)
\`\`\`

## 🐳 Docker Deployment

\`\`\`bash
# Build and run with Docker Compose
docker-compose up -d

# Monitor services
./monitor.sh
\`\`\`

## 🌐 Live Demo

Visit the live demo: [Coming Soon]

## 📚 Documentation

- [API Documentation](http://localhost:8000/docs)
- [User Guide](docs/user-guide.md)
- [Deployment Guide](docs/deployment.md)

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🆘 Support

For support, email support@mutasil.ai or join our [Discord](https://discord.gg/mutasil-ai).

---

**Built with ❤️ by the BrainSAIT Team**
EOF
    
    # Commit and push the README
    git add README.md
    git commit -m "📝 Add comprehensive README with badges and documentation"
    git push origin main
    
    print_success "README created and pushed!"
    
else
    print_error "Failed to create repository. Please check your GitHub authentication and try again."
    exit 1
fi
