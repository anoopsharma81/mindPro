#!/bin/bash
# Firestore Restore Script
# Usage: ./restore-firestore.sh <backup-name> [project-id]

set -e

BACKUP_NAME="${1}"
PROJECT_ID="${2:-${FIREBASE_PROJECT_ID:-metanoia-a3035}}"
BACKUP_BUCKET="${BACKUP_BUCKET:-gs://metanoia-a3035-backups/firestore}"

if [ -z "$BACKUP_NAME" ]; then
  echo "❌ Error: Backup name required"
  echo "Usage: $0 <backup-name> [project-id]"
  echo ""
  echo "Available backups:"
  gsutil ls ${BACKUP_BUCKET}/ | grep -o 'firestore-[0-9]*' | sort -r | head -10
  exit 1
fi

BACKUP_PATH="${BACKUP_BUCKET}/${BACKUP_NAME}"

# Verify backup exists
if ! gsutil ls ${BACKUP_PATH} > /dev/null 2>&1; then
  echo "❌ Error: Backup not found: ${BACKUP_PATH}"
  echo "Available backups:"
  gsutil ls ${BACKUP_BUCKET}/ | grep -o 'firestore-[0-9]*' | sort -r
  exit 1
fi

echo "⚠️  WARNING: This will restore Firestore data from backup: ${BACKUP_NAME}"
echo "Project: ${PROJECT_ID}"
echo "Backup: ${BACKUP_PATH}"
echo ""
read -p "Are you sure you want to continue? (yes/no): " CONFIRM

if [ "$CONFIRM" != "yes" ]; then
  echo "❌ Restore cancelled"
  exit 0
fi

echo "🔄 Restoring Firestore from backup..."
gcloud firestore import ${BACKUP_PATH} \
  --project=${PROJECT_ID}

echo "✅ Restore completed successfully"
echo "📊 Verify data in Firebase Console: https://console.firebase.google.com/project/${PROJECT_ID}/firestore"
