#!/bin/bash
# iOS App Diagnostic Script
# Helps identify why the app isn't working

DEVICE_ID="${1:-00008101-000A386A1446001E}"
BUNDLE_ID="com.metanoia.flutter.v2"

echo "🔍 Diagnosing iOS App Issues..."
echo ""

# Check 1: Is app installed?
echo "1️⃣ Checking if app is installed..."
if xcrun devicectl device list apps --device "$DEVICE_ID" 2>&1 | grep -qi "$BUNDLE_ID"; then
    echo "   ✅ App is installed"
else
    echo "   ❌ App is NOT installed"
    echo "   Run: ./run_ios_device.sh"
    exit 1
fi

# Check 2: Is app running?
echo ""
echo "2️⃣ Checking if app is running..."
PROCESSES=$(xcrun devicectl device process list --device "$DEVICE_ID" 2>&1)
if echo "$PROCESSES" | grep -qi "$BUNDLE_ID"; then
    echo "   ✅ App is running"
    echo "$PROCESSES" | grep -i "$BUNDLE_ID"
else
    echo "   ⚠️  App is not running"
    echo "   Attempting to launch..."
    xcrun devicectl device process launch --device "$DEVICE_ID" "$BUNDLE_ID" 2>&1
fi

# Check 3: Check for crash logs
echo ""
echo "3️⃣ Checking for crash logs..."
CRASHES=$(xcrun devicectl device list crashes --device "$DEVICE_ID" 2>&1 | grep -i "$BUNDLE_ID" | head -5)
if [ -n "$CRASHES" ]; then
    echo "   ⚠️  Found crash logs:"
    echo "$CRASHES"
    echo ""
    echo "   To view full crash log:"
    echo "   xcrun devicectl device read crash --device $DEVICE_ID <crash-id>"
else
    echo "   ✅ No recent crashes found"
fi

# Check 4: Device status
echo ""
echo "4️⃣ Checking device status..."
DEVICE_INFO=$(xcrun devicectl list devices 2>&1 | grep -A 5 "$DEVICE_ID")
if echo "$DEVICE_INFO" | grep -qi "available\|booted"; then
    echo "   ✅ Device is available"
else
    echo "   ⚠️  Device may not be ready"
    echo "$DEVICE_INFO"
fi

# Check 5: Build status
echo ""
echo "5️⃣ Checking build..."
if [ -d "build/ios/iphoneos/Runner.app" ]; then
    echo "   ✅ Build exists: build/ios/iphoneos/Runner.app"
    BUILD_DATE=$(stat -f "%Sm" build/ios/iphoneos/Runner.app 2>/dev/null || stat -c "%y" build/ios/iphoneos/Runner.app 2>/dev/null)
    echo "   📅 Build date: $BUILD_DATE"
else
    echo "   ❌ No build found"
    echo "   Run: flutter build ios --debug"
fi

echo ""
echo "📋 Summary:"
echo "   If app is installed but not working:"
echo "   1. Check iPhone screen - is app visible?"
echo "   2. Try tapping the app icon manually"
echo "   3. Check for error messages on iPhone"
echo "   4. View crash logs (if any found above)"
echo ""
echo "   For detailed debugging, use Xcode:"
echo "   open ios/Runner.xcworkspace"
echo "   Then: Window → Devices and Simulators → Select iPhone → View Device Logs"







