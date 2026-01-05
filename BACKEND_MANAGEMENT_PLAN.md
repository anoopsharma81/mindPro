# Backend Management Plan - Production Ready

**Last Updated**: 2024  
**Status**: Comprehensive plan for stable live app

---

## Table of Contents

1. [Architecture Overview](#architecture-overview)
2. [Backup & Recovery](#backup--recovery)
3. [Security Hardening](#security-hardening)
4. [Monitoring & Alerting](#monitoring--alerting)
5. [Logging Strategy](#logging-strategy)
6. [Deployment Procedures](#deployment-procedures)
7. [Health Checks & Status](#health-checks--status)
8. [Cost Management](#cost-management)
9. [Scaling Strategy](#scaling-strategy)
10. [Disaster Recovery](#disaster-recovery)
11. [Maintenance Procedures](#maintenance-procedures)
12. [Performance Optimization](#performance-optimization)
13. [Documentation & Runbooks](#documentation--runbooks)

---

## Architecture Overview

### Current Setup

```
┌─────────────────┐
│  Flutter App    │
│  (iOS/Android)  │
└────────┬────────┘
         │
         ├─────────────────┐
         │                 │
         ▼                 ▼
┌─────────────────┐  ┌──────────────────┐
│  Firebase       │  │  Backend Server  │
│  Functions      │  │  (Node.js)       │
│  (Cloud)        │  │  (Local/Cloud)   │
└────────┬────────┘  └────────┬─────────┘
         │                     │
         └─────────┬───────────┘
                   │
         ┌─────────▼──────────┐
         │   Firebase         │
         │   - Firestore      │
         │   - Storage        │
         │   - Auth           │
         └─────────┬──────────┘
                   │
         ┌─────────▼──────────┐
         │   External APIs   │
         │   - OpenAI        │
         │   - Google Cloud  │
         └───────────────────┘
```

### Infrastructure Components

1. **Firebase Services**
   - Firestore (database)
   - Storage (files)
   - Functions (serverless)
   - Authentication

2. **Backend Server** (Node.js)
   - Local development
   - Cloud deployment (optional)

3. **External Services**
   - OpenAI API
   - Google Cloud Vision (if used)

---

## Backup & Recovery

### 1. Firestore Backups

#### Automated Daily Backups

**Setup Script**: `scripts/backup-firestore.sh`

```bash
#!/bin/bash
# Firestore Daily Backup Script

PROJECT_ID="mindclon-dev"
BACKUP_BUCKET="gs://mindclon-dev-backups/firestore"
DATE=$(date +%Y%m%d)

# Create daily backup
gcloud firestore export gs://${BACKUP_BUCKET}/firestore-${DATE} \
  --project=${PROJECT_ID}

# Keep only last 30 days
gsutil -m rm -r gs://${BACKUP_BUCKET}/firestore-$(date -d '30 days ago' +%Y%m%d) 2>/dev/null

echo "✅ Firestore backup completed: firestore-${DATE}"
```

**Schedule**: Use Cloud Scheduler (daily at 2 AM)

```bash
# Create Cloud Scheduler job
gcloud scheduler jobs create http firestore-daily-backup \
  --schedule="0 2 * * *" \
  --uri="https://YOUR_REGION-YOUR_PROJECT.cloudfunctions.net/triggerBackup" \
  --http-method=POST \
  --time-zone="UTC"
```

#### Manual Backup

```bash
# Export entire database
gcloud firestore export gs://mindclon-dev-backups/firestore-manual-$(date +%Y%m%d-%H%M%S) \
  --project=mindclon-dev

# Export specific collection
gcloud firestore export gs://mindclon-dev-backups/firestore-profiles-$(date +%Y%m%d) \
  --collection-ids=profiles \
  --project=mindclon-dev
```

#### Restore Procedure

```bash
# List available backups
gsutil ls gs://mindclon-dev-backups/firestore/

# Restore from backup
gcloud firestore import gs://mindclon-dev-backups/firestore/firestore-20240115 \
  --project=mindclon-dev

# Restore to different project (for testing)
gcloud firestore import gs://mindclon-dev-backups/firestore/firestore-20240115 \
  --project=mindclon-test
```

### 2. Storage Backups

#### Automated Backups

```bash
#!/bin/bash
# Storage Daily Backup Script

SOURCE_BUCKET="mindclon-dev.appspot.com"
BACKUP_BUCKET="mindclon-dev-backups/storage"
DATE=$(date +%Y%m%d)

# Sync to backup bucket
gsutil -m rsync -r gs://${SOURCE_BUCKET} gs://${BACKUP_BUCKET}/storage-${DATE}

# Keep only last 30 days
gsutil -m rm -r gs://${BACKUP_BUCKET}/storage-$(date -d '30 days ago' +%Y%m%d) 2>/dev/null

echo "✅ Storage backup completed: storage-${DATE}"
```

#### Restore Storage

```bash
# Restore entire storage
gsutil -m rsync -r gs://mindclon-dev-backups/storage/storage-20240115 gs://mindclon-dev.appspot.com

# Restore specific user folder
gsutil -m rsync -r gs://mindclon-dev-backups/storage/storage-20240115/users/user123 gs://mindclon-dev.appspot.com/users/user123
```

### 3. Code & Configuration Backups

#### Git Repository

- ✅ All code in Git
- ✅ Use tags for releases
- ✅ Branch protection for main

#### Configuration Backups

```bash
# Backup environment variables
firebase functions:config:get > config-backup-$(date +%Y%m%d).json

# Backup security rules
cp firestore.rules backups/firestore.rules.$(date +%Y%m%d)
cp storage.rules backups/storage.rules.$(date +%Y%m%d)
```

### 4. Backup Retention Policy

| Backup Type | Retention | Location |
|------------|-----------|----------|
| Firestore | 30 days daily | GCS bucket |
| Storage | 30 days daily | GCS bucket |
| Code | Permanent | Git |
| Config | 90 days | Git + GCS |

### 5. Recovery Testing

**Schedule**: Monthly

```bash
# Test restore to staging environment
./scripts/test-restore.sh staging firestore-20240115
```

---

## Security Hardening

### 1. Authentication & Authorization

#### ✅ Already Implemented
- Firebase token verification
- User-scoped data access
- Production auth requirements

#### Additional Hardening

**Rate Limiting** (Add to backend)

```javascript
// backend/server.js
import rateLimit from 'express-rate-limit';

const apiLimiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100, // Limit each IP to 100 requests per windowMs
  message: 'Too many requests, please try again later.',
  standardHeaders: true,
  legacyHeaders: false,
});

app.use('/api/', apiLimiter);

// Stricter limits for AI endpoints
const aiLimiter = rateLimit({
  windowMs: 60 * 60 * 1000, // 1 hour
  max: 20, // 20 AI requests per hour
  message: 'AI request limit exceeded. Please try again later.',
});

app.use('/api/reflection/selfplay', aiLimiter);
app.use('/api/extract', aiLimiter);
app.use('/api/learning-loop/generate', aiLimiter);
```

**Install**: `npm install express-rate-limit`

### 2. API Key Management

#### Current Setup
- ✅ API keys in environment variables
- ✅ Firebase Secrets for Functions

#### Additional Security

**Key Rotation Script**: `scripts/rotate-api-keys.sh`

```bash
#!/bin/bash
# Rotate OpenAI API Key

# 1. Generate new key in OpenAI dashboard
# 2. Update Firebase secret
firebase functions:secrets:set OPENAI_API_KEY

# 3. Redeploy functions
firebase deploy --only functions

# 4. Update backend .env (if using)
# 5. Restart backend server
```

**Key Rotation Schedule**: Quarterly

### 3. Firestore Security Rules

#### Current Rules Status
- ✅ User-scoped access
- ✅ Year-based isolation
- ✅ Learning loops fixed

#### Additional Hardening

**Add Field Validation**:

```javascript
// firestore.rules
match /profiles/{uid} {
  allow create: if request.auth != null 
    && request.auth.uid == uid
    && request.resource.data.keys().hasAll(['displayName', 'gmcNumber'])
    && request.resource.data.displayName is string
    && request.resource.data.displayName.size() <= 100
    && request.resource.data.gmcNumber is string
    && request.resource.data.gmcNumber.size() <= 20;
}
```

### 4. Storage Security

#### Current Rules
- ✅ User-scoped access
- ✅ Owner-only read/write

#### Additional Hardening

**File Type Validation**:

```javascript
// storage.rules
match /users/{userId}/{allPaths=**} {
  allow write: if request.auth != null 
    && request.auth.uid == userId
    && request.resource.size < 10 * 1024 * 1024 // 10MB limit
    && request.resource.contentType.matches('image/.*|application/pdf|audio/.*');
}
```

### 5. Network Security

#### CORS Configuration
- ✅ Production origins configured
- ✅ Development localhost allowed

#### Additional Security

**Add Security Headers**:

```javascript
// backend/server.js
app.use((req, res, next) => {
  res.setHeader('X-Content-Type-Options', 'nosniff');
  res.setHeader('X-Frame-Options', 'DENY');
  res.setHeader('X-XSS-Protection', '1; mode=block');
  res.setHeader('Strict-Transport-Security', 'max-age=31536000; includeSubDomains');
  next();
});
```

### 6. Dependency Security

**Automated Scanning**:

```bash
# Check for vulnerabilities
npm audit

# Fix automatically
npm audit fix

# Check in CI/CD
npm audit --audit-level=moderate
```

**Schedule**: Weekly automated scan

---

## Monitoring & Alerting

### 1. Application Monitoring

#### Firebase Performance Monitoring

**Setup**:

```dart
// lib/main.dart
import 'package:firebase_performance/firebase_performance.dart';

void main() {
  FirebasePerformance.instance.setPerformanceCollectionEnabled(true);
  runApp(MyApp());
}
```

**Track Custom Traces**:

```dart
final trace = FirebasePerformance.instance.newTrace('reflection_creation');
await trace.start();
// ... operation ...
await trace.stop();
```

#### Google Cloud Monitoring

**Key Metrics to Monitor**:

1. **API Response Times**
   - P50, P95, P99 latencies
   - Alert if P95 > 2s

2. **Error Rates**
   - 4xx/5xx error rates
   - Alert if error rate > 1%

3. **Request Volume**
   - Requests per minute
   - Alert if sudden spike/drop

4. **OpenAI API Usage**
   - Tokens per day
   - Cost per day
   - Alert if cost > $100/day

### 2. Alerting Setup

#### Cloud Monitoring Alerts

**Create Alert Policy**:

```bash
# High error rate alert
gcloud alpha monitoring policies create \
  --notification-channels=CHANNEL_ID \
  --display-name="High API Error Rate" \
  --condition-display-name="Error rate > 1%" \
  --condition-threshold-value=1 \
  --condition-threshold-duration=300s
```

**Key Alerts**:

| Alert | Threshold | Action |
|-------|-----------|--------|
| Error Rate | > 1% for 5 min | Page on-call |
| Response Time | P95 > 2s for 10 min | Email + Slack |
| OpenAI Cost | > $100/day | Email |
| Firestore Reads | > 1M/day | Email |
| Storage Usage | > 80% | Email |
| Backend Down | No health checks | Page on-call |

### 3. Logging Strategy

#### Structured Logging

**Backend Logging**:

```javascript
// backend/server.js
import winston from 'winston';

const logger = winston.createLogger({
  level: process.env.LOG_LEVEL || 'info',
  format: winston.format.json(),
  defaultMeta: { service: 'metanoia-backend' },
  transports: [
    new winston.transports.File({ filename: 'error.log', level: 'error' }),
    new winston.transports.File({ filename: 'combined.log' }),
  ],
});

if (process.env.NODE_ENV !== 'production') {
  logger.add(new winston.transports.Console({
    format: winston.format.simple()
  }));
}
```

**Log Levels**:
- `error`: Errors requiring attention
- `warn`: Warnings (e.g., rate limit approaching)
- `info`: Important events (API calls, auth events)
- `debug`: Detailed debugging info

#### Log Aggregation

**Cloud Logging** (Firebase Functions):
- ✅ Automatic logging
- ✅ Structured logs
- ✅ Searchable

**Backend Logs** (if deployed separately):
- Use Cloud Logging agent
- Or send to external service (Datadog, LogRocket)

### 4. Health Checks

#### Backend Health Endpoint

**Current**: `/api/health`

**Enhanced Health Check**:

```javascript
app.get('/api/health', async (req, res) => {
  const health = {
    status: 'ok',
    timestamp: new Date().toISOString(),
    version: process.env.APP_VERSION || '1.0.0',
    checks: {
      firebase: admin.apps.length > 0,
      openai: !!process.env.OPENAI_API_KEY,
      database: await checkFirestore(),
      storage: await checkStorage(),
    }
  };
  
  const isHealthy = Object.values(health.checks).every(v => v === true);
  res.status(isHealthy ? 200 : 503).json(health);
});

async function checkFirestore() {
  try {
    await admin.firestore().collection('_health').limit(1).get();
    return true;
  } catch {
    return false;
  }
}
```

#### Monitoring Health Checks

**Uptime Monitoring**:
- Use Google Cloud Uptime Checks
- Check every 1 minute
- Alert if 3 consecutive failures

```bash
gcloud monitoring uptime-checks create health-check \
  --display-name="Backend Health" \
  --http-check-path="/api/health" \
  --http-check-port=443 \
  --period=60s
```

---

## Deployment Procedures

### 1. Pre-Deployment Checklist

```markdown
- [ ] All tests passing
- [ ] Security audit completed
- [ ] Dependencies updated and audited
- [ ] Environment variables set
- [ ] Database migrations tested
- [ ] Backup taken
- [ ] Rollback plan ready
- [ ] Monitoring alerts configured
- [ ] Documentation updated
```

### 2. Deployment Steps

#### Firebase Functions

```bash
# 1. Test locally
cd functions
npm test

# 2. Build
npm run build

# 3. Set secrets (if new)
firebase functions:secrets:set OPENAI_API_KEY

# 4. Deploy
firebase deploy --only functions

# 5. Verify
firebase functions:log --only extractReflectionFromDocument
```

#### Backend Server (if separate)

```bash
# 1. Build Docker image
docker build -t metanoia-backend:latest .

# 2. Test locally
docker run -p 3001:3001 metanoia-backend:latest

# 3. Push to registry
docker push gcr.io/mindclon-dev/metanoia-backend:latest

# 4. Deploy to Cloud Run
gcloud run deploy metanoia-backend \
  --image gcr.io/mindclon-dev/metanoia-backend:latest \
  --region europe-west2 \
  --platform managed \
  --allow-unauthenticated
```

### 3. Database Migrations

**Firestore Migrations**:

```javascript
// scripts/migrate-firestore.js
const admin = require('firebase-admin');
admin.initializeApp();

async function migrate() {
  const db = admin.firestore();
  const batch = db.batch();
  
  // Example: Add new field to all profiles
  const profiles = await db.collection('profiles').get();
  profiles.forEach(doc => {
    batch.update(doc.ref, { newField: 'defaultValue' });
  });
  
  await batch.commit();
  console.log('Migration completed');
}
```

**Run Migration**:

```bash
node scripts/migrate-firestore.js
```

### 4. Rollback Procedure

#### Firebase Functions

```bash
# List previous deployments
firebase functions:list

# Rollback to previous version
firebase functions:rollback FUNCTION_NAME VERSION_ID
```

#### Backend Server

```bash
# Rollback Cloud Run to previous revision
gcloud run services update-traffic metanoia-backend \
  --to-revisions=REVISION_NAME=100 \
  --region europe-west2
```

### 5. Blue-Green Deployment

**Strategy**: Deploy new version alongside old, switch traffic gradually

```bash
# Deploy new version (green)
firebase deploy --only functions:newVersion

# Route 10% traffic to new version
# Monitor for issues
# Gradually increase to 100%
```

---

## Health Checks & Status

### 1. Status Dashboard

**Create Status Page**:

```javascript
// backend/server.js
app.get('/api/status', async (req, res) => {
  const status = {
    service: 'Metanoia Backend',
    version: process.env.APP_VERSION || '1.0.0',
    uptime: process.uptime(),
    timestamp: new Date().toISOString(),
    environment: process.env.NODE_ENV,
    services: {
      firebase: {
        status: admin.apps.length > 0 ? 'operational' : 'degraded',
        latency: await measureLatency(() => admin.firestore().collection('_health').limit(1).get())
      },
      openai: {
        status: process.env.OPENAI_API_KEY ? 'operational' : 'degraded',
      },
      storage: {
        status: 'operational',
        usage: await getStorageUsage()
      }
    },
    metrics: {
      requestsLastHour: await getRequestCount('1h'),
      errorsLastHour: await getErrorCount('1h'),
      avgResponseTime: await getAvgResponseTime('1h')
    }
  };
  
  res.json(status);
});
```

### 2. Public Status Page

**Use Statuspage.io or create custom**:

- Service status
- Incident history
- Maintenance windows
- API status

---

## Cost Management

### 1. Cost Monitoring

#### Firebase Costs

**Key Metrics**:
- Firestore reads/writes
- Storage usage
- Functions invocations
- Bandwidth

**Set Budget Alerts**:

```bash
gcloud billing budgets create \
  --billing-account=BILLING_ACCOUNT_ID \
  --display-name="Firebase Monthly Budget" \
  --budget-amount=500USD \
  --threshold-rule=percent=50 \
  --threshold-rule=percent=90 \
  --threshold-rule=percent=100
```

#### OpenAI Costs

**Monitor Usage**:

```javascript
// Track OpenAI usage
const usageTracker = {
  dailyTokens: 0,
  dailyCost: 0,
  resetDaily: () => {
    usageTracker.dailyTokens = 0;
    usageTracker.dailyCost = 0;
  }
};

// After each OpenAI call
usageTracker.dailyTokens += completion.usage.total_tokens;
usageTracker.dailyCost += calculateCost(completion.usage);

// Log daily
console.log(`OpenAI Usage: ${usageTracker.dailyTokens} tokens, $${usageTracker.dailyCost.toFixed(2)}`);
```

**Cost Optimization**:
- Use GPT-3.5-turbo for simple tasks
- Cache common responses
- Limit max_tokens
- Use streaming for long responses

### 2. Cost Optimization Strategies

1. **Firestore**:
   - Use composite indexes efficiently
   - Batch operations
   - Cache frequently accessed data

2. **Storage**:
   - Compress images
   - Delete old files
   - Use lifecycle policies

3. **Functions**:
   - Optimize cold starts
   - Use appropriate memory allocation
   - Minimize execution time

---

## Scaling Strategy

### 1. Firestore Scaling

**Current Limits**:
- 1 write per document per second
- 10,000 reads per second (per database)

**Scaling Approaches**:
- Shard high-traffic collections
- Use batch operations
- Implement caching layer

### 2. Functions Scaling

**Auto-scaling**:
- ✅ Firebase Functions auto-scale
- Configure concurrency limits
- Set max instances

```javascript
export const myFunction = functions
  .runWith({
    maxInstances: 100,
    minInstances: 1, // Keep warm
  })
  .https.onCall(async (data, context) => {
    // ...
  });
```

### 3. Backend Server Scaling

**If using separate server**:
- Use Cloud Run (auto-scales)
- Or Kubernetes (manual scaling)
- Load balancer for multiple instances

---

## Disaster Recovery

### 1. Recovery Time Objectives (RTO)

| Component | RTO | RPO |
|-----------|-----|-----|
| Firestore | 1 hour | 24 hours |
| Storage | 2 hours | 24 hours |
| Functions | 15 minutes | 0 (code in Git) |
| Backend | 30 minutes | 0 (code in Git) |

### 2. Disaster Scenarios

#### Scenario 1: Firestore Data Loss

**Recovery Steps**:
1. Identify last good backup
2. Restore from backup
3. Verify data integrity
4. Notify users if data loss occurred

#### Scenario 2: Storage Corruption

**Recovery Steps**:
1. Restore from backup
2. Verify file integrity
3. Re-upload missing files if needed

#### Scenario 3: API Key Compromise

**Recovery Steps**:
1. Rotate API key immediately
2. Review access logs
3. Revoke compromised key
4. Update all services
5. Monitor for unauthorized usage

#### Scenario 4: DDoS Attack

**Recovery Steps**:
1. Enable Cloud Armor (DDoS protection)
2. Rate limiting (already implemented)
3. Block malicious IPs
4. Scale up resources if needed

### 3. Incident Response Plan

**Incident Severity Levels**:

1. **Critical** (P1): Service down, data loss
   - Response: Immediate
   - Escalation: On-call engineer

2. **High** (P2): Major feature broken
   - Response: Within 1 hour
   - Escalation: Team lead

3. **Medium** (P3): Minor feature broken
   - Response: Within 4 hours
   - Escalation: Product owner

4. **Low** (P4): Cosmetic issue
   - Response: Next business day

**Incident Response Process**:

1. Detect (monitoring alerts)
2. Assess (severity, impact)
3. Contain (mitigate impact)
4. Resolve (fix root cause)
5. Post-mortem (document, prevent)

---

## Maintenance Procedures

### 1. Regular Maintenance Tasks

#### Daily
- [ ] Check monitoring alerts
- [ ] Review error logs
- [ ] Monitor costs

#### Weekly
- [ ] Review security logs
- [ ] Check backup status
- [ ] Update dependencies
- [ ] Review performance metrics

#### Monthly
- [ ] Security audit
- [ ] Backup restoration test
- [ ] Cost optimization review
- [ ] Dependency updates
- [ ] Documentation updates

#### Quarterly
- [ ] API key rotation
- [ ] Disaster recovery drill
- [ ] Capacity planning review
- [ ] Security penetration test

### 2. Dependency Updates

**Automated Updates**:

```bash
# Check for updates
npm outdated

# Update dependencies
npm update

# Update major versions (careful!)
npm install package@latest

# Test after updates
npm test
```

**Schedule**: Weekly automated checks, monthly updates

### 3. Database Maintenance

**Firestore Indexes**:
- Monitor index usage
- Remove unused indexes
- Optimize composite indexes

**Storage Cleanup**:
- Delete old files (lifecycle policy)
- Compress images
- Archive old data

---

## Performance Optimization

### 1. Backend Optimization

**Caching**:
- Cache OpenAI responses (if appropriate)
- Cache frequently accessed Firestore data
- Use Redis for session data (if needed)

**Database Queries**:
- Use indexes efficiently
- Limit query results
- Paginate large datasets

**API Optimization**:
- Batch requests
- Use streaming for large responses
- Compress responses (gzip)

### 2. Monitoring Performance

**Key Metrics**:
- Response time (P50, P95, P99)
- Throughput (requests/second)
- Error rate
- Resource utilization

**Tools**:
- Firebase Performance Monitoring
- Google Cloud Monitoring
- Custom dashboards

---

## Documentation & Runbooks

### 1. Runbooks

Create runbooks for common operations:

- `runbooks/deploy.md` - Deployment procedure
- `runbooks/rollback.md` - Rollback procedure
- `runbooks/backup-restore.md` - Backup/restore
- `runbooks/incident-response.md` - Incident handling
- `runbooks/api-key-rotation.md` - Key rotation

### 2. Architecture Documentation

- System architecture diagram
- Data flow diagrams
- API documentation
- Database schema

### 3. On-Call Guide

**Quick Reference**:
- How to check service status
- How to view logs
- How to rollback
- Who to contact

---

## Implementation Priority

### Phase 1: Critical (Week 1)
1. ✅ Security fixes (completed)
2. Set up automated backups
3. Configure monitoring alerts
4. Health check enhancements

### Phase 2: Important (Week 2-3)
1. Rate limiting
2. Logging improvements
3. Cost monitoring
4. Deployment automation

### Phase 3: Nice to Have (Month 2)
1. Performance optimization
2. Advanced monitoring
3. Disaster recovery drills
4. Documentation completion

---

## Tools & Services

### Recommended Tools

1. **Monitoring**: Google Cloud Monitoring, Firebase Performance
2. **Logging**: Cloud Logging, Winston
3. **Backup**: Cloud Storage, gsutil
4. **Alerting**: Cloud Monitoring, PagerDuty
5. **CI/CD**: GitHub Actions, Cloud Build
6. **Cost Management**: Cloud Billing, Cost Explorer

---

## Next Steps

1. **Immediate** (This Week):
   - [ ] Set up automated Firestore backups
   - [ ] Configure monitoring alerts
   - [ ] Add rate limiting
   - [ ] Enhance health checks

2. **Short Term** (This Month):
   - [ ] Complete logging setup
   - [ ] Set up cost monitoring
   - [ ] Create runbooks
   - [ ] Test backup restoration

3. **Long Term** (Next Quarter):
   - [ ] Performance optimization
   - [ ] Disaster recovery drills
   - [ ] Security audit
   - [ ] Documentation completion

---

**This plan provides a comprehensive foundation for managing a stable, secure, and scalable backend infrastructure.**
