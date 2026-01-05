# Quick Backup Setup Guide

**Time**: 30 minutes  
**Status**: Step-by-step setup

---

## 🚀 Quick Setup (5 Steps)

### Step 1: Install Google Cloud SDK (5 min)

```bash
# macOS
brew install google-cloud-sdk

# Or download from: https://cloud.google.com/sdk/docs/install
```

### Step 2: Authenticate & Configure (5 min)

```bash
# Login
gcloud auth login

# Set project
gcloud config set project metanoia-a3035

# Verify
gcloud config get-value project
```

### Step 3: Create Backup Bucket (2 min)

```bash
# Create bucket
gsutil mb -p metanoia-a3035 gs://metanoia-a3035-backups

# Verify
gsutil ls gs://metanoia-a3035-backups
```

### Step 4: Test Manual Backup (10 min)

```bash
cd scripts

# Make scripts executable
chmod +x backup-firestore.sh backup-storage.sh

# Test Firestore backup
./backup-firestore.sh

# Test Storage backup
./backup-storage.sh

# Check status
./backup-status.sh
```

### Step 5: Schedule Automated Backups (10 min)

**Option A: Cloud Scheduler (Recommended)**

```bash
# Create Cloud Function or Cloud Run job first
# Then schedule:
gcloud scheduler jobs create http firestore-backup-daily \
  --schedule="0 2 * * *" \
  --uri="https://YOUR_FUNCTION_URL" \
  --http-method=POST \
  --time-zone="UTC" \
  --project=metanoia-a3035
```

**Option B: Cron (Local/Server)**

```bash
# Edit crontab
crontab -e

# Add these lines:
0 2 * * * /path/to/scripts/backup-firestore.sh >> /var/log/firestore-backup.log 2>&1
0 3 * * * /path/to/scripts/backup-storage.sh >> /var/log/storage-backup.log 2>&1
```

---

## ✅ Verification

Run status check:

```bash
./scripts/backup-status.sh
```

Should show:
- ✅ gcloud configured
- ✅ Authenticated
- ✅ Backup bucket exists
- ✅ Backups found (after first run)

---

## 🧪 Test Restore

```bash
# List backups
gsutil ls gs://metanoia-a3035-backups/firestore/

# Test restore (to staging project)
./scripts/test-restore.sh firestore-YYYYMMDD staging-project-id
```

---

## 📋 Checklist

- [ ] Google Cloud SDK installed
- [ ] Authenticated (`gcloud auth login`)
- [ ] Project set (`gcloud config set project metanoia-a3035`)
- [ ] Backup bucket created
- [ ] Manual backup tested
- [ ] Backup status check works
- [ ] Scheduled backups configured
- [ ] Restore procedure tested

---

**Total Time**: ~30 minutes to fully set up! 🚀
