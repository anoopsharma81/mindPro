# Fix: App Crashes on Launch (Error 10004)

## The Problem

```
The process identifier of the launched application could not be determined.
It may have already terminated.
Domain: com.apple.dt.CoreDeviceError
Code: 10004
```

**The app installs successfully but crashes immediately on launch.**

---

## Quick Fixes

### Fix 1: Check Device Console Logs (Most Important)

The app is crashing, so we need to see **why**:

1. **In Xcode:**
   - **Window** → **Devices and Simulators** (⇧⌘2)
   - Select your **iPhone**
   - Click **"Open Console"** button
   - **Clear** the console (⌘K)
   - Try running the app again
   - **Look for error messages** in red

2. **Common crash causes you'll see:**
   - `Firebase not initialized`
   - `Missing GoogleService-Info.plist`
   - `Permission denied`
   - `Bundle identifier mismatch`
   - `Code signing error`

---

### Fix 2: Verify Firebase Configuration

The app might be crashing because Firebase isn't configured correctly:

1. **Check GoogleService-Info.plist exists:**
   ```bash
   ls -la ios/Runner/GoogleService-Info.plist
   ```

2. **Verify it's in Xcode project:**
   - In Xcode, check if `GoogleService-Info.plist` appears in the project navigator
   - If not, right-click **Runner** folder → **Add Files to "Runner"**
   - Select `GoogleService-Info.plist`
   - Make sure **"Copy items if needed"** is checked

---

### Fix 3: Check Code Signing (Again)

Even though it installs, signing might still be wrong:

1. **In Xcode:**
   - **Runner** → **Signing & Capabilities**
   - Make sure:
     - ✅ **"Automatically manage signing"** is checked
     - ✅ **Team** is selected
     - ✅ **Bundle Identifier** is `com.metanoia.flutter.v2`
     - ✅ **No red error messages**

2. **If you see errors:**
   - Uncheck and re-check **"Automatically manage signing"**
   - Select your Team again
   - Wait for provisioning profile to regenerate

---

### Fix 4: Trust Developer Certificate on iPhone

**On your iPhone:**

1. **Settings** → **General** → **VPN & Device Management**
2. Find your developer profile (your name/email)
3. Tap it
4. Tap **"Trust [Your Name]"**
5. Confirm by tapping **"Trust"** again

**If you don't see the profile:**
- The app might not have installed properly
- Try deleting the app from your iPhone
- Rebuild and install again

---

### Fix 5: Delete App and Reinstall

Sometimes a corrupted install causes crashes:

1. **On your iPhone:**
   - Find the **Metanoia** app
   - **Long press** → **Delete App**
   - Confirm deletion

2. **In Xcode:**
   - **Product** → **Clean Build Folder** (⇧⌘K)
   - Select your device
   - Click **Run** (▶️) again

---

### Fix 6: Check App Initialization Code

The app might be crashing during startup. Check these common issues:

1. **Firebase initialization**
2. **Missing permissions in Info.plist**
3. **Network requests on startup**
4. **Google Sign-In initialization**

---

## Step-by-Step Debugging

### Step 1: Get Crash Logs

**In Xcode:**

1. **Window** → **Devices and Simulators** (⇧⌘2)
2. Select your iPhone
3. Click **"View Device Logs"**
4. Look for recent crash logs
5. **Click on the most recent crash**
6. **Read the error message** - this tells you why it crashed

### Step 2: Check Xcode Console

**In Xcode:**

1. **View** → **Debug Area** → **Show Debug Area** (⇧⌘Y)
2. Try running the app
3. **Watch the console** for error messages
4. Look for:
   - `EXC_BAD_ACCESS`
   - `SIGABRT`
   - `NSException`
   - `Firebase error`
   - `Permission denied`

### Step 3: Enable Exception Breakpoints

**In Xcode:**

1. Click the **Breakpoints** button (top toolbar)
2. Click **"+"** → **"Exception Breakpoint"**
3. Try running again
4. The debugger will stop at the exact line causing the crash

---

## Common Crash Causes

### 1. Firebase Not Initialized

**Error in console:**
```
FirebaseApp.configure() failed
```

**Fix:**
- Check `GoogleService-Info.plist` is in the project
- Verify it's not corrupted
- Make sure Firebase is initialized in `AppDelegate.swift`

### 2. Missing Permissions

**Error in console:**
```
This app has crashed because it attempted to access privacy-sensitive data without a usage description.
```

**Fix:**
- Check `Info.plist` has all required permission descriptions
- We already added them, but verify they're correct

### 3. Code Signing Issue

**Error in console:**
```
Code signature invalid
```

**Fix:**
- Re-check signing in Xcode
- Trust certificate on iPhone
- Delete app and reinstall

### 4. Bundle Identifier Mismatch

**Error in console:**
```
Bundle identifier doesn't match
```

**Fix:**
- Check Bundle ID in Xcode matches everywhere
- Should be `com.metanoia.flutter.v2`

---

## Quick Diagnostic Steps

1. ✅ **Check device console** - See actual error
2. ✅ **Check Xcode console** - See startup errors
3. ✅ **Enable exception breakpoints** - Stop at crash point
4. ✅ **Verify Firebase config** - GoogleService-Info.plist
5. ✅ **Check code signing** - Team and Bundle ID
6. ✅ **Trust certificate** - On iPhone
7. ✅ **Delete and reinstall** - Fresh start

---

## Alternative: Use Simulator First

If the physical device keeps crashing, test on simulator first:

```bash
# List simulators
flutter emulators

# Launch a simulator
flutter emulators --launch <simulator_id>

# Run on simulator
flutter run
```

**Simulators are easier to debug** and don't require code signing!

---

## Summary

**The Issue:**
- App installs but crashes immediately
- Xcode can't determine process ID (app terminated too quickly)

**The Fix:**
1. ✅ **Check device console** - Find the actual error
2. ✅ **Check Xcode console** - See startup logs
3. ✅ **Enable exception breakpoints** - Stop at crash
4. ✅ **Verify Firebase** - GoogleService-Info.plist
5. ✅ **Check signing** - Team and Bundle ID
6. ✅ **Trust certificate** - On iPhone

**Most Likely Cause:**
- Firebase initialization failure
- Missing GoogleService-Info.plist in Xcode project
- Code signing still not fully resolved

**Next Step:**
- **Check the device console** to see the actual error message!

---

## Quick Command to Check Firebase Config

```bash
# Verify GoogleService-Info.plist exists and is valid
cd /Users/gbc/code/mindPro
ls -la ios/Runner/GoogleService-Info.plist
plutil -lint ios/Runner/GoogleService-Info.plist
```

If this fails, the Firebase config is the problem!







