# Backend Next Actions - Immediate Steps

**Quick Reference**: What to do next

---

## 🚀 Start Here (1 Hour)

### 1. Set Up Backups (30 min)

```bash
# Create backup bucket
gsutil mb gs://mindclon-dev-backups

# Test Firestore backup
cd scripts
./backup-firestore.sh

# Test Storage backup
./backup-storage.sh

# Schedule daily backups
gcloud scheduler jobs create http firestore-backup \
  --schedule="0 2 * * *" \
  --uri="https://YOUR_REGION-YOUR_PROJECT.cloudfunctions.net/triggerBackup" \
  --http-method=POST
```

### 2. Set Up Monitoring (30 min)

```bash
# Run monitoring setup
export NOTIFICATION_EMAIL="your-email@example.com"
cd scripts
./setup-monitoring.sh

# Or manually enable
gcloud services enable monitoring.googleapis.com
gcloud monitoring uptime-checks create health-check \
  --http-check-path="/api/health" \
  --period=60s
```

---

## 📝 This Week (4-6 Hours)

### 3. Add Request Validation

Create `backend/middleware/validation.js`:

```javascript
import Joi from 'joi';

export const validate = (schema) => {
  return (req, res, next) => {
    const { error, value } = schema.validate(req.body, {
      abortEarly: false,
      stripUnknown: true
    });
    
    if (error) {
      return res.status(400).json({
        error: 'Validation failed',
        details: error.details.map(d => ({
          field: d.path.join('.'),
          message: d.message
        }))
      });
    }
    
    req.body = value;
    next();
  };
};

// Example schema
export const extractSchema = Joi.object({
  photoUrl: Joi.string().uri().required(),
  source: Joi.string().valid('photo', 'document', 'gallery').required(),
  mimeType: Joi.string().required()
});
```

Install: `npm install joi`

### 4. Create API Documentation

Create `backend/docs/API.md` with:
- All endpoints
- Request/response examples
- Error codes
- Authentication requirements

Or use Swagger:
```bash
npm install swagger-jsdoc swagger-ui-express
```

---

## 🧪 This Month (1-2 Weeks)

### 5. Add Testing

```bash
npm install --save-dev jest supertest
```

Create `backend/tests/health.test.js`:
```javascript
import request from 'supertest';
import app from '../server.js';

describe('Health Check', () => {
  it('should return 200', async () => {
    const res = await request(app).get('/api/health');
    expect(res.status).toBe(200);
    expect(res.body.status).toBe('ok');
  });
});
```

### 6. Add Error Reporting

```bash
npm install @sentry/node
```

Add to `server.js`:
```javascript
import * as Sentry from '@sentry/node';

Sentry.init({
  dsn: process.env.SENTRY_DSN,
  environment: process.env.NODE_ENV,
});

// Add error handler
app.use(Sentry.Handlers.errorHandler());
```

---

## ⚡ Quick Wins (30 min each)

### Add Compression
```bash
npm install compression
```
```javascript
import compression from 'compression';
app.use(compression());
```

### Add Helmet
```bash
npm install helmet
```
```javascript
import helmet from 'helmet';
app.use(helmet());
```

### Add Request ID
```javascript
import { randomUUID } from 'crypto';

app.use((req, res, next) => {
  req.id = randomUUID();
  res.setHeader('X-Request-ID', req.id);
  logger.info('Request started', { requestId: req.id, path: req.path });
  next();
});
```

---

## 📋 Checklist

### Critical (This Week)
- [ ] Automated backups configured
- [ ] Monitoring alerts set up
- [ ] Request validation added
- [ ] API documentation created

### High Priority (This Month)
- [ ] Testing suite set up
- [ ] Error reporting (Sentry)
- [ ] Performance optimization
- [ ] Request ID tracking

### Medium Priority (Next Month)
- [ ] API versioning
- [ ] CI/CD pipeline
- [ ] Security audit
- [ ] Load testing

---

**Start with backups and monitoring - they're critical and only take 1 hour!**
