# Flutter Service Protocol Connection Fix

## Error
```
Error connecting to the service protocol: failed to connect to http://127.0.0.1:53258/pxDqwdSTJ6U=/ 
HttpException: Connection closed before full header was received
```

## What This Means
- ✅ Build succeeded (88 seconds)
- ✅ App installed on iPhone
- ✅ App may have launched
- ❌ Flutter can't connect to the debugging service

## Quick Fixes

### Fix 1: Check if App is Running
**On your iPhone:**
1. Check if the **Metanoia app** is visible on screen
2. If YES: App is running, but Flutter connection issue
3. If NO: App crashed, check Xcode console

### Fix 2: Use Xcode Directly (Most Reliable)
Flutter CLI debugging can be unreliable. Use Xcode instead:

```bash
# Open Xcode
open ios/Runner.xcworkspace
```

**In Xcode:**
1. Select your **iPhone** from device dropdown (top bar)
2. Click **Run** (▶️ button)
3. Watch the **console** at the bottom for:
   - Crash logs
   - Error messages
   - Debug output

**Xcode will show you exactly what's wrong!**

### Fix 3: Clean and Rebuild
```bash
# Clean everything
flutter clean
cd ios
rm -rf Pods Podfile.lock
pod install
cd ..

# Rebuild
flutter run -d 00008101-000A386A1446001E
```

### Fix 4: Check iPhone Settings
**On your iPhone:**
1. **Settings** → **Privacy & Security** → **Developer Mode**
2. Ensure it's **ON**
3. If you just enabled it, **restart iPhone** and confirm

### Fix 5: Verify Device Connection
```bash
# Check device is connected
flutter devices

# Try with verbose logging
flutter run -d 00008101-000A386A1446001E -v
```

## Common Causes

### 1. App Crashed on Launch
**Symptoms:**
- Build succeeds
- App installs
- But no UI appears
- Connection fails

**Check:**
- Xcode console for crash logs
- Firebase initialization errors
- Missing permissions

### 2. Network/Firewall Issue
**Symptoms:**
- App is running on iPhone
- But Flutter can't connect

**Fix:**
- Use USB cable (more reliable)
- Check Mac firewall settings
- Try Xcode instead of Flutter CLI

### 3. Stale Processes
**Symptoms:**
- Multiple Flutter processes running
- Connection timeout

**Fix:**
```bash
# Kill all Flutter/Dart processes
pkill -9 dartvm
pkill -9 dartaotruntime
pkill -f "flutter.*run"
pkill -9 iproxy
```

### 4. Developer Mode Not Enabled
**Symptoms:**
- Connection errors
- Device not trusted

**Fix:**
- Enable Developer Mode on iPhone
- Trust certificate in Settings

## Recommended Solution

**Use Xcode for debugging:**
1. More reliable connection
2. Better error messages
3. Full crash logs
4. Easier to diagnose issues

```bash
open ios/Runner.xcworkspace
```

Then run from Xcode ▶️ button.

## If App is Actually Running

If the app is visible on your iPhone and working:
- The app is fine! ✅
- Only Flutter debugging connection failed
- You can still use the app normally
- Use Xcode if you need debugging

## Summary

**Problem**: Flutter can't connect to debugging service  
**Likely Cause**: App crashed OR network connection issue  
**Best Fix**: Use Xcode directly for more reliable debugging  
**Status**: Cleaned up stale processes, ready to try again


