#!/bin/bash

# Deploy Flutter Web App to Firebase Hosting
# Usage: ./deploy_web.sh

set -e  # Exit on error

echo "🚀 Starting deployment process..."
echo ""

# Step 1: Build Flutter web app
echo "📦 Building Flutter web app (release mode)..."
flutter build web --release

if [ ! -d "build/web" ]; then
    echo "❌ Error: build/web directory not found!"
    echo "Build may have failed. Check for errors above."
    exit 1
fi

echo "✅ Build complete!"
echo ""

# Step 2: Check Firebase CLI
if ! command -v firebase &> /dev/null; then
    echo "❌ Firebase CLI not found!"
    echo "Install it with: npm install -g firebase-tools"
    exit 1
fi

# Step 3: Check if logged in
if ! firebase projects:list &> /dev/null; then
    echo "⚠️  Not logged in to Firebase"
    echo "Logging in..."
    firebase login
fi

# Step 4: Set Firebase project
echo "🔧 Setting Firebase project to metanoia-a3035..."
firebase use metanoia-a3035

# Step 5: Deploy
echo "🚀 Deploying to Firebase Hosting..."
firebase deploy --only hosting

echo ""
echo "✅ Deployment complete!"
echo ""
echo "🌐 Your app is live at:"
echo "   https://metanoia-a3035.web.app"
echo "   https://metanoia-a3035.firebaseapp.com"
echo ""
echo "📧 Don't forget to update email verification URL in Firebase Console:"
echo "   https://console.firebase.google.com/project/metanoia-a3035/authentication/emails"
echo "   Set Action URL to: https://metanoia-a3035.web.app/email-verification"
echo ""
