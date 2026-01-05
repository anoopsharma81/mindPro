#!/bin/bash
# Storage Daily Backup Script
# Run this daily via Cloud Scheduler or cron

set -e

PROJECT_ID="${FIREBASE_PROJECT_ID:-metanoia-a3035}"
SOURCE_BUCKET="${SOURCE_BUCKET:-metanoia-a3035.appspot.com}"
BACKUP_BUCKET="${BACKUP_BUCKET:-gs://metanoia-a3035-backups/storage}"
DATE=$(date +%Y%m%d)

echo "🔄 Starting Storage backup for ${PROJECT_ID}..."

# Sync to backup bucket
echo "📦 Creating backup: storage-${DATE}"
gsutil -m rsync -r gs://${SOURCE_BUCKET} gs://${BACKUP_BUCKET}/storage-${DATE}

# Verify backup
if gsutil ls gs://${BACKUP_BUCKET}/storage-${DATE} > /dev/null 2>&1; then
  echo "✅ Backup created successfully: storage-${DATE}"
else
  echo "❌ Backup verification failed"
  exit 1
fi

# Clean up old backups (keep last 30 days)
echo "🧹 Cleaning up old backups..."
CUTOFF_DATE=$(date -d '30 days ago' +%Y%m%d 2>/dev/null || date -v-30d +%Y%m%d 2>/dev/null)

for backup in $(gsutil ls ${BACKUP_BUCKET}/ | grep -o 'storage-[0-9]*' | sort); do
  backup_date=$(echo $backup | grep -o '[0-9]*')
  if [ "$backup_date" -lt "$CUTOFF_DATE" ]; then
    echo "🗑️  Deleting old backup: $backup"
    gsutil -m rm -r ${BACKUP_BUCKET}/${backup} 2>/dev/null || true
  fi
done

echo "✅ Backup process completed"
echo "📊 Backup location: ${BACKUP_BUCKET}/storage-${DATE}"
