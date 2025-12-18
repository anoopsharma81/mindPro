#!/bin/bash
# Get SHA-1 fingerprint for Android debug keystore

echo "🔍 Getting SHA-1 fingerprint from debug keystore..."
echo ""

if [ -f ~/.android/debug.keystore ]; then
    keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android 2>&1 | grep -E "SHA1|SHA-1" | head -1
    echo ""
    echo "✅ Copy the SHA1 value above and add it to Firebase Console"
    echo "   Link: https://console.firebase.google.com/project/mindclon-dev/settings/general"
else
    echo "❌ Debug keystore not found at ~/.android/debug.keystore"
    echo "   It will be created automatically on first build"
    echo "   Run: flutter build apk --debug"
fi
