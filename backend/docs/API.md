# Metanoia Backend API Documentation

**Version**: 1.0.0  
**Base URL**: `http://localhost:3001/api` (development)  
**Authentication**: Firebase ID Token (Bearer token)

---

## Table of Contents

1. [Authentication](#authentication)
2. [Endpoints](#endpoints)
3. [Error Handling](#error-handling)
4. [Rate Limiting](#rate-limiting)
5. [Request Validation](#request-validation)

---

## Authentication

All endpoints (except `/api/health` and `/api/status`) require authentication.

### Headers
```
Authorization: Bearer <firebase-id-token>
Content-Type: application/json
```

### Getting a Token
The Flutter app automatically includes the Firebase ID token in requests via the HTTP client interceptor.

---

## Endpoints

### Health Check

**GET** `/api/health`

Check backend service health.

**Response** (200 OK):
```json
{
  "status": "ok",
  "timestamp": "2026-01-04T11:47:54.655Z",
  "version": "1.0.0",
  "uptime": 123.45,
  "environment": "development",
  "checks": {
    "firebase": {
      "initialized": false,
      "status": "not_initialized"
    },
    "openai": {
      "configured": true,
      "status": "ok"
    },
    "storage": {
      "status": "ok"
    }
  },
  "usage": {
    "tokens": 0,
    "cost": "0.00",
    "date": "2026-01-04"
  },
  "responseTime": "10ms"
}
```

---

### Status

**GET** `/api/status`

Get detailed service status and metrics.

**Response** (200 OK):
```json
{
  "service": "Metanoia Backend",
  "version": "1.0.0",
  "uptime": 123.45,
  "timestamp": "2026-01-04T11:47:54.655Z",
  "environment": "development",
  "services": {
    "firebase": {
      "status": "operational",
      "initialized": true
    },
    "openai": {
      "status": "operational",
      "configured": true
    },
    "storage": {
      "status": "operational"
    }
  },
  "usage": {
    "tokens": 0,
    "cost": "0.00",
    "date": "2026-01-04"
  },
  "memory": {
    "used": 45,
    "total": 128,
    "unit": "MB"
  }
}
```

---

### Extract Reflection from Document/Photo

**POST** `/api/extract`

Extract and structure reflection content from documents or photos.

**Request Body**:
```json
{
  "photoUrl": "https://storage.googleapis.com/...",
  "source": "photo",
  "mimeType": "image/jpeg"
}
```

**Validation**:
- `photoUrl`: Valid URL (required)
- `source`: One of: `photo`, `document`, `gallery` (required)
- `mimeType`: String (required)

**Response** (200 OK):
```json
{
  "reflection": {
    "title": "Ward Round Reflection",
    "what": "...",
    "soWhat": "...",
    "nowWhat": "...",
    "tags": ["ward-round", "sepsis"],
    "suggestedDomains": [1, 2],
    "confidence": 0.85
  },
  "metadata": {
    "source": "photo",
    "extractedText": "...",
    "processingMethod": "vision-api"
  }
}
```

**Rate Limit**: 20 requests/hour

---

### Self-Play Reflection Improvement

**POST** `/api/reflection/selfplay`

Improve a reflection using AI self-play.

**Request Body**:
```json
{
  "year": "2024",
  "title": "Reflection Title",
  "context": "Original reflection text...",
  "iterations": 3
}
```

**Validation**:
- `context`: String, 10-50,000 characters (required)
- `year`: String, max 20 characters (optional)
- `title`: String, max 200 characters (optional)
- `iterations`: Number, 1-10 (default: 3)

**Response** (200 OK):
```json
{
  "improved": "Improved reflection text...",
  "score": 8.5,
  "iterations": [
    {
      "version": 1,
      "text": "..."
    }
  ],
  "usage": {
    "prompt_tokens": 500,
    "completion_tokens": 300,
    "total_tokens": 800
  }
}
```

**Rate Limit**: 20 requests/hour

---

### Generate Collective Reflection

**POST** `/api/reflections/collective`

Generate a collective reflection from multiple reflections.

**Request Body**:
```json
{
  "reflectionTexts": [
    "Reflection 1 text...",
    "Reflection 2 text...",
    "Reflection 3 text..."
  ],
  "dateRange": "January 2024 - March 2024"
}
```

**Validation**:
- `reflectionTexts`: Array of strings, 1-50 items (required)
- `dateRange`: String, max 100 characters (optional)

**Response** (200 OK):
```json
{
  "collectiveReflection": "Combined reflection text...",
  "metadata": {
    "reflectionCount": 3,
    "dateRange": "January 2024 - March 2024",
    "tokensUsed": 1500
  }
}
```

**Rate Limit**: 20 requests/hour

---

### Transcribe Audio

**POST** `/api/reflections/transcribe`

Transcribe audio using OpenAI Whisper.

**Request Body**:
```json
{
  "audioUrl": "https://storage.googleapis.com/..."
}
```

**Validation**:
- `audioUrl`: Valid URL (required)

**Response** (200 OK):
```json
{
  "text": "Transcribed text...",
  "confidence": 0.92,
  "language": "en",
  "duration": 120.5
}
```

**Rate Limit**: 20 requests/hour

---

### Structure Transcription

**POST** `/api/reflections/structure`

Structure a voice transcription into reflection format.

**Request Body**:
```json
{
  "transcription": "Voice transcription text..."
}
```

**Validation**:
- `transcription`: String, 1-100,000 characters (required)

**Response** (200 OK):
```json
{
  "title": "Voice Reflection",
  "what": "...",
  "soWhat": "...",
  "nowWhat": "...",
  "tags": ["voice"],
  "suggestedDomains": [1]
}
```

**Rate Limit**: 20 requests/hour

---

### Generate Learning Loop

**POST** `/api/learning-loop/generate`

Generate a Learning Loop from clinical text.

**Request Body**:
```json
{
  "clinical_text": "Clinical case description..."
}
```

**Validation**:
- `clinical_text`: String, 10-50,000 characters (required)

**Response** (200 OK):
```json
{
  "success": true,
  "learning_loop": {
    "encoding": {
      "pattern_name": "..."
    },
    "prediction": {
      "probability_pct": 85
    }
  }
}
```

**Rate Limit**: 20 requests/hour

---

### Auto-Tag CPD

**POST** `/api/cpd`

Auto-tag a CPD entry using AI.

**Request Body**:
```json
{
  "year": "2024",
  "title": "CPD Title",
  "summary": "CPD summary...",
  "hours": 5,
  "date": "2024-01-15"
}
```

**Validation**:
- `title`: String, max 200 characters (required)
- `summary`: String, max 5,000 characters (optional)
- `hours`: Number, 0-1,000 (optional)
- `date`: ISO date string (optional)
- `year`: String, max 20 characters (optional)

**Response** (200 OK):
```json
{
  "autoTags": {
    "suggestedType": "course",
    "domains": [1, 2],
    "impact": "Improved patient care..."
  }
}
```

---

### Reinforce Reflection

**POST** `/api/reflection/reinforce`

Record rating for reinforcement learning.

**Request Body**:
```json
{
  "year": "2024",
  "rid": "reflection-id",
  "rating": 8
}
```

**Validation**:
- `rid`: String (required)
- `rating`: Number, 1-10 (required)
- `year`: String, max 20 characters (optional)

**Response** (200 OK):
```json
{
  "success": true,
  "message": "Rating recorded for future model improvements"
}
```

---

## Error Handling

### Error Response Format

```json
{
  "error": "Error type",
  "message": "Human-readable error message",
  "details": "Additional error details"
}
```

### Error Codes

| Status Code | Description |
|------------|-------------|
| 400 | Bad Request - Validation failed |
| 401 | Unauthorized - Invalid or missing token |
| 429 | Too Many Requests - Rate limit exceeded |
| 500 | Internal Server Error |
| 503 | Service Unavailable - Health check degraded |

### Validation Errors

When validation fails (400):
```json
{
  "error": "Validation failed",
  "message": "Request validation failed",
  "details": [
    {
      "field": "photoUrl",
      "message": "photoUrl must be a valid URL",
      "value": "invalid-url"
    }
  ]
}
```

### Rate Limit Errors

When rate limit exceeded (429):
```json
{
  "error": "Too many requests",
  "message": "Please try again later.",
  "retryAfter": 900
}
```

---

## Rate Limiting

### General API Endpoints
- **Limit**: 100 requests per 15 minutes per IP
- **Headers**: 
  - `X-RateLimit-Limit`: 100
  - `X-RateLimit-Remaining`: 95
  - `X-RateLimit-Reset`: Timestamp

### AI Endpoints
- **Limit**: 20 requests per hour per IP
- **Endpoints**:
  - `/api/extract`
  - `/api/reflection/selfplay`
  - `/api/reflections/collective`
  - `/api/reflections/transcribe`
  - `/api/reflections/structure`
  - `/api/learning-loop/generate`

---

## Request Validation

All POST endpoints use Joi validation schemas. Invalid requests return 400 with detailed error messages.

### Validation Rules

- **URLs**: Must be valid URIs
- **Strings**: Length limits enforced
- **Numbers**: Min/max ranges enforced
- **Arrays**: Item count limits enforced
- **Dates**: ISO format required

---

## Request ID

All responses include an `X-Request-ID` header for tracking requests across services.

**Example**:
```
X-Request-ID: 550e8400-e29b-41d4-a716-446655440000
```

---

## Response Compression

Responses larger than 1KB are automatically compressed with gzip.

---

## Security Headers

All responses include security headers:
- `X-Content-Type-Options: nosniff`
- `X-Frame-Options: DENY`
- `X-XSS-Protection: 1; mode=block`
- `Strict-Transport-Security` (production only)

---

## Usage Tracking

OpenAI API usage is tracked daily:
- Token count
- Cost calculation
- Available in `/api/status` endpoint

---

## Examples

### cURL Examples

**Health Check**:
```bash
curl http://localhost:3001/api/health
```

**Extract Reflection** (with auth):
```bash
curl -X POST http://localhost:3001/api/extract \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "photoUrl": "https://...",
    "source": "photo",
    "mimeType": "image/jpeg"
  }'
```

---

## Support

For issues or questions:
- Check logs: `backend/logs/combined.log`
- Health check: `/api/health`
- Status: `/api/status`

---

**Last Updated**: 2026-01-04
