# Backend Management Scripts

This directory contains scripts for managing the backend infrastructure.

## Scripts

### Backup Scripts

- **`backup-firestore.sh`** - Daily Firestore backup
  ```bash
  ./scripts/backup-firestore.sh
  ```

- **`backup-storage.sh`** - Daily Storage backup
  ```bash
  ./scripts/backup-storage.sh
  ```

- **`restore-firestore.sh`** - Restore Firestore from backup
  ```bash
  ./scripts/restore-firestore.sh firestore-20240115
  ```

### Monitoring Scripts

- **`setup-monitoring.sh`** - Initial monitoring setup
  ```bash
  ./scripts/setup-monitoring.sh
  ```

## Environment Variables

Set these in your environment or `.env` file:

```bash
export FIREBASE_PROJECT_ID="mindclon-dev"
export BACKUP_BUCKET="gs://mindclon-dev-backups"
export SOURCE_BUCKET="mindclon-dev.appspot.com"
export NOTIFICATION_EMAIL="your-email@example.com"
```

## Scheduling

### Using Cloud Scheduler (Recommended)

```bash
# Schedule Firestore backup (daily at 2 AM UTC)
gcloud scheduler jobs create http firestore-backup \
  --schedule="0 2 * * *" \
  --uri="https://YOUR_REGION-YOUR_PROJECT.cloudfunctions.net/triggerBackup" \
  --http-method=POST \
  --time-zone="UTC"

# Schedule Storage backup (daily at 3 AM UTC)
gcloud scheduler jobs create http storage-backup \
  --schedule="0 3 * * *" \
  --uri="https://YOUR_REGION-YOUR_PROJECT.cloudfunctions.net/triggerStorageBackup" \
  --http-method=POST \
  --time-zone="UTC"
```

### Using Cron (Local/Server)

```bash
# Add to crontab
crontab -e

# Daily backups at 2 AM
0 2 * * * /path/to/scripts/backup-firestore.sh
0 3 * * * /path/to/scripts/backup-storage.sh
```

## Prerequisites

1. **Google Cloud SDK** installed and authenticated
   ```bash
   gcloud auth login
   gcloud config set project mindclon-dev
   ```

2. **Backup bucket created**
   ```bash
   gsutil mb gs://mindclon-dev-backups
   ```

3. **Permissions**
   - Firestore Admin
   - Storage Admin
   - Monitoring Admin

## Usage Examples

### Manual Backup

```bash
# Backup Firestore
./scripts/backup-firestore.sh

# Backup Storage
./scripts/backup-storage.sh
```

### Restore from Backup

```bash
# List available backups
gsutil ls gs://mindclon-dev-backups/firestore/

# Restore specific backup
./scripts/restore-firestore.sh firestore-20240115
```

### Setup Monitoring

```bash
# One-time setup
export NOTIFICATION_EMAIL="alerts@yourcompany.com"
./scripts/setup-monitoring.sh
```

## Troubleshooting

### Backup Fails

- Check project ID: `gcloud config get-value project`
- Verify bucket exists: `gsutil ls gs://mindclon-dev-backups`
- Check permissions: `gcloud projects get-iam-policy mindclon-dev`

### Restore Fails

- Verify backup exists: `gsutil ls gs://mindclon-dev-backups/firestore/`
- Check project ID matches
- Ensure you have Firestore Admin role

### Monitoring Not Working

- Enable APIs: `gcloud services enable monitoring.googleapis.com`
- Check notification channel: `gcloud alpha monitoring channels list`
- Verify uptime check: `gcloud monitoring uptime-checks list`
