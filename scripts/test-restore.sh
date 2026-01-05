#!/bin/bash
# Test Restore Script
# Restores backup to staging/test environment for verification

set -e

BACKUP_NAME="${1}"
TARGET_PROJECT="${2:-mindclon-test}"
BACKUP_BUCKET="${BACKUP_BUCKET:-gs://mindclon-dev-backups/firestore}"

if [ -z "$BACKUP_NAME" ]; then
  echo "❌ Error: Backup name required"
  echo "Usage: $0 <backup-name> [target-project]"
  exit 1
fi

echo "🧪 Testing restore to ${TARGET_PROJECT}..."
echo "Backup: ${BACKUP_NAME}"
echo ""

read -p "This will restore to ${TARGET_PROJECT}. Continue? (yes/no): " CONFIRM

if [ "$CONFIRM" != "yes" ]; then
  echo "❌ Test cancelled"
  exit 0
fi

BACKUP_PATH="${BACKUP_BUCKET}/${BACKUP_NAME}"

# Verify backup exists
if ! gsutil ls ${BACKUP_PATH} > /dev/null 2>&1; then
  echo "❌ Error: Backup not found: ${BACKUP_PATH}"
  exit 1
fi

echo "🔄 Restoring to test environment..."
gcloud firestore import ${BACKUP_PATH} \
  --project=${TARGET_PROJECT}

echo "✅ Test restore completed"
echo "📊 Verify data: https://console.firebase.google.com/project/${TARGET_PROJECT}/firestore"
echo ""
echo "⚠️  Remember to clean up test data when done!"
