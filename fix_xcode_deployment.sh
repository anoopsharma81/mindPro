#!/bin/bash
# Fix Xcode Deployment Timeout Error

echo "🔧 Fixing Xcode Deployment Timeout..."
echo ""

# Step 1: Close Xcode if running
echo "1️⃣ Closing Xcode..."
killall Xcode 2>/dev/null || true
sleep 2

# Step 2: Clean Flutter build
echo "2️⃣ Cleaning Flutter build..."
flutter clean

# Step 3: Clean Xcode Derived Data
echo "3️⃣ Cleaning Xcode Derived Data..."
rm -rf ~/Library/Developer/Xcode/DerivedData/*

# Step 4: Get dependencies
echo "4️⃣ Getting Flutter dependencies..."
flutter pub get

# Step 5: Reinstall pods
echo "5️⃣ Reinstalling CocoaPods..."
cd ios
export LANG=en_US.UTF-8
pod install
cd ..

echo ""
echo "✅ Cleanup complete!"
echo ""
echo "📱 Next steps:"
echo "1. Trust your iPhone: Settings → General → VPN & Device Management → Trust"
echo "2. Unlock your iPhone"
echo "3. Make sure iPhone is connected via USB"
echo "4. Run: flutter run -d [YOUR_DEVICE_ID]"
echo ""
echo "💡 Alternative: Open Xcode and run from there:"
echo "   open ios/Runner.xcworkspace"
echo "   Then: Product → Run (⌘R)"

