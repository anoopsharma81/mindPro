# PhaseScriptExecution Error - How to Debug

## The Error

```
Command PhaseScriptExecution failed with a nonzero exit code
```

This is a generic error. We need to see the **actual error message** to fix it.

---

## How to Find the Real Error

### Step 1: Open Xcode Report Navigator

1. In Xcode, press **⌘9** (Command + 9)
   - Or: **View** → **Navigators** → **Show Report Navigator**

2. You'll see a list of builds at the bottom

3. Click on the **failed build** (red X icon)

### Step 2: Find the PhaseScriptExecution Error

1. In the build log, look for:
   - `PhaseScriptExecution Run Script`
   - Or `PhaseScriptExecution [CP] Check Pods Manifest.lock`

2. Expand that section to see the **actual error message**

3. Look for lines like:
   - `ERROR: Unknown FLUTTER_BUILD_MODE: null`
   - `Improperly formatted define flag:`
   - `No such file or directory`
   - Any other error message

### Step 3: Share the Error

Copy the **exact error message** (not just "PhaseScriptExecution failed") and share it.

---

## Common PhaseScriptExecution Errors & Fixes

### Error 1: "Unknown FLUTTER_BUILD_MODE: null"
**Fix**: Already fixed - `FLUTTER_BUILD_MODE` is set in `.xcconfig` files

### Error 2: "Improperly formatted define flag"
**Fix**: Already fixed - Podfile handles preprocessor definitions correctly

### Error 3: "The sandbox is not in sync with the Podfile.lock"
**Fix**: Run `pod install` in the `ios` directory

### Error 4: "No such file or directory"
**Fix**: Check if the file path exists, might need to clean and rebuild

---

## Quick Fixes to Try

### 1. Clean Everything
```bash
cd /Users/gbc/code/mindPro
flutter clean
flutter pub get
cd ios && pod install
```

### 2. Clean Xcode Build Folder
- In Xcode: **Product** → **Clean Build Folder** (⇧⌘K)

### 3. Clean Derived Data
```bash
rm -rf ~/Library/Developer/Xcode/DerivedData/*
```

### 4. Rebuild
- In Xcode: **Product** → **Build** (⌘B)

---

## What We've Already Fixed

✅ **FLUTTER_BUILD_MODE** - Added to Debug.xcconfig, Release.xcconfig, Profile.xcconfig  
✅ **Preprocessor Definitions** - Fixed Podfile to handle arrays correctly  
✅ **Deployment Targets** - Set all pods to minimum 12.0  
✅ **RunnerTests** - Removed unused Flutter import  
✅ **Pods Manifest.lock** - Regenerated

---

## Next Steps

1. **Find the actual error** using the steps above
2. **Share the exact error message** (not just "PhaseScriptExecution failed")
3. I'll provide a specific fix based on the actual error

The generic "PhaseScriptExecution failed" message doesn't tell us what's wrong - we need the specific error! 🔍

