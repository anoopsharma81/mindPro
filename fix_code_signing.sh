#!/bin/bash

# Fix Code Signing Error 0xe8008001
# This script helps fix iOS code signing issues

echo "🔧 Fixing Code Signing Configuration..."
echo ""

# Navigate to project directory
cd "$(dirname "$0")"

# Clean build artifacts
echo "1. Cleaning build artifacts..."
flutter clean > /dev/null 2>&1
rm -rf ios/Pods ios/Podfile.lock
rm -rf build/ios

# Reinstall pods
echo "2. Reinstalling CocoaPods..."
cd ios
pod install > /dev/null 2>&1
cd ..

echo ""
echo "✅ Cleanup complete!"
echo ""
echo "📋 Next Steps:"
echo ""
echo "1. Xcode should now be open"
echo "2. In Xcode:"
echo "   - Click 'Runner' in left sidebar"
echo "   - Select 'Runner' target"
echo "   - Go to 'Signing & Capabilities' tab"
echo "   - Uncheck 'Automatically manage signing'"
echo "   - Re-check 'Automatically manage signing'"
echo "   - Select your Team from dropdown"
echo "   - Wait for Xcode to create provisioning profile"
echo ""
echo "3. On your iPhone:"
echo "   - Settings → General → VPN & Device Management"
echo "   - Find your developer profile"
echo "   - Tap 'Trust [Your Name]'"
echo ""
echo "4. In Xcode:"
echo "   - Select your iPhone from device dropdown"
echo "   - Click Run (▶️)"
echo ""
echo "🎯 This should fix the code signing error!"







