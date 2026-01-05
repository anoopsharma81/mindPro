# Backend Management - Quick Start Guide

**Get your backend production-ready in 1 hour**

---

## 🚀 Quick Setup (1 Hour)

### Step 1: Set Up Backups (15 min)

```bash
# 1. Create backup bucket
gsutil mb gs://mindclon-dev-backups

# 2. Test Firestore backup
./scripts/backup-firestore.sh

# 3. Test Storage backup
./scripts/backup-storage.sh

# 4. Schedule daily backups (Cloud Scheduler)
gcloud scheduler jobs create http firestore-backup \
  --schedule="0 2 * * *" \
  --uri="https://YOUR_REGION-YOUR_PROJECT.cloudfunctions.net/triggerBackup" \
  --http-method=POST
```

### Step 2: Add Rate Limiting (10 min)

```bash
cd backend
npm install express-rate-limit
```

Add to `backend/server.js`:

```javascript
import rateLimit from 'express-rate-limit';

const apiLimiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100, // 100 requests per 15 minutes
});

const aiLimiter = rateLimit({
  windowMs: 60 * 60 * 1000, // 1 hour
  max: 20, // 20 AI requests per hour
});

app.use('/api/', apiLimiter);
app.use('/api/reflection/selfplay', aiLimiter);
app.use('/api/extract', aiLimiter);
app.use('/api/learning-loop/generate', aiLimiter);
```

### Step 3: Set Up Monitoring (15 min)

```bash
# Run setup script
export NOTIFICATION_EMAIL="your-email@example.com"
./scripts/setup-monitoring.sh

# Or manually:
gcloud services enable monitoring.googleapis.com
gcloud monitoring uptime-checks create health-check \
  --http-check-path="/api/health" \
  --period=60s
```

### Step 4: Enhance Health Check (10 min)

Update `backend/server.js` health endpoint (see full plan for code).

### Step 5: Set Budget Alerts (10 min)

```bash
gcloud billing budgets create \
  --billing-account=BILLING_ACCOUNT_ID \
  --display-name="Firebase Monthly Budget" \
  --budget-amount=500USD \
  --threshold-rule=percent=50 \
  --threshold-rule=percent=90 \
  --threshold-rule=percent=100
```

---

## ✅ Checklist

### Critical (Do First)
- [ ] Automated backups set up
- [ ] Rate limiting added
- [ ] Monitoring alerts configured
- [ ] Health check enhanced
- [ ] Budget alerts set

### Important (This Week)
- [ ] Logging improved
- [ ] Cost tracking added
- [ ] Deployment automation
- [ ] Rollback procedure tested

### Nice to Have (This Month)
- [ ] Performance optimization
- [ ] Disaster recovery drill
- [ ] Documentation complete

---

## 📊 Monitoring Dashboard

After setup, view:
- **Monitoring**: https://console.cloud.google.com/monitoring
- **Logs**: https://console.cloud.google.com/logs
- **Billing**: https://console.cloud.google.com/billing
- **Firebase**: https://console.firebase.google.com

---

## 🆘 Quick Troubleshooting

### Backup Fails
```bash
# Check permissions
gcloud projects get-iam-policy mindclon-dev

# Verify bucket
gsutil ls gs://mindclon-dev-backups
```

### Monitoring Not Working
```bash
# Enable APIs
gcloud services enable monitoring.googleapis.com
gcloud services enable logging.googleapis.com
```

### High Costs
```bash
# Check usage
gcloud billing accounts list
gcloud billing projects describe mindclon-dev

# Set budget
gcloud billing budgets create --help
```

---

## 📚 Full Documentation

See `BACKEND_MANAGEMENT_PLAN.md` for complete details.

---

**Time to Production-Ready: ~1 hour** ⏱️
