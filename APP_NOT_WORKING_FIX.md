# App Not Working After Script - Diagnostic Guide

## Quick Check

Run the diagnostic script:
```bash
./diagnose_ios_app.sh
```

This will check:
- ✅ Is app installed?
- ✅ Is app running?
- ✅ Any crash logs?
- ✅ Device status
- ✅ Build status

## Common Issues & Fixes

### Issue 1: App Installed But Not Visible

**Symptom**: Script says "Installation completed" but app not on iPhone

**Fix**:
1. Check iPhone home screen - app might be on a different page
2. Search for "Metanoia" in iPhone search
3. Check Settings → General → VPN & Device Management - ensure certificate is trusted

### Issue 2: App Crashes on Launch

**Symptom**: App appears but crashes immediately

**Common Causes**:

1. **Firebase Auth Not Enabled**
   - Go to Firebase Console → Authentication → Sign-in method
   - Enable Email/Password
   - Enable Google Sign-In

2. **Missing Permissions**
   - Check Info.plist has all required permissions
   - Delete app and reinstall to trigger permission dialogs

3. **Network/API Issues**
   - App might be trying to connect to localhost
   - Check: App should use Firebase Functions (not localhost) for standalone builds
   - We fixed this earlier - ensure you're using release build or the app uses Firebase Functions

**Fix**:
```bash
# View crash logs
./diagnose_ios_app.sh

# Or use Xcode
open ios/Runner.xcworkspace
# Window → Devices and Simulators → Select iPhone → View Device Logs
```

### Issue 3: App Shows Blank Screen

**Symptom**: App launches but shows nothing

**Possible Causes**:
- Firebase initialization failed
- Network connection issue
- Missing configuration

**Fix**:
1. Check Xcode console for errors
2. Verify Firebase configuration
3. Check network connectivity

### Issue 4: App Installed But Won't Launch

**Symptom**: App icon visible but tapping does nothing

**Fix**:
```bash
# Force launch via command line
xcrun devicectl device process launch \
  --device 00008101-000A386A1446001E \
  com.metanoia.flutter.v2
```

## Step-by-Step Troubleshooting

### Step 1: Verify Installation
```bash
./diagnose_ios_app.sh
```

### Step 2: Check iPhone
- Is the Metanoia app icon visible?
- What happens when you tap it?
- Any error messages?

### Step 3: Check Crash Logs
```bash
# View recent crashes
xcrun devicectl device list crashes --device 00008101-000A386A1446001E | grep metanoia
```

### Step 4: Reinstall Clean
```bash
# 1. Delete app from iPhone (long press → Remove App)
# 2. Clean build
flutter clean
flutter pub get
cd ios && pod install && cd ..

# 3. Reinstall
./run_ios_device.sh
```

### Step 5: Use Xcode for Detailed Debugging
```bash
open ios/Runner.xcworkspace
```

Then:
1. Select iPhone from device dropdown
2. Click Run (▶️)
3. Watch console for errors

## Most Likely Issues

Based on previous fixes:

1. **App uses localhost URLs** (we fixed this - ensure using release build)
2. **Firebase Auth not enabled** (check Firebase Console)
3. **Missing permissions** (delete and reinstall app)
4. **Code signing issue** (check Xcode → Settings → Accounts)

## Get Specific Error

If you can see the app but it's not working:

1. **What exactly happens?**
   - Crashes immediately?
   - Shows blank screen?
   - Shows error message?
   - Just doesn't respond?

2. **Check iPhone screen** - any error dialogs?

3. **Run diagnostic**:
   ```bash
   ./diagnose_ios_app.sh
   ```

4. **Check Xcode logs** (most detailed):
   ```bash
   open ios/Runner.xcworkspace
   # Then run from Xcode and watch console
   ```

## Quick Fixes

**If app crashes:**
- Enable Firebase Auth in Firebase Console
- Delete app and reinstall
- Check crash logs

**If app won't launch:**
- Trust developer certificate (Settings → General → VPN & Device Management)
- Ensure Developer Mode is enabled
- Try launching manually via command line

**If app shows blank screen:**
- Check Xcode console for errors
- Verify Firebase is initialized
- Check network connectivity

## Summary

The script **installed the app successfully** (we can see it in the logs).

If it's not working, the issue is likely:
- App configuration (Firebase, permissions, etc.)
- Code signing/trust issues
- App crash (check logs)

Run `./diagnose_ios_app.sh` to identify the specific issue!







