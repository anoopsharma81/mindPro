# Flutter Install/Launch Stuck - Quick Fix

## Problem
```
Xcode build done.                                           127.1s
Installing and launching...     (stuck here)
```

The build succeeded, but Flutter CLI is stuck trying to install/launch the app.

## Quick Fixes

### Fix 1: Cancel and Check if App Installed (Most Likely)

1. **Cancel the stuck process**: Press `Ctrl+C` in the terminal

2. **Check your iPhone**: 
   - Look for the **Metanoia app** on your iPhone screen
   - If it's there, the installation actually succeeded! ✅
   - The app is just waiting to be launched

3. **Launch manually**:
   - Tap the app icon on your iPhone
   - The app should launch normally

**This is very common** - Flutter CLI often gets stuck at this step even though installation succeeded.

### Fix 2: Check Installation Status

After canceling (Ctrl+C), check if the app was installed:

```bash
# Check if app is installed on device
xcrun devicectl device list apps --device 00008101-000A386A1446001E | grep metanoia
```

If you see the app, it's installed! Just launch it manually.

### Fix 3: Kill Stuck Processes and Retry

```bash
# Kill any stuck Flutter processes
pkill -9 flutter
pkill -9 dart
pkill -f "xcrun.*devicectl"

# Wait a moment, then try again
flutter run -d 00008101-000A386A1446001E --release
```

### Fix 4: Install Without Launch

If you just want to install without waiting for launch:

```bash
# Cancel current process (Ctrl+C)
# Then install manually:
xcrun devicectl device install app \
  --device 00008101-000A386A1446001E \
  build/ios/iphoneos/Runner.app
```

### Fix 5: Use Xcode Instead (Recommended)

For release builds, Xcode is more reliable:

```bash
# Cancel current process (Ctrl+C)
open ios/Runner.xcworkspace
```

Then in Xcode:
1. Select **Product → Destination → iPhone**
2. Select **Product → Scheme → Runner**
3. Press **⌘R** to run (or click Run button)

## Why This Happens

Flutter CLI tries to:
1. ✅ Build the app (succeeds - 127s)
2. ✅ Install on device (usually succeeds)
3. ❌ Launch and connect debug service (often fails/timeouts)

The app is usually **already installed**, but Flutter CLI gets stuck waiting for the debug connection to establish (which isn't needed in release mode anyway).

## Most Likely Scenario

**Your app is already installed!** 

1. Cancel the stuck process (Ctrl+C)
2. Check your iPhone - the Metanoia app should be there
3. Tap it to launch

The "Installing and launching..." message is misleading - installation likely completed, but the launch/debug connection is what's hanging.

## For Release Builds

Release builds don't need debug connections, so this step often hangs unnecessarily. Using Xcode is better for release deployments.

## Summary

**Action**: Press `Ctrl+C` to cancel  
**Check**: Look for app on iPhone  
**Launch**: Tap app icon manually  
**Status**: App is likely already installed ✅


