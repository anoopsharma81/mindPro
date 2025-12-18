# Xcode Deployment Timeout Fix

## Error You're Seeing

```
Error starting debug session in Xcode: Timed out waiting for CONFIGURATION_BUILD_DIR to update.
Could not run build/ios/iphoneos/Runner.app on 00008101-000A386A1446001E.
Installing and launching... 204.1s
Error launching application on iPhone.
```

## What This Means

- ✅ **Xcode build succeeded** (12.2s)
- ❌ **Deployment failed** (timeout after 204s)
- The app built but couldn't be installed/launched on your iPhone

---

## Quick Fix (Try These in Order)

### Fix 1: Trust Your iPhone (Most Common)

On your iPhone:
1. **Unlock your iPhone**
2. When you see "Trust This Computer?" → Tap **Trust**
3. Enter your iPhone passcode
4. Try running again: `flutter run -d [DEVICE_ID]`

### Fix 2: Close Xcode and Retry

```bash
# Close Xcode completely
killall Xcode

# Wait 2 seconds
sleep 2

# Try again
flutter run -d [DEVICE_ID]
```

### Fix 3: Grant Xcode Automation Permission

On your Mac:
1. **Settings** → **Privacy & Security** → **Automation**
2. Find **Terminal** (or your terminal app)
3. Enable **Xcode** checkbox
4. Try again: `flutter run -d [DEVICE_ID]`

### Fix 4: Run from Xcode Instead

Sometimes Flutter CLI has issues, but Xcode works:

```bash
# Open Xcode
open ios/Runner.xcworkspace

# In Xcode:
# 1. Select your iPhone from device dropdown (top bar)
# 2. Click Run button (▶️) or press ⌘R
# 3. Xcode will handle deployment
```

### Fix 5: Clean and Rebuild

```bash
# Run the fix script
./fix_xcode_deployment.sh

# Then try again
flutter run -d [DEVICE_ID]
```

### Fix 6: Check Device Connection

```bash
# List devices
flutter devices

# Check if device is trusted
xcrun devicectl list devices

# If device shows as "untrusted", trust it on iPhone
```

---

## Common Causes

### 1. **Device Not Trusted** (Most Common)
- iPhone shows "Trust This Computer?" dialog
- You need to tap "Trust" and enter passcode

### 2. **Xcode Automation Permission**
- macOS blocks Xcode automation
- Need to enable in Privacy & Security settings

### 3. **Xcode Already Running**
- Multiple Xcode instances can conflict
- Close all Xcode windows

### 4. **Device Locked**
- iPhone must be unlocked during deployment
- Unlock your iPhone and try again

### 5. **Code Signing Issues**
- Development team not properly configured
- Check Xcode → Signing & Capabilities

### 6. **Build Directory Locked**
- Previous build process didn't clean up
- Clean build fixes this

---

## Step-by-Step Solution

### Step 1: Prepare Your iPhone

1. **Unlock your iPhone**
2. **Connect via USB** (not wireless)
3. **Trust computer** if prompted
4. **Keep iPhone unlocked** during deployment

### Step 2: Prepare Your Mac

1. **Close Xcode** completely:
   ```bash
   killall Xcode
   ```

2. **Grant automation permission**:
   - Settings → Privacy & Security → Automation
   - Enable Xcode for Terminal

### Step 3: Clean Build

```bash
# Run fix script
./fix_xcode_deployment.sh

# Or manually:
flutter clean
rm -rf ~/Library/Developer/Xcode/DerivedData/*
flutter pub get
cd ios && pod install && cd ..
```

### Step 4: Try Deployment

**Option A: Flutter CLI**
```bash
flutter run -d [YOUR_DEVICE_ID]
```

**Option B: Xcode (More Reliable)**
```bash
open ios/Runner.xcworkspace
# Then click Run (▶️) in Xcode
```

---

## Why Xcode Deployment Fails

### The CONFIGURATION_BUILD_DIR Error

This error means:
- Xcode built the app successfully
- But couldn't update the build directory for deployment
- Usually caused by:
  - File system locks
  - Permission issues
  - Device connection problems
  - Xcode automation blocked

### The 204 Second Timeout

- Flutter waited 204 seconds for Xcode to respond
- Xcode never completed the deployment
- This suggests:
  - Device not trusted
  - Xcode automation blocked
  - Device connection issue

---

## Alternative: Use Simulator

If physical device keeps failing, use simulator:

```bash
# List simulators
flutter devices

# Run on simulator
flutter run -d [SIMULATOR_ID]
```

Simulators don't have these deployment issues.

---

## Verification Steps

### Check Device is Trusted

```bash
# Should show your device
xcrun devicectl list devices

# If it shows "untrusted", trust on iPhone
```

### Check Xcode Can See Device

1. Open Xcode
2. Window → Devices and Simulators
3. Your iPhone should appear
4. If not, reconnect USB cable

### Check Code Signing

1. Open `ios/Runner.xcworkspace` in Xcode
2. Select Runner target
3. Signing & Capabilities tab
4. Should show:
   - ✅ "Automatically manage signing"
   - ✅ Your Team selected
   - ✅ Bundle Identifier: `com.metanoia.flutter.v2`

---

## Expected Behavior After Fix

### Successful Deployment:

```
Running Xcode build...
Xcode build done.                                           12.2s
Installing and launching...                                       30-60s
flutter: [INFO] Firebase initialized
```

### Failed Deployment (What You're Seeing):

```
Xcode build done.                                           12.2s
Installing and launching...                                       204.1s
Error launching application on iPhone.
```

---

## Quick Test

After applying fixes, test with:

```bash
# Quick test - should complete in 1-2 minutes
time flutter run -d [DEVICE_ID]
```

**Success indicators:**
- ✅ Build completes in 10-20 seconds
- ✅ Installation completes in 30-60 seconds
- ✅ App launches and shows your UI
- ✅ No timeout errors

---

## Summary

**Your Error:**
- Build: ✅ Success (12.2s)
- Deployment: ❌ Timeout (204s)

**Most Likely Fix:**
1. Trust iPhone (unlock → trust computer)
2. Grant Xcode automation permission
3. Close Xcode and retry
4. Or use Xcode directly to deploy

**Quick Command:**
```bash
./fix_xcode_deployment.sh
flutter run -d [DEVICE_ID]
```

Or use Xcode:
```bash
open ios/Runner.xcworkspace
# Then click Run (▶️)
```

