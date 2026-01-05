# Install Dependencies and Start Server

## Quick Commands

Run these commands in your terminal:

### 1. Install Dependencies

```bash
cd backend
npm install
```

This will install:
- `joi` - Request validation
- `compression` - Response compression  
- `helmet` - Security headers

### 2. Verify Installation

```bash
npm run test-setup
```

Should show all dependencies as ✅

### 3. Start Server

```bash
npm start
```

You should see:
```
🚀 Metanoia Backend API running on http://localhost:3001
📡 Health check: http://localhost:3001/api/health
📊 Status: http://localhost:3001/api/status
```

---

## Test New Features

### Test Request Validation

```bash
# Should return validation error
curl -X POST http://localhost:3001/api/extract \
  -H "Content-Type: application/json" \
  -d '{"photoUrl": "invalid-url"}'
```

Expected response:
```json
{
  "error": "Validation failed",
  "message": "Request validation failed",
  "details": [
    {
      "field": "photoUrl",
      "message": "photoUrl must be a valid URL"
    },
    {
      "field": "source",
      "message": "source is required"
    }
  ]
}
```

### Test Request ID

```bash
curl -I http://localhost:3001/api/health | grep X-Request-ID
```

Should show:
```
X-Request-ID: 550e8400-e29b-41d4-a716-446655440000
```

### Test Compression

```bash
curl -H "Accept-Encoding: gzip" \
  -v http://localhost:3001/api/status 2>&1 | grep -i "content-encoding"
```

Should show:
```
< content-encoding: gzip
```

### Test Security Headers

```bash
curl -I http://localhost:3001/api/health
```

Should show:
```
X-Content-Type-Options: nosniff
X-Frame-Options: DENY
X-XSS-Protection: 1; mode=block
X-Request-ID: ...
```

---

## Troubleshooting

### If npm install fails with permission errors:

```bash
# Fix npm permissions
sudo chown -R $(whoami) ~/.npm

# Then try again
cd backend
npm install
```

### If server won't start:

```bash
# Check for errors
npm start

# Check if port is in use
lsof -ti :3001 | xargs kill -9

# Try different port
PORT=3002 npm start
```

### If validation doesn't work:

1. Check `middleware/validation.js` exists
2. Verify imports in `server.js`
3. Check logs: `tail -f logs/combined.log`

---

## What's New

After installing and restarting, you'll have:

✅ **Request Validation** - All endpoints validated with Joi
✅ **Compression** - Automatic gzip compression
✅ **Security Headers** - Enhanced with Helmet
✅ **Request IDs** - Track requests with UUIDs
✅ **Better Errors** - Detailed validation messages

---

**Run `npm install` in the backend directory, then `npm start`!** 🚀
