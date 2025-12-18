#!/bin/bash
# Fix PhaseScriptExecution Error in Xcode

echo "🔧 Fixing PhaseScriptExecution Error..."
echo ""

# Step 1: Regenerate Flutter files
echo "1️⃣ Regenerating Flutter configuration files..."
cd /Users/gbc/code/mindPro
flutter clean
flutter pub get

# Step 2: Verify Flutter root
echo "2️⃣ Verifying Flutter root..."
FLUTTER_ROOT=$(flutter --version | grep "Flutter" | head -1 | awk '{print $2}' || echo "/opt/homebrew/share/flutter")
echo "Flutter root: $FLUTTER_ROOT"

# Step 3: Check Flutter backend script exists
echo "3️⃣ Checking Flutter backend script..."
BACKEND_SCRIPT="$FLUTTER_ROOT/packages/flutter_tools/bin/xcode_backend.sh"
if [ -f "$BACKEND_SCRIPT" ]; then
    echo "✅ Flutter backend script found"
    chmod +x "$BACKEND_SCRIPT"
else
    echo "❌ Flutter backend script NOT found at: $BACKEND_SCRIPT"
    echo "   This might be the issue!"
fi

# Step 4: Reinstall pods
echo "4️⃣ Reinstalling CocoaPods..."
cd ios
export LANG=en_US.UTF-8
pod deintegrate 2>/dev/null || true
pod install
cd ..

# Step 5: Clean Xcode Derived Data
echo "5️⃣ Cleaning Xcode Derived Data..."
rm -rf ~/Library/Developer/Xcode/DerivedData/*

# Step 6: Verify scripts are executable
echo "6️⃣ Verifying script permissions..."
chmod +x ios/Flutter/flutter_export_environment.sh 2>/dev/null || true

echo ""
echo "✅ Fix complete!"
echo ""
echo "📱 Next steps:"
echo "1. Close Xcode completely"
echo "2. Reopen: open ios/Runner.xcworkspace"
echo "3. Product → Clean Build Folder (⇧⌘K)"
echo "4. Try building again (⌘R)"
echo ""
echo "💡 If error persists, check Xcode build log:"
echo "   View → Navigators → Show Report Navigator"
echo "   Click on the failed build to see which script failed"

