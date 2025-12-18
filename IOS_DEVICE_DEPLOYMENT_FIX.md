# iOS Device Deployment - Stuck at "Installing and launching"

## The Problem

```
Xcode build done.                                           10.5s
The Dart VM Service was not discovered after 60 seconds.
Installing and launching...                                            ⣿
```

**Build succeeds**, but app doesn't launch on device.

---

## Quick Fixes

### Fix 1: Check Device Trust & Permissions

1. **On your iPhone:**
   - Unlock the device
   - Look for a popup: **"Trust This Computer?"**
   - Tap **"Trust"**
   - Enter your passcode if prompted

2. **Check Xcode Automation Permissions:**
   - **macOS Settings** → **Privacy & Security** → **Automation**
   - Make sure **Terminal** (or your terminal app) has permission to control **Xcode**
   - Enable it if it's not checked

### Fix 2: Kill Stuck Processes

```bash
# Kill any stuck Flutter/Xcode processes
pkill -f flutter
pkill -f xcodebuild
pkill -f ideviceinstaller

# Also kill any processes using the device
lsof -ti :8100 | xargs kill -9 2>/dev/null
```

### Fix 3: Reconnect Device

1. **Unplug and replug** your iPhone
2. **Unlock** the device
3. **Trust** the computer again if prompted
4. **Wait 10 seconds** for device to be recognized

### Fix 4: Build and Install Directly from Xcode

Since the build works, try deploying from Xcode:

1. **Open Xcode:**
   ```bash
   open ios/Runner.xcworkspace
   ```

2. **Select your device** from the device dropdown (top toolbar)

3. **Click Run** (▶️) or press **⌘R**

   This will:
   - Build the app
   - Install it on your device
   - Launch it
   - Connect the debugger

### Fix 5: Use Release Mode (Faster)

Release mode is often faster and more reliable:

```bash
cd /Users/gbc/code/mindPro
flutter run -d 00008101-000A386A1446001E --release
```

---

## Step-by-Step Solution

### Step 1: Clean Everything

```bash
cd /Users/gbc/code/mindPro

# Kill stuck processes
pkill -f flutter
pkill -f xcodebuild

# Clean Flutter
flutter clean
flutter pub get

# Clean Xcode
rm -rf ios/Pods ios/Podfile.lock
cd ios && pod install && cd ..
```

### Step 2: Verify Device Connection

```bash
# Check device is connected
flutter devices

# Should show your iPhone with status "connected"
```

### Step 3: Try Building from Xcode First

1. Open Xcode:
   ```bash
   open ios/Runner.xcworkspace
   ```

2. Select your device from dropdown

3. Click **Run** (▶️)

4. If it works in Xcode, then Flutter CLI should work too

### Step 4: Try Flutter Run Again

```bash
flutter run -d 00008101-000A386A1446001E
```

---

## Common Causes

### 1. Device Not Trusted
- **Fix**: Trust the computer on your iPhone

### 2. Code Signing Issues
- **Fix**: Check signing in Xcode (Signing & Capabilities tab)

### 3. Network/Firewall Blocking
- **Fix**: Disable firewall temporarily or allow Flutter/Xcode

### 4. App Already Installed (Corrupted)
- **Fix**: Delete the app from your iPhone, then reinstall

### 5. Xcode Automation Not Allowed
- **Fix**: Enable in macOS Settings → Privacy & Security → Automation

---

## Alternative: Build and Install Manually

If Flutter CLI keeps failing, build and install manually:

```bash
# Build the app
flutter build ios --debug --no-codesign

# Then in Xcode:
# 1. Open ios/Runner.xcworkspace
# 2. Select device
# 3. Click Run (▶️)
```

---

## Debug Steps

### Check if App Installed

1. **On your iPhone**, look for the app icon
2. If it's there, **tap it** to launch manually
3. If it launches, the issue is just with Flutter's connection

### Check Xcode Console

1. **Open Xcode**
2. **Window** → **Devices and Simulators** (⇧⌘2)
3. Select your device
4. Click **"Open Console"** to see device logs
5. Look for error messages

### Check Flutter Logs

```bash
flutter run -d 00008101-000A386A1446001E -v
```

The `-v` flag shows verbose output that might reveal the issue.

---

## Summary

**Most Likely Fix:**
1. ✅ Trust the computer on your iPhone
2. ✅ Enable Xcode automation in macOS Settings
3. ✅ Try building from Xcode directly (more reliable)
4. ✅ If that works, Flutter CLI should work too

**The build works** - this is just a deployment/connection issue! 🎯








