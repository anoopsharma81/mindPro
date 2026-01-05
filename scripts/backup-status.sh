#!/bin/bash
# Backup Status Check Script
# Checks backup infrastructure and recent backups

set -e

PROJECT_ID="${FIREBASE_PROJECT_ID:-metanoia-a3035}"
BACKUP_BUCKET="${BACKUP_BUCKET:-gs://metanoia-a3035-backups}"

echo "📊 Backup Status Check"
echo "===================="
echo "Project: ${PROJECT_ID}"
echo "Backup Bucket: ${BACKUP_BUCKET}"
echo ""

# Check gcloud configuration
echo "🔧 Google Cloud Configuration:"
if command -v gcloud &> /dev/null; then
  CURRENT_PROJECT=$(gcloud config get-value project 2>/dev/null || echo "not set")
  if [ "$CURRENT_PROJECT" = "$PROJECT_ID" ]; then
    echo "✅ gcloud configured for project: ${CURRENT_PROJECT}"
  else
    echo "⚠️  gcloud project is: ${CURRENT_PROJECT} (expected: ${PROJECT_ID})"
    echo "   Run: gcloud config set project ${PROJECT_ID}"
  fi
else
  echo "❌ gcloud not installed"
  echo "   Install: brew install google-cloud-sdk"
  exit 1
fi

# Check authentication
echo ""
echo "🔐 Authentication:"
if gcloud auth list --filter=status:ACTIVE --format="value(account)" | grep -q .; then
  ACTIVE_ACCOUNT=$(gcloud auth list --filter=status:ACTIVE --format="value(account)" | head -1)
  echo "✅ Authenticated as: ${ACTIVE_ACCOUNT}"
else
  echo "❌ Not authenticated"
  echo "   Run: gcloud auth login"
  exit 1
fi

# Check if bucket exists
echo ""
echo "🪣 Backup Bucket:"
if gsutil ls ${BACKUP_BUCKET} > /dev/null 2>&1; then
  echo "✅ Backup bucket exists: ${BACKUP_BUCKET}"
else
  echo "❌ Backup bucket missing: ${BACKUP_BUCKET}"
  echo "   Create: gsutil mb -p ${PROJECT_ID} ${BACKUP_BUCKET}"
  exit 1
fi

# Check Firestore backups
echo ""
echo "📦 Firestore Backups:"
FIRESTORE_PATH="${BACKUP_BUCKET}/firestore"
if gsutil ls ${FIRESTORE_PATH} > /dev/null 2>&1; then
  BACKUP_COUNT=$(gsutil ls ${FIRESTORE_PATH}/ 2>/dev/null | grep -c 'firestore-[0-9]' || echo "0")
  if [ "$BACKUP_COUNT" -gt 0 ]; then
    echo "✅ Found ${BACKUP_COUNT} Firestore backup(s)"
    echo "Latest backups:"
    gsutil ls ${FIRESTORE_PATH}/ 2>/dev/null | grep -o 'firestore-[0-9]*' | sort -r | head -5 | while read backup; do
      BACKUP_DATE=$(echo $backup | grep -o '[0-9]*')
      if [ -n "$BACKUP_DATE" ]; then
        # Calculate days ago (macOS compatible)
        TODAY=$(date +%Y%m%d)
        if command -v date &> /dev/null; then
          # Try to calculate days difference
          echo "   - ${backup}"
        else
          echo "   - ${backup}"
        fi
      fi
    done
  else
    echo "⚠️  No Firestore backups found"
    echo "   Run: ./scripts/backup-firestore.sh"
  fi
else
  echo "⚠️  Firestore backup path doesn't exist yet"
  echo "   Run: ./scripts/backup-firestore.sh"
fi

# Check Storage backups
echo ""
echo "📦 Storage Backups:"
STORAGE_PATH="${BACKUP_BUCKET}/storage"
if gsutil ls ${STORAGE_PATH} > /dev/null 2>&1; then
  BACKUP_COUNT=$(gsutil ls ${STORAGE_PATH}/ 2>/dev/null | grep -c 'storage-[0-9]' || echo "0")
  if [ "$BACKUP_COUNT" -gt 0 ]; then
    echo "✅ Found ${BACKUP_COUNT} Storage backup(s)"
    echo "Latest backups:"
    gsutil ls ${STORAGE_PATH}/ 2>/dev/null | grep -o 'storage-[0-9]*' | sort -r | head -5 | while read backup; do
      echo "   - ${backup}"
    done
  else
    echo "⚠️  No Storage backups found"
    echo "   Run: ./scripts/backup-storage.sh"
  fi
else
  echo "⚠️  Storage backup path doesn't exist yet"
  echo "   Run: ./scripts/backup-storage.sh"
fi

# Check scheduled backups
echo ""
echo "⏰ Scheduled Backups:"
if gcloud scheduler jobs list --project=${PROJECT_ID} 2>/dev/null | grep -q "firestore-backup\|storage-backup"; then
  echo "✅ Scheduled backup jobs found:"
  gcloud scheduler jobs list --project=${PROJECT_ID} 2>/dev/null | grep -E "firestore-backup|storage-backup" || true
else
  echo "⚠️  No scheduled backup jobs found"
  echo "   Set up: See BACKUP_RECOVERY_CHECK.md"
fi

echo ""
echo "✅ Status check complete"
echo ""
echo "Next steps:"
echo "1. Run manual backup: ./scripts/backup-firestore.sh"
echo "2. Set up scheduled backups: See BACKUP_RECOVERY_CHECK.md"
echo "3. Test restore: ./scripts/test-restore.sh"
