#!/bin/bash
# Setup Monitoring and Alerting
# Run this once to set up monitoring infrastructure

set -e

PROJECT_ID="${FIREBASE_PROJECT_ID:-mindclon-dev}"

echo "🔧 Setting up monitoring for ${PROJECT_ID}..."

# Enable required APIs
echo "📡 Enabling APIs..."
gcloud services enable monitoring.googleapis.com --project=${PROJECT_ID}
gcloud services enable logging.googleapis.com --project=${PROJECT_ID}
gcloud services enable cloudbuild.googleapis.com --project=${PROJECT_ID}

# Create notification channel (email)
echo "📧 Creating notification channel..."
NOTIFICATION_EMAIL="${NOTIFICATION_EMAIL:-your-email@example.com}"

CHANNEL_ID=$(gcloud alpha monitoring channels create \
  --display-name="Metanoia Alerts" \
  --type=email \
  --channel-labels=email_address=${NOTIFICATION_EMAIL} \
  --project=${PROJECT_ID} \
  --format="value(name)" | grep -o '[^/]*$')

echo "✅ Notification channel created: ${CHANNEL_ID}"

# Create uptime check for health endpoint
echo "🏥 Creating uptime check..."
gcloud monitoring uptime-checks create health-check \
  --display-name="Backend Health Check" \
  --http-check-path="/api/health" \
  --http-check-port=443 \
  --period=60s \
  --timeout=10s \
  --project=${PROJECT_ID} || echo "⚠️  Uptime check may already exist"

# Create alert policies (examples)
echo "🚨 Creating alert policies..."

# High error rate alert
gcloud alpha monitoring policies create \
  --notification-channels=${CHANNEL_ID} \
  --display-name="High API Error Rate" \
  --condition-display-name="Error rate > 1%" \
  --condition-threshold-value=1 \
  --condition-threshold-duration=300s \
  --project=${PROJECT_ID} || echo "⚠️  Alert policy may already exist"

echo "✅ Monitoring setup completed"
echo "📊 View monitoring: https://console.cloud.google.com/monitoring?project=${PROJECT_ID}"
