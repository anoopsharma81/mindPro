#!/bin/bash
# Script to configure CORS for Firebase Storage
# This fixes the EncodingError when loading images on Flutter web

echo "🔧 Configuring CORS for Firebase Storage..."
echo ""
echo "This script will configure CORS to allow images to load on Flutter web."
echo ""

# Get the Firebase project ID (you can find this in firebase.json or Firebase Console)
PROJECT_ID="mindclon-dev"  # Update this if your project ID is different
BUCKET_NAME="${PROJECT_ID}.appspot.com"

echo "📦 Bucket name: $BUCKET_NAME"
echo ""

# Create CORS configuration
cat > cors-config.json << EOF
[
  {
    "origin": ["*"],
    "method": ["GET", "HEAD", "OPTIONS"],
    "responseHeader": ["Content-Type", "Authorization"],
    "maxAgeSeconds": 3600
  }
]
EOF

echo "📝 CORS configuration created:"
cat cors-config.json
echo ""

echo "🚀 Applying CORS configuration..."
echo "Note: You need to have gcloud CLI installed and authenticated"
echo ""

# Check if gsutil is available
if ! command -v gsutil &> /dev/null; then
    echo "❌ Error: gsutil is not installed"
    echo ""
    echo "To install gsutil:"
    echo "1. Install Google Cloud SDK: https://cloud.google.com/sdk/docs/install"
    echo "2. Run: gcloud auth login"
    echo "3. Run: gcloud config set project $PROJECT_ID"
    echo ""
    echo "Then run this script again."
    exit 1
fi

# Apply CORS configuration
gsutil cors set cors-config.json gs://$BUCKET_NAME

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ CORS configuration applied successfully!"
    echo ""
    echo "Verify with:"
    echo "  gsutil cors get gs://$BUCKET_NAME"
    echo ""
    echo "🧹 Cleaning up..."
    rm cors-config.json
    echo "✅ Done!"
else
    echo ""
    echo "❌ Failed to apply CORS configuration"
    echo ""
    echo "Common issues:"
    echo "1. Not authenticated: Run 'gcloud auth login'"
    echo "2. Wrong project: Run 'gcloud config set project $PROJECT_ID'"
    echo "3. Insufficient permissions: Contact your Firebase admin"
    echo ""
    rm cors-config.json
    exit 1
fi
