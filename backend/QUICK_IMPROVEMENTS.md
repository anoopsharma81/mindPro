# Quick Backend Improvements - Do Today

**Time**: 2 hours  
**Impact**: High

---

## 1. Graceful Shutdown (30 min)

**File**: `backend/server.js`

Replace server startup with:

```javascript
const server = app.listen(PORT, () => {
  logger.info('Metanoia Backend API started', {
    port: PORT,
    environment: process.env.NODE_ENV || 'development',
    openaiConfigured: !!process.env.OPENAI_API_KEY,
    firebaseConfigured: admin.apps.length > 0
  });
  
  if (process.env.NODE_ENV !== 'production') {
    console.log(`\n🚀 Metanoia Backend API running on http://localhost:${PORT}`);
    console.log(`📡 Health check: http://localhost:${PORT}/api/health`);
    console.log(`📊 Status: http://localhost:${PORT}/api/status`);
    console.log(`\n✅ OpenAI API: ${process.env.OPENAI_API_KEY ? 'Configured' : '❌ NOT CONFIGURED'}`);
    console.log(`✅ Firebase Admin: ${admin.apps.length > 0 ? 'Configured' : '⚠️  Running without auth'}`);
    console.log(`\nReady for requests! 🎉\n`);
  }
});

// Graceful shutdown
const gracefulShutdown = (signal) => {
  logger.info(`${signal} received, shutting down gracefully`);
  
  server.close(() => {
    logger.info('HTTP server closed');
    process.exit(0);
  });
  
  // Force close after 10 seconds
  setTimeout(() => {
    logger.error('Forcing shutdown after timeout');
    process.exit(1);
  }, 10000);
};

process.on('SIGTERM', () => gracefulShutdown('SIGTERM'));
process.on('SIGINT', () => gracefulShutdown('SIGINT'));
```

---

## 2. Request Timeout (30 min)

**Install**:
```bash
npm install connect-timeout
```

**Add to server.js**:
```javascript
import timeout from 'connect-timeout';

// Request timeout (30 seconds)
app.use(timeout('30s'));

// Timeout handler
app.use((req, res, next) => {
  if (!req.timedout) {
    next();
  } else {
    logger.warn('Request timeout', {
      requestId: req.id,
      path: req.path,
      method: req.method
    });
    res.status(408).json({
      error: 'Request timeout',
      message: 'Request took too long to process'
    });
  }
});
```

---

## 3. Error Reporting with Sentry (1 hour)

**Install**:
```bash
npm install @sentry/node
```

**Add to server.js** (at the top):
```javascript
import * as Sentry from '@sentry/node';

// Initialize Sentry
if (process.env.SENTRY_DSN) {
  Sentry.init({
    dsn: process.env.SENTRY_DSN,
    environment: process.env.NODE_ENV || 'development',
    tracesSampleRate: process.env.NODE_ENV === 'production' ? 0.1 : 1.0,
    beforeSend(event, hint) {
      // Add request context
      if (hint.originalException) {
        event.extra = {
          ...event.extra,
          requestId: hint.request?.id,
          userId: hint.request?.user?.uid
        };
      }
      return event;
    }
  });
  
  logger.info('Sentry initialized');
} else {
  logger.info('Sentry not configured (SENTRY_DSN not set)');
}

// Request handler (before routes)
app.use(Sentry.Handlers.requestHandler());

// ... all your routes ...

// Error handler (after routes, before server.listen)
app.use(Sentry.Handlers.errorHandler());
```

**Add to .env**:
```env
SENTRY_DSN=https://your-sentry-dsn@sentry.io/project-id
```

---

## 4. Enhanced Request Context (30 min)

**Add to server.js** (after request ID middleware):

```javascript
// Enhanced request context
app.use((req, res, next) => {
  req.context = {
    requestId: req.id,
    timestamp: new Date().toISOString(),
    ip: req.ip || req.connection.remoteAddress,
    userAgent: req.get('user-agent'),
    method: req.method,
    path: req.path,
    userId: null // Will be set by auth middleware
  };
  
  // Add context to Sentry
  if (process.env.SENTRY_DSN) {
    Sentry.configureScope((scope) => {
      scope.setTag('requestId', req.id);
      scope.setContext('request', req.context);
    });
  }
  
  next();
});

// Update auth middleware to set userId in context
// In verifyFirebaseToken, after setting req.user:
req.context.userId = req.user?.uid;
```

---

## 5. Response Standardization (1 hour)

**Create**: `backend/middleware/response.js`

```javascript
export const standardResponse = (req, res, next) => {
  const originalJson = res.json;
  
  res.json = function(data) {
    const response = {
      success: res.statusCode < 400,
      data: data,
      meta: {
        requestId: req.id,
        timestamp: new Date().toISOString(),
        version: process.env.APP_VERSION || '1.0.0'
      }
    };
    
    // For error responses, include error details
    if (res.statusCode >= 400) {
      response.error = data.error || 'An error occurred';
      response.message = data.message;
      if (data.details) {
        response.details = data.details;
      }
    }
    
    return originalJson.call(this, response);
  };
  
  next();
};
```

**Apply selectively** (not to health/status endpoints):
```javascript
// Apply to API endpoints (not health/status)
app.use('/api/', standardResponse);
app.get('/api/health', ...); // Bypass standard response
app.get('/api/status', ...); // Bypass standard response
```

---

## 📦 Dependencies to Install

```bash
cd backend
npm install connect-timeout @sentry/node
```

---

## ✅ After Implementation

1. **Test graceful shutdown**: `Ctrl+C` should close cleanly
2. **Test timeout**: Make a slow request, should timeout after 30s
3. **Test Sentry**: Trigger an error, check Sentry dashboard
4. **Test context**: Check logs for enhanced context

---

**These 5 improvements will make your backend significantly more robust!** 🚀
