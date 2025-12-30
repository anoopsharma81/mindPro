# iOS Deployment Script Troubleshooting

## If App Doesn't Work After Running Script

### Step 1: Check What Happened

The script should show clear error messages. Common issues:

### Issue 1: Device Not Found
```
❌ Device 00008101-000A386A1446001E not found!
```

**Fix:**
1. Ensure iPhone is connected via USB
2. Unlock your iPhone
3. Check Developer Mode is enabled (Settings → Privacy & Security → Developer Mode)
4. Trust this computer if prompted

### Issue 2: Installation Failed
```
❌ Installation failed!
```

**Common Causes:**
1. **App already installed with different signature**
   - Fix: Delete app from iPhone first, then run script again
   
2. **Code signing issue**
   - Fix: Ensure you're signed in to Xcode with your Apple ID
   - Check: Xcode → Settings → Accounts

3. **Developer Mode not enabled**
   - Fix: Enable in Settings → Privacy & Security → Developer Mode
   - Restart iPhone if prompted

4. **Certificate not trusted**
   - Fix: Settings → General → VPN & Device Management → Trust certificate

### Issue 3: App Installed But Crashes

**Check crash logs:**
```bash
# View device console
xcrun devicectl device process list --device 00008101-000A386A1446001E

# Or use Xcode
open ios/Runner.xcworkspace
# Then: Window → Devices and Simulators → Select iPhone → View Device Logs
```

**Common crash causes:**
1. **Firebase Auth not enabled** - Enable in Firebase Console
2. **Missing permissions** - Check Info.plist
3. **Network issues** - Check API URLs (should use Firebase Functions for standalone)

### Issue 4: Build Fails

```bash
# Clean and rebuild
flutter clean
flutter pub get
cd ios && pod install && cd ..
./run_ios_device.sh
```

## Quick Diagnostic Commands

```bash
# Check device connection
flutter devices

# Check if app is installed
xcrun devicectl device list apps --device 00008101-000A386A1446001E | grep metanoia

# Check build exists
ls -la build/ios/iphoneos/Runner.app

# View install log
cat /tmp/ios_install.log
```

## Manual Installation (If Script Fails)

```bash
# Build
flutter build ios --debug

# Install manually
xcrun devicectl device install app \
  --device 00008101-000A386A1446001E \
  build/ios/iphoneos/Runner.app

# Launch manually
xcrun devicectl device process launch \
  --device 00008101-000A386A1446001E \
  com.metanoia.flutter.v2
```

## Still Not Working?

1. **Delete app from iPhone** (long press → Remove App)
2. **Clean build**: `flutter clean && flutter pub get`
3. **Reinstall pods**: `cd ios && pod install && cd ..`
4. **Run script again**: `./run_ios_device.sh`
5. **Check iPhone** - Look for error messages or crash dialogs

## Get Help

If the script shows an error, copy the full output and check:
- Device connection status
- Build output
- Installation log (`/tmp/ios_install.log`)
- Any error messages







