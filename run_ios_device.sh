#!/bin/bash
# Reliable iOS Device Deployment Script
# Fixes Flutter CLI hanging on "Installing and launching..."

set -e

ORIGINAL_DEVICE_ID="${1:-00008101-000A386A1446001E}"
BUILD_MODE="${2:-debug}"
BUNDLE_ID="com.metanoia.flutter.v2"

echo "🚀 Deploying to iPhone (${ORIGINAL_DEVICE_ID}) in ${BUILD_MODE} mode..."

# Clean up any stale temp directories
rm -rf /var/folders/*/T/flutter_tools.* 2>/dev/null || true

# Step 1: Build the app
echo "📦 Building iOS app..."
if [ "$BUILD_MODE" = "release" ]; then
    flutter build ios --release --no-codesign
    BUILD_DIR="build/ios/iphoneos"
else
    flutter build ios --debug
    # Debug builds can be in either location, check both
    if [ -d "build/ios/iphoneos/Runner.app" ]; then
        BUILD_DIR="build/ios/iphoneos"
    elif [ -d "build/ios/Debug-iphoneos/Runner.app" ]; then
        BUILD_DIR="build/ios/Debug-iphoneos"
    else
        BUILD_DIR="build/ios/iphoneos"
    fi
fi

if [ ! -d "$BUILD_DIR/Runner.app" ]; then
    echo "❌ Build failed - Runner.app not found in $BUILD_DIR"
    echo "Checking for alternative locations..."
    find build/ios -name "Runner.app" -type d 2>/dev/null || true
    exit 1
fi

echo "✅ Build completed successfully"

# Step 2: Verify device is connected and get devicectl identifier
echo "🔍 Checking device connection..."

# Flutter uses UDID format (00008101-000A386A1446001E), but devicectl uses CoreDevice identifiers
# We need to find the available iPhone device and use its devicectl identifier
DEVICE_LIST=$(xcrun devicectl list devices 2>&1)

# Look for available/paired iPhone device
# devicectl output format: Name   Hostname   Identifier   State   Model
# Example: iPhone   iPhone.coredevice.local   6AFB80AE-6B99-5438-B7E8-0BE64877E8AB   available (paired)   iPhone 12

# First, try to find device by UDID in the full device list (might be in JSON or detailed output)
if echo "$DEVICE_LIST" | grep -q "${ORIGINAL_DEVICE_ID}"; then
    # Device found by UDID - try to extract devicectl identifier from context
    DEVICECTL_ID=$(echo "$DEVICE_LIST" | grep -B 10 "${ORIGINAL_DEVICE_ID}" | grep -E "^[A-F0-9-]{36}" | head -1 | awk '{print $1}')
fi

# If not found by UDID, look for any available iPhone
if [ -z "$DEVICECTL_ID" ]; then
    AVAILABLE_IPHONE=$(echo "$DEVICE_LIST" | grep -i "iPhone" | grep -iE "available|paired" | head -1)
    
    if [ -n "$AVAILABLE_IPHONE" ]; then
        # Extract the devicectl identifier (3rd column in the output)
        DEVICECTL_ID=$(echo "$AVAILABLE_IPHONE" | awk '{print $3}')
        DEVICE_NAME=$(echo "$AVAILABLE_IPHONE" | awk '{print $1}')
        DEVICE_STATE=$(echo "$AVAILABLE_IPHONE" | awk '{for(i=4;i<=NF;i++) printf "%s ", $i; print ""}' | sed 's/ $//')
        echo "✅ Found iPhone device: $DEVICE_NAME"
        echo "   State: $DEVICE_STATE"
        echo "   Using devicectl identifier: $DEVICECTL_ID"
    fi
fi

# If still not found, try using UDID directly (devicectl sometimes accepts it)
if [ -z "$DEVICECTL_ID" ]; then
    echo "⚠️  Could not find device in devicectl by identifier"
    echo ""
    echo "Available devices from devicectl:"
    echo "$DEVICE_LIST" | grep -E "iPhone|iPad|Name" || echo "$DEVICE_LIST"
    echo ""
    echo "Note: Flutter sees device ${ORIGINAL_DEVICE_ID} (UDID format)"
    echo "      but devicectl uses CoreDevice identifiers (different format)"
    echo ""
    echo "Trying to use UDID directly..."
    DEVICECTL_ID="${ORIGINAL_DEVICE_ID}"
fi

# Use devicectl identifier for commands
DEVICE_ID="${DEVICECTL_ID}"

# Step 3: Install on device (without waiting for launch)
# Note: Using devicectl identifier ($DEVICE_ID) instead of UDID
echo "📱 Installing app on device..."
INSTALL_OUTPUT=$(xcrun devicectl device install app \
    --device "${DEVICE_ID}" \
    "${BUILD_DIR}/Runner.app" 2>&1)
INSTALL_EXIT_CODE=$?

echo "$INSTALL_OUTPUT" | tee /tmp/ios_install.log

if [ $INSTALL_EXIT_CODE -ne 0 ] || echo "$INSTALL_OUTPUT" | grep -qi "error\|failed"; then
    echo ""
    echo "❌ Installation failed!"
    echo "Error details:"
    echo "$INSTALL_OUTPUT" | grep -i "error\|failed" || echo "$INSTALL_OUTPUT"
    echo ""
    echo "Common fixes:"
    echo "  1. Ensure iPhone is unlocked"
    echo "  2. Check Developer Mode is enabled (Settings → Privacy & Security → Developer Mode)"
    echo "  3. Trust the developer certificate (Settings → General → VPN & Device Management)"
    echo "  4. Try uninstalling the app from iPhone first, then run this script again"
    exit 1
else
    echo "✅ Installation completed successfully"
fi

# Step 4: Launch the app (separate step, doesn't hang)
echo "▶️  Launching app..."
LAUNCH_OUTPUT=$(xcrun devicectl device process launch \
    --device "${DEVICE_ID}" \
    com.metanoia.flutter.v2 2>&1)
LAUNCH_EXIT_CODE=$?

if [ $LAUNCH_EXIT_CODE -eq 0 ]; then
    echo "✅ App launched successfully"
elif echo "$LAUNCH_OUTPUT" | grep -qi "already running\|process.*exists"; then
    echo "ℹ️  App is already running"
else
    echo "⚠️  Launch command had issues (app may still work)"
    echo "$LAUNCH_OUTPUT"
    echo ""
    echo "You can launch the app manually on your iPhone"
fi

# Step 5: Verify installation
echo ""
echo "🔍 Verifying installation..."
sleep 2  # Give device time to register the app
if xcrun devicectl device list apps --device "${DEVICE_ID}" 2>&1 | grep -qi "${BUNDLE_ID}"; then
    echo "✅ App verified as installed on device"
else
    echo "⚠️  App installation may not be visible yet"
    echo "   This can happen if:"
    echo "   - Device needs a moment to register the app"
    echo "   - App needs to be trusted (Settings → General → VPN & Device Management)"
    echo "   - Developer Mode needs to be enabled"
fi

echo ""
echo "✅ Deployment complete!"
echo ""
echo "📱 Next Steps:"
echo "   1. Check your iPhone - look for the Metanoia app icon"
echo "   2. If app is there, tap it to launch"
echo "   3. If app crashes or doesn't work, run: ./diagnose_ios_app.sh"
echo "   4. For detailed debugging: open ios/Runner.xcworkspace"
echo ""
echo "💡 If app is not visible:"
echo "   - Check Settings → General → VPN & Device Management"
echo "   - Trust the developer certificate"
echo "   - Ensure Developer Mode is enabled"

