#!/bin/bash

# Simple Git Repository Setup
echo "🔧 Setting up Git repository..."

# Initialize git if not already done
if [ ! -d .git ]; then
    git init
    git branch -M main
fi

# Add all files
git add .

# Create commit
git commit -m "🚀 Mutasil AI v2.0 - Production Ready

Features:
- Next.js 14 frontend with Arabic support
- FastAPI backend with AI integration
- Modern UI with Framer Motion
- Docker containerization
- Production deployment scripts

Ready for deployment!"

echo "✅ Git repository initialized and committed!"
echo ""
echo "📋 Next steps:"
echo "1. Create repository on GitHub manually"
echo "2. Add remote: git remote add origin <your-repo-url>"
echo "3. Push: git push -u origin main"
echo ""
echo "🌐 Or proceed with Cloudflare tunnel setup:"
echo "./setup-cloudflare-tunnel.sh"
