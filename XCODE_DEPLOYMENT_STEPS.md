# Deploy Using Xcode - Step by Step

## ✅ Cleanup Complete!

All stuck processes killed, build cache cleaned, and dependencies reinstalled.

---

## 🚀 Deploy Using Xcode (Recommended)

Xcode is now opening. Follow these steps:

### Step 1: Wait for Xcode to Open
- Xcode is launching now
- Wait for it to fully load (30-60 seconds)

### Step 2: Select Your iPhone
1. Look at the **top bar** in Xcode
2. Find the device dropdown (next to "Runner" and the Run button)
3. Click it and select **"iPhone"** or **"00008101-000A386A1446001E"**
4. Make sure it shows "Connected" or "Ready"

### Step 3: Check Signing
1. In the **left sidebar**, click **"Runner"** (blue icon)
2. Select **"Runner"** target (under TARGETS)
3. Click **"Signing & Capabilities"** tab
4. Verify:
   - ✅ "Automatically manage signing" is checked
   - ✅ Your Team is selected (D9Y2MC3BJT)
   - ✅ Bundle Identifier: `com.metanoia.flutter.v2`
   - ✅ No red errors

### Step 4: Run the App
1. Click the **Run button (▶️)** in top bar
   - Or press **⌘R**
2. Xcode will:
   - Build the app (10-20 seconds)
   - Install on iPhone (30-60 seconds)
   - Launch the app

### Step 5: Watch for Errors
- **Bottom panel** will show build progress
- **Console** will show any errors
- If errors appear, they'll be more helpful than Flutter CLI

---

## 📱 On Your iPhone

While Xcode is deploying:

1. **Unlock your iPhone**
2. **Keep it unlocked** during deployment
3. **Watch for popups**:
   - "Trust This Computer?" → Tap **Trust**
   - "Install App?" → Tap **Install**
   - Any permission prompts → Tap **Allow**

---

## ⚠️ If Xcode Shows Errors

### Error: "No signing certificate"
- Go to Signing & Capabilities
- Select your Team
- Xcode will create certificate automatically

### Error: "Device not trusted"
- On iPhone: Settings → General → VPN & Device Management
- Trust your developer certificate

### Error: "Developer Mode not enabled"
- On iPhone: Settings → Privacy & Security → Developer Mode
- Enable Developer Mode
- Restart iPhone

### Error: "Could not launch"
- Make sure iPhone is unlocked
- Check iPhone for any popups
- Try disconnecting and reconnecting USB cable

---

## ✅ Success Indicators

You'll know it worked when:
- ✅ Xcode shows "Build Succeeded"
- ✅ App appears on your iPhone
- ✅ App launches automatically
- ✅ You see your app's UI

---

## 🎯 Why This Works Better

**Flutter CLI Issues:**
- ❌ Timeout after 18 minutes
- ❌ Poor error messages
- ❌ CONFIGURATION_BUILD_DIR errors

**Xcode Direct:**
- ✅ Better error messages
- ✅ More reliable deployment
- ✅ Can see exactly what's happening
- ✅ Handles code signing better

---

## 📝 After Successful Deployment

Once the app is running:

1. **Use Hot Reload** (fastest):
   - Make code changes
   - Press `r` in terminal (if Flutter CLI is connected)
   - Or use Xcode's debugger

2. **For future builds**:
   - Use Xcode for deployment
   - Or use Flutter CLI with: `flutter run --no-codesign` (if that works)

---

## 🔧 Quick Reference

**Open Xcode:**
```bash
open ios/Runner.xcworkspace
```

**In Xcode:**
- Select device: Top bar dropdown
- Run: Click ▶️ or press ⌘R
- Stop: Click ⏹️ or press ⌘.

**Check logs:**
- View → Debug Area → Show Debug Area (⌘⇧Y)

---

## Summary

**Current Status:**
- ✅ Cleanup done
- ✅ Xcode opening
- ⏳ Waiting for you to select device and run

**Next Action:**
1. Wait for Xcode to open
2. Select your iPhone from device dropdown
3. Click Run (▶️)
4. Watch for success! 🎉

