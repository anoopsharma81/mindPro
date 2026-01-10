# Quick Fix: App Not Working After Script

## What "Not Working" Means

Please tell me specifically:
1. **App not visible on iPhone?** → Installation issue
2. **App crashes when tapped?** → Configuration/crash issue  
3. **App shows blank screen?** → Initialization issue
4. **App won't launch?** → Permission/trust issue

## Quick Diagnostic

Run this to see what's wrong:
```bash
./diagnose_ios_app.sh
```

## Most Common Fixes

### Fix 1: App Not Visible on iPhone

**Solution:**
1. Check Settings → General → VPN & Device Management
2. Find your developer certificate
3. Tap it and select "Trust"
4. Look for app icon again

### Fix 2: App Crashes Immediately

**Solution:**
1. Enable Firebase Auth:
   - Go to https://console.firebase.google.com
   - Project: mindclon-dev
   - Authentication → Sign-in method
   - Enable Email/Password and Google

2. Delete and reinstall:
   ```bash
   # On iPhone: Long press app → Remove App → Delete App
   ./run_ios_device.sh
   ```

### Fix 3: App Shows Blank Screen

**Solution:**
- Check if using localhost URLs (we fixed this earlier)
- Ensure using release build or Firebase Functions
- Check Xcode console for errors

### Fix 4: App Won't Launch

**Solution:**
```bash
# Force launch
xcrun devicectl device process launch \
  --device 00008101-000A386A1446001E \
  com.metanoia.flutter.v2
```

## Run This Now

```bash
# 1. Check what's wrong
./diagnose_ios_app.sh

# 2. If app not installed, reinstall
./run_ios_device.sh

# 3. If still not working, check iPhone:
#    - Is app icon visible?
#    - What happens when you tap it?
#    - Any error messages?
```

## Get Detailed Error

For the most detailed error information:
```bash
open ios/Runner.xcworkspace
```

Then in Xcode:
1. Select iPhone from device dropdown
2. Click Run (▶️)
3. Watch console at bottom for errors

This will show you exactly what's wrong!







