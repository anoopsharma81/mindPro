#!/bin/bash
# Comprehensive Fix for Xcode Deployment Timeout

echo "🔧 Fixing Xcode Deployment Timeout Issue..."
echo ""

# Step 1: Close Xcode
echo "1️⃣ Closing Xcode..."
killall Xcode 2>/dev/null || true
sleep 2

# Step 2: Kill stuck processes
echo "2️⃣ Killing stuck processes..."
pkill -9 devicectl 2>/dev/null || true
pkill -9 dartvm 2>/dev/null || true
pkill -9 dartaotruntime 2>/dev/null || true
sleep 1

# Step 3: Clean Flutter build
echo "3️⃣ Cleaning Flutter build..."
flutter clean

# Step 4: Clean Xcode Derived Data
echo "4️⃣ Cleaning Xcode Derived Data..."
rm -rf ~/Library/Developer/Xcode/DerivedData/*

# Step 5: Get dependencies
echo "5️⃣ Getting Flutter dependencies..."
flutter pub get

# Step 6: Reinstall pods
echo "6️⃣ Reinstalling CocoaPods..."
cd ios
export LANG=en_US.UTF-8
pod install
cd ..

echo ""
echo "✅ Cleanup complete!"
echo ""
echo "📱 IMPORTANT: Use Xcode directly instead of Flutter CLI"
echo ""
echo "🚀 Next steps:"
echo "1. Open Xcode:"
echo "   open ios/Runner.xcworkspace"
echo ""
echo "2. In Xcode:"
echo "   - Select your iPhone from device dropdown (top bar)"
echo "   - Click Run button (▶️) or press ⌘R"
echo "   - Xcode will handle deployment properly"
echo ""
echo "💡 Why Xcode instead of Flutter CLI:"
echo "   - Xcode has better error messages"
echo "   - More reliable deployment"
echo "   - Can see exactly what's failing"
echo ""
echo "🔍 If Xcode also fails, check:"
echo "   - iPhone is unlocked"
echo "   - iPhone is trusted (Settings → General → VPN & Device Management)"
echo "   - Developer Mode enabled (Settings → Privacy & Security → Developer Mode)"

