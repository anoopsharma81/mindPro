# 🚀 Quick Reference: AI Provider Switching

## Current Status
```bash
# Check what's running
curl http://localhost:3001/api/health | python3 -m json.tool | grep -A 10 "ai"
```

## Switch to Gemini
```bash
# Option 1: Edit .env
echo "AI_PROVIDER=gemini" > backend/.env.provider
cat backend/.env.provider >> backend/.env

# Option 2: Use script
./switch-ai-provider.sh
# Select: 1) Gemini (Google)

# Restart server
cd backend && npm restart
```

## Switch to OpenAI
```bash
# Option 1: Edit .env
echo "AI_PROVIDER=openai" > backend/.env.provider  
cat backend/.env.provider >> backend/.env

# Option 2: Use script
./switch-ai-provider.sh
# Select: 2) OpenAI (GPT)

# Restart server
cd backend && npm restart
```

## Test Your Setup
```bash
# Health check
curl http://localhost:3001/api/health

# Status with details
curl http://localhost:3001/api/status | python3 -m json.tool

# Watch logs
tail -f ~/.cursor/projects/Users-gbc-code-mindPro/terminals/4.txt
```

## Model Equivalents

| OpenAI Model | Gemini Equivalent | Use Case |
|--------------|-------------------|----------|
| gpt-4o | gemini-1.5-pro-002 | Complex reasoning, vision |
| gpt-4o-mini | gemini-1.5-flash-002 | Fast responses |
| gpt-3.5-turbo | gemini-1.5-flash-002 | General tasks |

## Cost per 1M Tokens (Input)

| Model | Cost | Provider |
|-------|------|----------|
| Gemini 1.5 Flash | $0.075 | Google |
| Gemini 1.5 Pro | $1.25 | Google |
| GPT-3.5 Turbo | $1.50 | OpenAI |
| GPT-4o-mini | $0.15 | OpenAI |
| GPT-4o | $5.00 | OpenAI |

**→ Gemini is 3-20x cheaper! 💰**

## Environment Variables

```bash
# In backend/.env

# Your Gemini key (already set)
GEMINI_API_KEY=AIzaSyA_EpBk4uiUTwADFahzDx51K0nTfA5wd2E

# Your OpenAI key (keep for switching)
OPENAI_API_KEY=sk-...

# Which one to use (change this to switch)
AI_PROVIDER=gemini  # or 'openai'
```

## Files Reference

| File | Purpose |
|------|---------|
| `backend/aiProvider.js` | AI abstraction layer |
| `backend/server.js` | API endpoints (updated) |
| `backend/.env` | Configuration |
| `setup-gemini.sh` | Initial setup |
| `switch-ai-provider.sh` | Quick switcher |
| `GOOGLE_GEMINI_INTEGRATION.md` | Full documentation |
| `GEMINI_INTEGRATION_SUMMARY.md` | Complete summary |
| `QUICK_REFERENCE.md` | This file |

## Common Commands

```bash
# Start backend
cd backend && npm start

# Restart backend
cd backend && npm restart

# Stop backend
cd backend && npm stop
# OR
pkill -f "node.*server.js"

# Check if running
lsof -i :3001

# View logs in real-time
tail -f backend/logs/combined.log
```

## API Endpoints (All Updated)

All these endpoints now use the configured AI provider:

- `POST /api/extract` - Document/photo extraction
- `POST /api/reflection/selfplay` - Reflection improvement
- `POST /api/cpd` - CPD auto-tagging
- `POST /api/reflections/transcribe` - Audio transcription (always Whisper)
- `POST /api/reflections/structure` - Voice structuring
- `POST /api/reflections/collective` - Collective reflection
- `POST /api/learning-loop/generate` - Learning loop generation
- `GET /api/health` - Health check
- `GET /api/status` - Detailed status

## Troubleshooting One-Liners

```bash
# Backend not starting?
cd backend && rm -rf node_modules && npm install && npm start

# Wrong API being used?
grep AI_PROVIDER backend/.env

# Want to reset to Gemini?
sed -i.bak 's/AI_PROVIDER=.*/AI_PROVIDER=gemini/' backend/.env

# Check API keys are set?
cat backend/.env | grep -E "(GEMINI|OPENAI)_API_KEY"

# See what the AI returns?
# (Add this to any API endpoint)
curl -X POST http://localhost:3001/api/health \
  -H "Content-Type: application/json"
```

## Testing Workflow

1. **Start with Gemini** (already done ✅)
   ```bash
   # Already running!
   # Use your Flutter app normally
   ```

2. **Switch to OpenAI to compare**
   ```bash
   ./switch-ai-provider.sh
   # Select OpenAI
   cd backend && npm restart
   # Test same features
   ```

3. **Switch back to Gemini**
   ```bash
   ./switch-ai-provider.sh
   # Select Gemini
   cd backend && npm restart
   ```

## Quick Decisions

**Use Gemini when:**
- ✅ Cost is important (3-20x cheaper)
- ✅ You need fast responses
- ✅ You want large context windows
- ✅ General use (default)

**Use OpenAI when:**
- ✅ You need Whisper audio transcription
- ✅ Testing/comparing quality
- ✅ You have existing OpenAI credits
- ✅ Very specific GPT-4 requirements

## Support

- **Full Documentation:** `GOOGLE_GEMINI_INTEGRATION.md`
- **Summary:** `GEMINI_INTEGRATION_SUMMARY.md`
- **Code:** `backend/aiProvider.js`
- **Health Check:** http://localhost:3001/api/health
- **Status:** http://localhost:3001/api/status

---

**Remember:** Your Flutter app needs NO CHANGES! The backend handles everything. 🎉
