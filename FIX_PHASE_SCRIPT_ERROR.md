# Fix: PhaseScriptExecution Failed Error

## The Problem

```
Command PhaseScriptExecution failed with a nonzero exit code
```

This error occurs when the Flutter build script fails during Xcode build.

---

## Root Cause

The error is usually caused by:
1. **CocoaPods encoding issue** (Unicode normalization error)
2. **Pods out of sync** with Podfile.lock
3. **Missing FLUTTER_BUILD_MODE** in xcconfig files
4. **Flutter build script permissions**

---

## Quick Fix

### Step 1: Fix CocoaPods Encoding

```bash
cd /Users/gbc/code/mindPro/ios
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8
pod install
```

### Step 2: Clean and Rebuild

```bash
cd /Users/gbc/code/mindPro
flutter clean
flutter pub get
cd ios && pod install && cd ..
```

### Step 3: Verify xcconfig Files

Make sure these files exist and have `FLUTTER_BUILD_MODE` set:

- `ios/Flutter/Debug.xcconfig` → `FLUTTER_BUILD_MODE=Debug`
- `ios/Flutter/Release.xcconfig` → `FLUTTER_BUILD_MODE=Release`
- `ios/Flutter/Profile.xcconfig` → `FLUTTER_BUILD_MODE=Profile`

### Step 4: Build from Xcode

1. Open `ios/Runner.xcworkspace` in Xcode
2. Select your device
3. Click **Run** (▶️)

---

## Alternative: Build from Terminal

If Xcode still fails, try building from terminal:

```bash
cd /Users/gbc/code/mindPro
flutter build ios --debug --no-codesign
```

Then in Xcode:
1. Open `ios/Runner.xcworkspace`
2. Select device
3. Click **Run** (▶️)

---

## About the Warnings

The deprecation warnings you see are **NOT errors** - they're just warnings from third-party libraries:

- ✅ **Safe to ignore** - These are from pods (Firebase, Google Sign-In, etc.)
- ✅ **Won't prevent build** - They're just deprecation notices
- ✅ **Will be fixed** - When those libraries update

**Focus on fixing the PhaseScriptExecution error first!**

---

## Complete Fix Script

Run this to fix everything:

```bash
cd /Users/gbc/code/mindPro

# Fix encoding and reinstall pods
cd ios
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8
rm -rf Pods Podfile.lock
pod install
cd ..

# Clean Flutter
flutter clean
flutter pub get

# Verify xcconfig files
echo "Checking xcconfig files..."
grep -q "FLUTTER_BUILD_MODE=Debug" ios/Flutter/Debug.xcconfig && echo "✅ Debug.xcconfig OK" || echo "❌ Debug.xcconfig missing FLUTTER_BUILD_MODE"
grep -q "FLUTTER_BUILD_MODE=Release" ios/Flutter/Release.xcconfig && echo "✅ Release.xcconfig OK" || echo "❌ Release.xcconfig missing FLUTTER_BUILD_MODE"
grep -q "FLUTTER_BUILD_MODE=Profile" ios/Flutter/Profile.xcconfig && echo "✅ Profile.xcconfig OK" || echo "❌ Profile.xcconfig missing FLUTTER_BUILD_MODE"

echo ""
echo "✅ Fix complete! Now try building in Xcode."
```

---

## Summary

**The Issue:**
- PhaseScriptExecution failed (Flutter build script error)
- CocoaPods encoding issue

**The Fix:**
1. ✅ Fix CocoaPods encoding (LANG=en_US.UTF-8)
2. ✅ Reinstall pods
3. ✅ Clean Flutter build
4. ✅ Verify xcconfig files
5. ✅ Build from Xcode

**Warnings:**
- ⚠️ Deprecation warnings are safe to ignore
- ✅ They won't prevent the build

---

## Next Steps

After fixing:
1. Open Xcode
2. Select your device
3. Click **Run** (▶️)
4. Should work now! ✅







