# 🚀 Cloudflare Deployment Guide

## Prerequisites

1. **Cloudflare Account**: Sign up at [cloudflare.com](https://cloudflare.com)
2. **Wrangler CLI**: Install globally
   ```bash
   npm install -g wrangler
   ```

## Deployment Steps

### 1. Login to Cloudflare
```bash
wrangler login
```

### 2. Create Cloudflare Pages Project
```bash
wrangler pages project create mutasil-ai
```

### 3. Deploy the Application
```bash
# Build and deploy
npm run build
wrangler pages deploy .next --project-name=mutasil-ai
```

### 4. Set Custom Domain (Optional)
1. Go to Cloudflare Dashboard
2. Navigate to Pages > mutasil-ai
3. Go to Custom domains
4. Add your domain

## Environment Variables

If you need environment variables:

```bash
wrangler pages secret put API_KEY --project-name=mutasil-ai
```

## Automatic Deployments

Connect your GitHub repository for automatic deployments:

1. Go to Cloudflare Dashboard
2. Pages > Create a project
3. Connect to Git
4. Select your repository
5. Configure build settings:
   - Build command: `npm run build`
   - Build output directory: `.next`

## Performance Optimizations

The application is optimized for Cloudflare with:

- ✅ Standalone output
- ✅ Static generation
- ✅ Image optimization
- ✅ Security headers
- ✅ Gzip compression
- ✅ CDN caching

## Monitoring

Monitor your deployment at:
- **Dashboard**: https://dash.cloudflare.com
- **Analytics**: Pages > mutasil-ai > Analytics
- **Logs**: Pages > mutasil-ai > Functions

## Troubleshooting

### Build Fails
```bash
# Clear cache and rebuild
rm -rf .next node_modules
npm install
npm run build
```

### Deployment Issues
```bash
# Check wrangler version
wrangler --version

# Update wrangler
npm update -g wrangler
```

## Support

- **Cloudflare Docs**: https://developers.cloudflare.com/pages/
- **Next.js Docs**: https://nextjs.org/docs
- **GitHub Issues**: Create an issue in the repository
