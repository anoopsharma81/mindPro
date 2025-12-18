# Fix: Xcode Deployment Timeout

## The Problem

```
Xcode build done.                                           87.1s
Error starting debug session in Xcode: Timed out waiting for CONFIGURATION_BUILD_DIR to update.
Error launching application on iPhone.
```

**Build succeeds, but deployment times out.**

---

## Quick Fix: Use Xcode Directly (Most Reliable) ⭐

Flutter CLI has issues with device deployment. Use Xcode directly:

### Step 1: Open Xcode

```bash
open ios/Runner.xcworkspace
```

### Step 2: Clean Build Folder

1. In Xcode: **Product** → **Clean Build Folder** (⇧⌘K)
2. Wait for cleanup to finish

### Step 3: Select Your Device

1. Click the **device dropdown** (top toolbar, next to Run button)
2. Select your **iPhone** (should show "GBC's iPhone" or device name)

### Step 4: Build and Run

1. Click **Run** (▶️) or press **⌘R**
2. Xcode will:
   - Build the app
   - Install it on your device
   - Launch it
   - Connect the debugger

**This is more reliable than Flutter CLI for device deployment!**

---

## Alternative Fixes

### Fix 1: Check Device Trust

**On your iPhone:**

1. **Unlock** the device
2. Look for popup: **"Trust This Computer?"**
3. Tap **"Trust"**
4. Enter passcode if prompted

### Fix 2: Enable Developer Mode

**On your iPhone:**

1. **Settings** → **Privacy & Security** → **Developer Mode**
2. Toggle **ON**
3. **Restart** your iPhone if prompted
4. After restart, confirm you want to enable Developer Mode

### Fix 3: Check Xcode Automation Permissions

**On macOS:**

1. **Settings** → **Privacy & Security** → **Automation**
2. Make sure **Terminal** (or your terminal app) has permission to control **Xcode**
3. Enable it if not checked

### Fix 4: Delete App and Reinstall

**On your iPhone:**

1. Find the **Metanoia** app
2. **Long press** → **Delete App**
3. Confirm deletion

**Then in Xcode:**
1. **Product** → **Clean Build Folder** (⇧⌘K)
2. Click **Run** (▶️) again

### Fix 5: Restart Xcode

1. **Quit Xcode** completely (⌘Q)
2. **Reopen** `ios/Runner.xcworkspace`
3. Try running again

---

## Why This Happens

### Common Causes:
1. **Xcode automation timeout** - Flutter CLI can't control Xcode fast enough
2. **Device not trusted** - iPhone needs to trust the computer
3. **Developer Mode disabled** - Required for device deployment
4. **Xcode being slow** - Too many processes or memory issues
5. **App already installed (corrupted)** - Old version blocking new install

### Why Xcode Works Better:
- **Direct connection** - No intermediate Flutter CLI layer
- **Better error messages** - Shows exactly what's wrong
- **More reliable** - Uses Xcode's native deployment
- **Faster** - No extra layers

---

## Step-by-Step Solution

### Step 1: Clean Everything ✅ (Already Done)

```bash
# Killed stuck processes
# Cleaned build artifacts
```

### Step 2: Open Xcode

```bash
open ios/Runner.xcworkspace
```

### Step 3: Clean Build Folder

1. **Product** → **Clean Build Folder** (⇧⌘K)
2. Wait for cleanup

### Step 4: Select Device

1. Click **device dropdown** (top toolbar)
2. Select your **iPhone**

### Step 5: Run

1. Click **Run** (▶️)
2. Should work now! ✅

---

## Debug Steps

### Check Device Status

1. **Window** → **Devices and Simulators** (⇧⌘2)
2. Select your iPhone
3. Check:
   - **Status**: Should be "Connected"
   - **Trust**: Should be "Trusted"
   - **Developer Mode**: Should be enabled

### Check Xcode Console

1. **View** → **Debug Area** → **Show Debug Area** (⇧⌘Y)
2. Try running
3. Look for error messages

### Check Device Console

1. **Window** → **Devices and Simulators** (⇧⌘2)
2. Select your iPhone
3. Click **"Open Console"**
4. Try running
5. Look for error messages

---

## Summary

**The Issue:**
- Build succeeds but deployment times out
- Flutter CLI can't deploy to device

**The Fix:**
1. ✅ **Use Xcode directly** - Most reliable
2. ✅ **Open** `ios/Runner.xcworkspace`
3. ✅ **Clean build folder** (⇧⌘K)
4. ✅ **Select device** and click **Run** (▶️)

**Quick Command:**
```bash
open ios/Runner.xcworkspace
# Then in Xcode: Select device → Click Run (▶️)
```

**This will work!** ✅







