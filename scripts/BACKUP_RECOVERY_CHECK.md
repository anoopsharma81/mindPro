# Backup & Recovery Status Check

**Date**: 2026-01-04  
**Status**: Scripts exist, but not configured

---

## ✅ What Exists

### Backup Scripts
- ✅ `backup-firestore.sh` - Firestore backup script
- ✅ `backup-storage.sh` - Storage backup script
- ✅ `restore-firestore.sh` - Firestore restore script
- ✅ `test-restore.sh` - Test restore to staging

### Script Features
- ✅ Daily backup capability
- ✅ Automatic cleanup (keeps 30 days)
- ✅ Backup verification
- ✅ Restore with confirmation

---

## ❌ What's Missing

### 1. Google Cloud Configuration
- ❌ `gcloud` not configured
- ❌ Project ID not set
- ❌ Authentication not verified

### 2. Backup Infrastructure
- ❌ Backup bucket not created (`gs://mindclon-dev-backups`)
- ❌ No scheduled backups
- ❌ No backup verification tests

### 3. Recovery Testing
- ❌ Restore procedure not tested
- ❌ No disaster recovery plan documented
- ❌ No backup retention policy verified

---

## 🚀 Setup Required

### Step 1: Configure Google Cloud

```bash
# 1. Install Google Cloud SDK (if not installed)
# macOS:
brew install google-cloud-sdk

# 2. Authenticate
gcloud auth login

# 3. Set project
gcloud config set project metanoia-a3035

# 4. Verify
gcloud config get-value project
```

### Step 2: Create Backup Bucket

```bash
# Create backup bucket
gsutil mb -p metanoia-a3035 gs://metanoia-a3035-backups

# Set lifecycle policy (optional - keep 30 days)
gsutil lifecycle set lifecycle.json gs://metanoia-a3035-backups

# Verify
gsutil ls gs://metanoia-a3035-backups
```

### Step 3: Update Scripts

Update scripts with correct project ID:

```bash
# Edit backup-firestore.sh
PROJECT_ID="${FIREBASE_PROJECT_ID:-metanoia-a3035}"
BACKUP_BUCKET="${BACKUP_BUCKET:-gs://metanoia-a3035-backups/firestore}"

# Edit backup-storage.sh
PROJECT_ID="${FIREBASE_PROJECT_ID:-metanoia-a3035}"
SOURCE_BUCKET="${SOURCE_BUCKET:-metanoia-a3035.appspot.com}"
BACKUP_BUCKET="${BACKUP_BUCKET:-gs://metanoia-a3035-backups/storage}"
```

### Step 4: Test Manual Backup

```bash
# Test Firestore backup
cd scripts
chmod +x backup-firestore.sh
./backup-firestore.sh

# Test Storage backup
chmod +x backup-storage.sh
./backup-storage.sh

# Verify backups
gsutil ls gs://metanoia-a3035-backups/firestore/
gsutil ls gs://metanoia-a3035-backups/storage/
```

### Step 5: Schedule Automated Backups

**Option A: Cloud Scheduler (Recommended)**

```bash
# Create Cloud Function to trigger backup (or use Cloud Run)
# Then schedule:
gcloud scheduler jobs create http firestore-backup-daily \
  --schedule="0 2 * * *" \
  --uri="https://YOUR_REGION-YOUR_PROJECT.cloudfunctions.net/triggerBackup" \
  --http-method=POST \
  --time-zone="UTC" \
  --project=metanoia-a3035
```

**Option B: Cron (Local/Server)**

```bash
# Add to crontab
crontab -e

# Daily backups at 2 AM
0 2 * * * /path/to/scripts/backup-firestore.sh >> /var/log/firestore-backup.log 2>&1
0 3 * * * /path/to/scripts/backup-storage.sh >> /var/log/storage-backup.log 2>&1
```

---

## 🧪 Test Restore Procedure

### 1. Test Restore to Staging

```bash
# Use test-restore.sh script
./scripts/test-restore.sh firestore-20260104 staging-project-id
```

### 2. Verify Restored Data

```bash
# Check Firestore console
# Verify collections exist
# Check sample documents
```

### 3. Document Restore Time

- Note how long restore takes
- Document any issues
- Update restore procedure

---

## 📊 Backup Status Check Script

Create a script to check backup status:

```bash
#!/bin/bash
# backup-status.sh - Check backup status

PROJECT_ID="${FIREBASE_PROJECT_ID:-metanoia-a3035}"
BACKUP_BUCKET="${BACKUP_BUCKET:-gs://metanoia-a3035-backups}"

echo "📊 Backup Status Check"
echo "===================="
echo ""

# Check if bucket exists
if gsutil ls ${BACKUP_BUCKET} > /dev/null 2>&1; then
  echo "✅ Backup bucket exists: ${BACKUP_BUCKET}"
else
  echo "❌ Backup bucket missing: ${BACKUP_BUCKET}"
  exit 1
fi

# Check Firestore backups
echo ""
echo "📦 Firestore Backups:"
FIRESTORE_BACKUPS=$(gsutil ls ${BACKUP_BUCKET}/firestore/ 2>/dev/null | wc -l)
if [ "$FIRESTORE_BACKUPS" -gt 0 ]; then
  echo "✅ Found ${FIRESTORE_BACKUPS} Firestore backups"
  echo "Latest:"
  gsutil ls ${BACKUP_BUCKET}/firestore/ | tail -1
else
  echo "❌ No Firestore backups found"
fi

# Check Storage backups
echo ""
echo "📦 Storage Backups:"
STORAGE_BACKUPS=$(gsutil ls ${BACKUP_BUCKET}/storage/ 2>/dev/null | wc -l)
if [ "$STORAGE_BACKUPS" -gt 0 ]; then
  echo "✅ Found ${STORAGE_BACKUPS} Storage backups"
  echo "Latest:"
  gsutil ls ${BACKUP_BUCKET}/storage/ | tail -1
else
  echo "❌ No Storage backups found"
fi

# Check last backup date
echo ""
echo "📅 Last Backup:"
LATEST_FIRESTORE=$(gsutil ls ${BACKUP_BUCKET}/firestore/ 2>/dev/null | tail -1 | grep -o 'firestore-[0-9]*' | head -1)
if [ -n "$LATEST_FIRESTORE" ]; then
  BACKUP_DATE=$(echo $LATEST_FIRESTORE | grep -o '[0-9]*')
  TODAY=$(date +%Y%m%d)
  DAYS_AGO=$(( ($(date -j -f "%Y%m%d" "$TODAY" +%s) - $(date -j -f "%Y%m%d" "$BACKUP_DATE" +%s)) / 86400 ))
  if [ "$DAYS_AGO" -eq 0 ]; then
    echo "✅ Latest Firestore backup: Today"
  elif [ "$DAYS_AGO" -le 1 ]; then
    echo "✅ Latest Firestore backup: ${DAYS_AGO} day ago"
  else
    echo "⚠️  Latest Firestore backup: ${DAYS_AGO} days ago"
  fi
fi
```

---

## 📋 Backup Checklist

### Initial Setup
- [ ] Google Cloud SDK installed
- [ ] `gcloud auth login` completed
- [ ] Project ID set: `gcloud config set project metanoia-a3035`
- [ ] Backup bucket created
- [ ] Scripts updated with correct project ID
- [ ] Scripts tested manually

### Automated Backups
- [ ] Cloud Scheduler job created (or cron configured)
- [ ] Backup runs successfully
- [ ] Backup verification working
- [ ] Old backups cleaned up (30-day retention)

### Recovery Testing
- [ ] Restore procedure tested
- [ ] Restore time documented
- [ ] Disaster recovery plan written
- [ ] Team trained on restore procedure

### Monitoring
- [ ] Backup failure alerts configured
- [ ] Backup status dashboard created
- [ ] Regular backup verification scheduled

---

## 🚨 Disaster Recovery Plan

### Scenario 1: Firestore Data Loss

1. **Identify Issue**
   - Check Firestore console
   - Verify data is actually missing
   - Check recent changes/operations

2. **Stop Writes** (if possible)
   - Temporarily disable app writes
   - Or use Firestore rules to block writes

3. **Restore from Backup**
   ```bash
   # List available backups
   gsutil ls gs://metanoia-a3035-backups/firestore/
   
   # Restore latest backup
   ./scripts/restore-firestore.sh firestore-YYYYMMDD
   ```

4. **Verify Restore**
   - Check Firestore console
   - Verify critical collections
   - Test app functionality

5. **Resume Operations**
   - Re-enable writes
   - Monitor for issues

### Scenario 2: Storage Data Loss

1. **Identify Missing Files**
   - Check Storage console
   - Identify affected users/files

2. **Restore from Backup**
   ```bash
   # Restore specific date
   gsutil -m rsync -r gs://metanoia-a3035-backups/storage/storage-YYYYMMDD gs://metanoia-a3035.appspot.com
   ```

3. **Verify Restore**
   - Check file counts
   - Test file access
   - Verify permissions

---

## 📝 Next Steps

1. **Configure Google Cloud** (15 min)
   - Install SDK, authenticate, set project

2. **Create Backup Bucket** (5 min)
   - Create bucket, set permissions

3. **Test Manual Backup** (10 min)
   - Run backup scripts, verify

4. **Schedule Automated Backups** (15 min)
   - Set up Cloud Scheduler or cron

5. **Test Restore** (30 min)
   - Test restore procedure, document

**Total Time**: ~1.5 hours to fully set up backup & recovery

---

**Start with Step 1: Configure Google Cloud SDK** 🚀
