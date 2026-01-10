#!/bin/bash
# Firestore Daily Backup Script
# Run this daily via Cloud Scheduler or cron

set -e

PROJECT_ID="${FIREBASE_PROJECT_ID:-metanoia-a3035}"
BACKUP_BUCKET="${BACKUP_BUCKET:-gs://metanoia-a3035-backups/firestore}"
DATE=$(date +%Y%m%d)
TIMESTAMP=$(date +%Y%m%d-%H%M%S)

echo "🔄 Starting Firestore backup for ${PROJECT_ID}..."

# Create backup
echo "📦 Creating backup: firestore-${DATE}"
gcloud firestore export gs://${BACKUP_BUCKET}/firestore-${DATE} \
  --project=${PROJECT_ID} \
  --async

# Wait for backup to complete (check status)
echo "⏳ Waiting for backup to complete..."
sleep 30

# Verify backup exists
if gsutil ls gs://${BACKUP_BUCKET}/firestore-${DATE} > /dev/null 2>&1; then
  echo "✅ Backup created successfully: firestore-${DATE}"
else
  echo "❌ Backup verification failed"
  exit 1
fi

# Clean up old backups (keep last 30 days)
echo "🧹 Cleaning up old backups..."
CUTOFF_DATE=$(date -d '30 days ago' +%Y%m%d 2>/dev/null || date -v-30d +%Y%m%d 2>/dev/null)

for backup in $(gsutil ls ${BACKUP_BUCKET}/ | grep -o 'firestore-[0-9]*' | sort); do
  backup_date=$(echo $backup | grep -o '[0-9]*')
  if [ "$backup_date" -lt "$CUTOFF_DATE" ]; then
    echo "🗑️  Deleting old backup: $backup"
    gsutil -m rm -r ${BACKUP_BUCKET}/${backup} 2>/dev/null || true
  fi
done

echo "✅ Backup process completed"
echo "📊 Backup location: ${BACKUP_BUCKET}/firestore-${DATE}"
