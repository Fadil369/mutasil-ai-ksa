# 🚀 Wrangler Deployment Guide

## Prerequisites
You need a Cloudflare API token to deploy via CLI.

## Steps:

### 1. Get API Token
1. Go to: https://dash.cloudflare.com/profile/api-tokens
2. **Create Token** → **Custom token**
3. **Permissions:**
   - Account: Cloudflare Pages:Edit
   - Zone: Zone:Read
4. **Copy the token**

### 2. Set Environment Variable
```bash
export CLOUDFLARE_API_TOKEN=your_token_here
```

### 3. Deploy
```bash
# Create project
wrangler pages project create mutasil-ai

# Deploy
wrangler pages deploy .next --project-name=mutasil-ai
```

## Alternative: GitHub Integration
1. Go to: https://dash.cloudflare.com/pages
2. **Create project** → **Connect to Git**
3. Select: `Fadil369/mutasil-ai-ksa`
4. **Deploy** (automatic)

## ✅ Ready to Deploy
Your build is ready at `.next/` directory!
