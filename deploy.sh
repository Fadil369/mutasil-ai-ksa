#!/bin/bash

# Mutasil AI - Cloudflare Deployment Script
set -e

echo "🚀 Starting Mutasil AI deployment to Cloudflare..."

# Check if wrangler is installed
if ! command -v wrangler &> /dev/null; then
    echo "Installing Cloudflare Wrangler..."
    npm install -g wrangler
fi

# Build the application
echo "📦 Building application..."
npm run build

# Deploy to Cloudflare Pages
echo "🌐 Deploying to Cloudflare Pages..."
wrangler pages deploy .next --project-name=mutasil-ai

echo "✅ Deployment completed successfully!"
echo "🔗 Your application should be available at: https://mutasil-ai.pages.dev"
