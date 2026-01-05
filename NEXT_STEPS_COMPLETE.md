# Next Steps - Setup Instructions

**Status**: Ready to run

---

## ✅ Completed Automatically

1. ✅ **Logs directory created** - `backend/logs/`
2. ✅ **Setup script created** - `backend/setup.sh`
3. ✅ **Dependencies verified** - All packages in `package.json`

---

## 🔧 Manual Steps Required

### Step 1: Install Dependencies

**Option A: Run setup script** (Recommended)
```bash
cd backend
./setup.sh
```

**Option B: Manual install**
```bash
cd backend
npm install
```

This will install:
- `express-rate-limit` - Rate limiting
- `winston` - Structured logging
- All other dependencies

---

### Step 2: Verify .env File

Make sure `backend/.env` exists with:

```env
# Required
OPENAI_API_KEY=sk-your-key-here
PORT=3001
NODE_ENV=development

# Optional (for production)
FIREBASE_SERVICE_ACCOUNT_PATH=./firebase-service-account.json
ALLOW_DEV_AUTH_BYPASS=true
LOG_LEVEL=info
```

---

### Step 3: Start the Server

```bash
cd backend
npm start
```

You should see:
```
🚀 Metanoia Backend API running on http://localhost:3001
📡 Health check: http://localhost:3001/api/health
📊 Status: http://localhost:3001/api/status

✅ OpenAI API: Configured
✅ Firebase Admin: Configured (or Running without auth)

Ready for requests! 🎉
```

---

### Step 4: Test the Endpoints

**Health Check:**
```bash
curl http://localhost:3001/api/health
```

Expected response:
```json
{
  "status": "ok",
  "timestamp": "2024-...",
  "version": "1.0.0",
  "uptime": 123.45,
  "environment": "development",
  "checks": {
    "firebase": { ... },
    "openai": { ... },
    "storage": { ... }
  },
  "usage": {
    "tokens": 0,
    "cost": "0.00",
    "date": "..."
  }
}
```

**Status Endpoint:**
```bash
curl http://localhost:3001/api/status
```

**Check Logs:**
```bash
# View error logs
tail -f backend/logs/error.log

# View all logs
tail -f backend/logs/combined.log
```

---

### Step 5: Test Rate Limiting

```bash
# Make multiple requests quickly
for i in {1..105}; do
  curl -s http://localhost:3001/api/health | jq .status
done
```

After 100 requests, you should see:
```json
{
  "error": "Too many requests",
  "message": "Please try again later.",
  "retryAfter": 900
}
```

---

## 🧪 Testing Checklist

- [ ] Server starts without errors
- [ ] Health check returns 200
- [ ] Status endpoint shows usage tracking
- [ ] Logs are being written to `logs/` directory
- [ ] Rate limiting works (test with 101+ requests)
- [ ] Security headers are present (check response headers)

---

## 📊 Verify Features

### 1. Rate Limiting
```bash
# Should work
curl http://localhost:3001/api/health

# After 100 requests in 15 min, should get 429
```

### 2. Logging
```bash
# Make a request
curl http://localhost:3001/api/health

# Check logs
cat backend/logs/combined.log | tail -1
```

### 3. Usage Tracking
```bash
# Make an AI request (if you have OpenAI key)
# Then check usage
curl http://localhost:3001/api/status | jq .usage
```

### 4. Security Headers
```bash
curl -I http://localhost:3001/api/health

# Should see:
# X-Content-Type-Options: nosniff
# X-Frame-Options: DENY
# X-XSS-Protection: 1; mode=block
```

---

## 🐛 Troubleshooting

### "Cannot find module 'express-rate-limit'"
**Fix**: Run `npm install` in the backend directory

### "Cannot find module 'winston'"
**Fix**: Run `npm install` in the backend directory

### "EACCES: permission denied"
**Fix**: 
```bash
sudo chown -R $(whoami) ~/.npm
npm install
```

### "Port 3001 already in use"
**Fix**: 
```bash
# Find and kill the process
lsof -ti :3001 | xargs kill -9

# Or use a different port
PORT=3002 npm start
```

### Logs directory not created
**Fix**: 
```bash
mkdir -p backend/logs
```

---

## 📝 Next: Production Setup

Once testing is complete:

1. **Set up backups** (use scripts in `scripts/`)
2. **Configure monitoring** (use `scripts/setup-monitoring.sh`)
3. **Set budget alerts** in Google Cloud Console
4. **Deploy to production** (Firebase Functions or Cloud Run)

See `BACKEND_MANAGEMENT_PLAN.md` for full production setup.

---

## ✅ Quick Start Command

```bash
cd backend && ./setup.sh && npm start
```

Then in another terminal:
```bash
curl http://localhost:3001/api/health
```

---

**All setup files are ready! Just run the commands above.** 🚀
