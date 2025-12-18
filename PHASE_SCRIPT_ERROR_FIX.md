# PhaseScriptExecution Error Fix

## The Error

```
Command PhaseScriptExecution failed with a nonzero exit code
```

This error means one of the build scripts in Xcode failed.

---

## Common Causes

### 1. **Flutter Script Not Found** (Most Common)
- Xcode can't find `xcode_backend.sh`
- FLUTTER_ROOT not set correctly
- Flutter installation path changed

### 2. **Pods Out of Sync**
- Podfile.lock doesn't match Manifest.lock
- Pods need to be reinstalled

### 3. **Script Permissions**
- Scripts not executable
- Permission denied errors

### 4. **Environment Variables**
- FLUTTER_ROOT not set
- PATH issues

---

## Quick Fix (Run This)

```bash
./fix_phase_script_error.sh
```

This will:
1. Regenerate Flutter config files
2. Verify Flutter backend script
3. Reinstall pods
4. Clean Xcode Derived Data
5. Fix permissions

---

## Manual Fix Steps

### Step 1: Identify Which Script Failed

In Xcode:
1. **View** → **Navigators** → **Show Report Navigator** (⌘9)
2. Click on the **failed build** (red icon)
3. Expand the error
4. Look for which script phase failed:
   - "Run Script" (Flutter build)
   - "[CP] Check Pods Manifest.lock" (CocoaPods)
   - "[CP] Copy Pods Resources" (CocoaPods)
   - "Thin Binary" (Flutter)

### Step 2: Fix Based on Script

#### If "Run Script" Failed (Flutter Build):

```bash
# Regenerate Flutter files
flutter clean
flutter pub get

# Verify Flutter root
echo $FLUTTER_ROOT
# Should show: /opt/homebrew/share/flutter

# Check script exists
ls -la /opt/homebrew/share/flutter/packages/flutter_tools/bin/xcode_backend.sh
```

#### If "[CP] Check Pods Manifest.lock" Failed:

```bash
cd ios
pod install
cd ..
```

#### If "[CP] Copy Pods Resources" Failed:

```bash
cd ios
pod deintegrate
pod install
cd ..
```

### Step 3: Clean and Rebuild

In Xcode:
1. **Product** → **Clean Build Folder** (⇧⌘K)
2. Close Xcode
3. Reopen: `open ios/Runner.xcworkspace`
4. **Product** → **Build** (⌘B)

---

## Detailed Error Diagnosis

### Check Xcode Build Log

1. In Xcode: **View** → **Navigators** → **Show Report Navigator** (⌘9)
2. Click the failed build
3. Look for the specific error message
4. Common errors:

**Error: "No such file or directory: xcode_backend.sh"**
- Fix: Run `flutter pub get` to regenerate files

**Error: "The sandbox is not in sync with Podfile.lock"**
- Fix: Run `cd ios && pod install`

**Error: "Permission denied"**
- Fix: `chmod +x /opt/homebrew/share/flutter/packages/flutter_tools/bin/xcode_backend.sh`

**Error: "FLUTTER_ROOT not set"**
- Fix: Check `ios/Flutter/Generated.xcconfig` has correct FLUTTER_ROOT

---

## Verify Fix

After running the fix script:

1. **Close Xcode completely**
2. **Reopen**: `open ios/Runner.xcworkspace`
3. **Clean**: Product → Clean Build Folder (⇧⌘K)
4. **Build**: Product → Build (⌘B)

**Success indicators:**
- ✅ Build completes without errors
- ✅ No PhaseScriptExecution errors
- ✅ App builds successfully

---

## If Still Failing

### Check Flutter Installation

```bash
# Verify Flutter is installed correctly
flutter doctor -v

# Check Flutter root
which flutter
flutter --version
```

### Check Xcode Build Settings

In Xcode:
1. Select **Runner** target
2. **Build Settings** tab
3. Search for "FLUTTER_ROOT"
4. Should show: `/opt/homebrew/share/flutter`

### Reinstall Flutter (Last Resort)

```bash
# Only if nothing else works
flutter upgrade
flutter clean
flutter pub get
cd ios && pod install && cd ..
```

---

## Common Script Phases

Your project has these script phases:

1. **"[CP] Check Pods Manifest.lock"** - Verifies pods are in sync
2. **"Run Script"** - Flutter build script (`xcode_backend.sh build`)
3. **"[CP] Embed Pods Frameworks"** - Embeds CocoaPods frameworks
4. **"[CP] Copy Pods Resources"** - Copies pod resources
5. **"Thin Binary"** - Flutter binary thinning (`xcode_backend.sh embed_and_thin`)

---

## Quick Reference

**Most common fix:**
```bash
flutter clean
flutter pub get
cd ios && pod install && cd ..
```

**Then in Xcode:**
- Product → Clean Build Folder (⇧⌘K)
- Product → Build (⌘B)

---

## Summary

**Error**: PhaseScriptExecution failed  
**Cause**: Usually Flutter script path or Pods sync  
**Fix**: Run `./fix_phase_script_error.sh` then clean and rebuild in Xcode

