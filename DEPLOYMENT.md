# QuillVault Deployment Guide

## What You Have

A complete Progressive Web App (PWA) that works offline-first on iPhone, iPad, and desktop browsers.

## Files Included

```
quillvault/
├── index.html          # Main app interface
├── styles.css          # All styling
├── manifest.json       # PWA manifest
├── sw.js              # Service worker for offline
├── db.js              # IndexedDB database layer
├── utils.js           # Utility functions
├── parser.js          # File parsing (JSON, HTML, etc.)
├── editor.js          # Editor with versioning
├── vault.js           # Document library
├── tools.js           # File tools (convert, split, export)
├── app.js             # Main app initialization
├── README.md          # User documentation
├── USAGE_GUIDE.md     # Detailed usage instructions
└── DEPLOYMENT.md      # This file
```

## Option 1: Test Locally (Easiest)

**Requirements:** Python 3 (usually pre-installed on Mac/Linux)

1. Open Terminal/Command Prompt
2. Navigate to the quillvault folder:
   ```bash
   cd /path/to/quillvault
   ```
3. Start a local server:
   ```bash
   python3 -m http.server 8000
   ```
4. Open your browser to: `http://localhost:8000`
5. The app should load

**Test on iPhone/iPad:**
1. Find your computer's local IP address:
   - Mac: System Preferences → Network → look for IP (e.g., 192.168.1.5)
   - Windows: `ipconfig` in Command Prompt
2. On your iPhone/iPad (same WiFi), open Safari
3. Navigate to: `http://YOUR_IP:8000` (e.g., `http://192.168.1.5:8000`)
4. Test the app
5. Tap Share → Add to Home Screen to install as PWA

## Option 2: Deploy to GitHub Pages (Free)

**Requirements:** GitHub account

1. Create a new GitHub repository (e.g., "quillvault")
2. Upload all files to the repository
3. Go to Settings → Pages
4. Source: Deploy from a branch
5. Branch: main (or master)
6. Save
7. Your site will be live at: `https://yourusername.github.io/quillvault`

**Install on iPhone:**
1. Open Safari, go to your GitHub Pages URL
2. Tap Share → Add to Home Screen
3. App installs like a native app

## Option 3: Deploy to Netlify (Free, Better Performance)

**Requirements:** Netlify account (free)

1. Sign up at netlify.com
2. Click "Add new site" → "Deploy manually"
3. Drag the entire quillvault folder into the drop zone
4. Site deploys instantly
5. You get a URL like: `https://random-name-12345.netlify.app`
6. Optional: Set a custom subdomain in Site Settings

**Install on iPhone:**
Same as GitHub Pages instructions above.

## Option 4: Deploy to Vercel (Free, Fast)

**Requirements:** Vercel account (free)

1. Sign up at vercel.com
2. Click "Add New" → "Project"
3. Import from GitHub (or drag files)
4. Deploy
5. You get a URL like: `https://quillvault.vercel.app`

## Option 5: Self-Host (Advanced)

If you have a web server (Apache, Nginx, etc.):

1. Upload all files to your web root
2. Make sure HTTPS is enabled (required for PWAs)
3. Configure proper MIME types for .json and .js files
4. Access via your domain

## Icons (Important!)

Before deploying, create proper app icons:

**Quick Method:**
1. Design a 1024x1024px icon (simple "Q" or pen logo)
2. Use https://realfavicongenerator.net
3. Upload your design
4. Download the generated icons
5. Replace `icon-192.png` and `icon-512.png`

**Manual Method:**
1. Create 192x192px PNG → save as `icon-192.png`
2. Create 512x512px PNG → save as `icon-512.png`
3. Make sure they're in the quillvault root folder

## HTTPS Requirement

PWAs require HTTPS. All the deployment options above provide HTTPS automatically:
- ✅ GitHub Pages: HTTPS enabled
- ✅ Netlify: HTTPS enabled
- ✅ Vercel: HTTPS enabled
- ✅ Local testing: No HTTPS needed

If self-hosting, use Let's Encrypt for free HTTPS.

## Testing After Deployment

1. **Desktop Test:**
   - Open in Chrome/Edge
   - Check for install prompt
   - Open DevTools → Application → Service Workers
   - Verify service worker is active

2. **iPhone/iPad Test:**
   - Open in Safari
   - Tap Share → Add to Home Screen
   - Open from home screen
   - Test offline: enable Airplane Mode, app should still work

3. **Feature Test:**
   - Import a test file
   - Create a new document
   - Edit and save versions
   - Search
   - Export
   - Tools (converter, splitter)

## Troubleshooting Deployment

### PWA not installing
- Check HTTPS is enabled
- Check `manifest.json` is accessible
- Check browser console for errors
- Verify icons exist and are proper size

### Service worker not registering
- Check `sw.js` is in root directory
- Check browser console for errors
- Clear cache and hard reload
- Make sure all files are served with correct MIME types

### Files not loading
- Check all paths are relative (no `/` at start)
- Verify all files uploaded correctly
- Check browser console for 404 errors

### Database not working
- Check browser supports IndexedDB (all modern browsers do)
- Check browser storage isn't disabled
- Try in Incognito/Private mode

## Performance Tips

1. **Enable Compression:**
   - Most hosting providers do this automatically
   - If self-hosting, enable gzip on your server

2. **Cache Headers:**
   - Set proper cache headers for static files
   - Service worker handles offline caching

3. **Minification (Optional):**
   - For production, minify CSS and JS
   - Tools: `terser` for JS, `cssnano` for CSS

## Custom Domain (Optional)

**GitHub Pages:**
1. Settings → Pages → Custom domain
2. Add your domain (e.g., quillvault.yourdomain.com)
3. Configure DNS CNAME record

**Netlify/Vercel:**
1. Site Settings → Domain management
2. Add custom domain
3. Follow DNS configuration instructions

## Updates

To update the app after deployment:

**GitHub Pages:**
1. Commit changes to your repo
2. Push to GitHub
3. Pages rebuilds automatically

**Netlify:**
1. Drag new files to deploy
2. Or connect to GitHub for auto-deploy

**Vercel:**
1. Push to GitHub
2. Vercel rebuilds automatically

## Security Notes

- QuillVault is client-side only
- No server-side code
- No database to secure
- All data stored locally in browser
- No authentication needed
- No API keys to protect (unless you add AI features)

## Browser Support

**Fully Supported:**
- Safari (iOS/Mac) - Recommended for iPhone/iPad
- Chrome (Android/Desktop)
- Edge (Desktop)

**Limited Support:**
- Firefox (PWA support varies)

**Not Supported:**
- Internet Explorer (deprecated)

## Cost

All free hosting options above have generous free tiers:
- GitHub Pages: Free, unlimited for public repos
- Netlify: Free tier includes 100GB bandwidth/month
- Vercel: Free tier includes 100GB bandwidth/month

For a personal writing tool, you'll never hit these limits.

## Next Steps

1. Choose a deployment method
2. Create icons
3. Deploy
4. Test on your devices
5. Install as PWA on iPhone/iPad
6. Start using it!

## Support

If you run into issues:
1. Check browser console (F12 → Console tab)
2. Verify all files uploaded correctly
3. Test in Incognito/Private mode
4. Clear browser cache
5. Check HTTPS is working

---

**Recommended Path for You:**

Since you want to use this on iPhone/iPad immediately:

1. Use **Netlify** (easiest, fastest)
2. Upload files
3. Get your URL
4. Open in Safari on iPhone
5. Add to Home Screen
6. Done!

Total time: ~5 minutes.
