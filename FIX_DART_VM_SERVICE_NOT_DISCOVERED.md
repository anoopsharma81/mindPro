# Fix: Dart VM Service Not Discovered

## The Problem

```
Xcode build done.                                           83.2s
The Dart VM Service was not discovered after 60 seconds.
Installing and launching...   (stuck here)
```

**Build succeeds, but Flutter can't connect to the app on device.**

---

## Quick Diagnosis

### Check 1: Is the App Running on Your iPhone?

**On your iPhone:**
1. **Look at your iPhone screen**
2. **Is the Metanoia app visible?**
   - ✅ **If YES**: App is running, but Flutter can't connect (network issue)
   - ❌ **If NO**: App crashed or didn't launch (check console)

### Check 2: Check Device Console

**In Xcode:**

1. **Window** → **Devices and Simulators** (⇧⌘2)
2. Select your **iPhone**
3. Click **"Open Console"** button
4. **Clear console** (⌘K)
5. **Look for error messages** (red text)

**Common errors you might see:**
- `Firebase not initialized`
- `Missing GoogleService-Info.plist`
- `Permission denied`
- `App crashed`

---

## Quick Fixes

### Fix 1: Use Xcode Directly (Most Reliable)

Flutter CLI has connection issues. Use Xcode:

1. **Open Xcode:**
   ```bash
   open ios/Runner.xcworkspace
   ```

2. **Select your iPhone** from device dropdown

3. **Click Run** (▶️)

4. **Watch the console** at the bottom for errors

**Xcode will show you exactly what's wrong!**

### Fix 2: Check if App Crashed

**On your iPhone:**
1. **Try tapping the app icon** manually
2. **Does it launch?**
   - ✅ **If YES**: App works, just Flutter connection issue
   - ❌ **If NO**: App crashed, check console

### Fix 3: Check Network/Firewall

The Dart VM Service uses a network connection. Check:

1. **iPhone and Mac on same network?**
2. **Firewall blocking connection?**
3. **Try disabling firewall temporarily**

### Fix 4: Enable Developer Mode (If Not Already)

**On your iPhone:**
1. **Settings** → **Privacy & Security** → **Developer Mode**
2. **Toggle ON**
3. **Restart** iPhone if prompted
4. **Confirm** after restart

---

## Step-by-Step Debugging

### Step 1: Check Device Console

**In Xcode:**

1. **Window** → **Devices and Simulators** (⇧⌘2)
2. Select your **iPhone**
3. Click **"Open Console"**
4. **Clear** (⌘K)
5. **Look for errors**

### Step 2: Try Manual Launch

**On your iPhone:**
1. **Find Metanoia app**
2. **Tap it** to launch manually
3. **Does it work?**
   - If yes → Flutter connection issue
   - If no → App crash, check console

### Step 3: Use Xcode Instead

**In Xcode:**

1. **Open** `ios/Runner.xcworkspace`
2. **Select iPhone** from dropdown
3. **Click Run** (▶️)
4. **Watch console** for errors

---

## Common Causes

### 1. App Crashed on Launch

**Symptoms:**
- App doesn't appear on iPhone
- Console shows crash logs

**Fix:**
- Check console for error
- Most likely: Firebase Auth not enabled
- Or: Missing permissions

### 2. Network Connection Issue

**Symptoms:**
- App is running on iPhone
- But Flutter can't connect

**Fix:**
- Use Xcode directly (more reliable)
- Or: Check firewall/network

### 3. Developer Mode Not Enabled

**Symptoms:**
- App installs but won't launch
- Certificate trust issues

**Fix:**
- Enable Developer Mode on iPhone
- Trust certificate in Settings

---

## Alternative: Use Simulator (Easier)

If device keeps having issues:

```bash
# List simulators
flutter emulators

# Launch one
flutter emulators --launch <simulator_id>

# Run
flutter run
```

**Simulators are easier to debug!**

---

## Summary

**The Issue:**
- Build succeeds ✅
- App installs ✅
- But Flutter can't connect ❌

**Most Likely:**
1. **App crashed** on launch (check console)
2. **Network issue** (use Xcode instead)
3. **Developer Mode** not enabled

**Quick Test:**
1. ✅ **Check iPhone** - Is app visible?
2. ✅ **Check console** - Any errors?
3. ✅ **Use Xcode** - More reliable

**Next Step:**
- **Open Xcode console** to see what's actually happening!







