#!/bin/bash
# Configure CORS for Firebase Storage
# Run this after authenticating with gcloud

export PATH=/opt/homebrew/share/google-cloud-sdk/bin:"$PATH"

echo "🔧 Configuring CORS for Firebase Storage..."
echo ""

# Create CORS config
cat > cors-config.json << 'EOF'
[{"origin": ["*"],"method": ["GET", "HEAD", "OPTIONS"],"responseHeader": ["Content-Type", "Authorization"],"maxAgeSeconds": 3600}]
EOF

echo "📝 CORS configuration:"
cat cors-config.json
echo ""

# Apply CORS configuration
echo "🚀 Applying CORS configuration to gs://mindclon-dev.firebasestorage.app..."
gsutil cors set cors-config.json gs://mindclon-dev.firebasestorage.app

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ CORS configuration applied successfully!"
    echo ""
    echo "📋 Verifying configuration..."
    gsutil cors get gs://mindclon-dev.firebasestorage.app
    echo ""
    echo "🧹 Cleaning up..."
    rm cors-config.json
    echo "✅ Done!"
else
    echo ""
    echo "❌ Failed to apply CORS configuration"
    echo ""
    echo "Make sure you're authenticated:"
    echo "  gcloud auth login"
    echo ""
    rm cors-config.json
    exit 1
fi
