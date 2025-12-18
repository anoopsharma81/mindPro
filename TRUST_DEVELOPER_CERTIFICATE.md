# Fix: Developer App Certificate Not Trusted

## The Problem

```
The Developer App Certificate is not trusted.
Unable to launch com.metanoia.flutter.v2 because it has an invalid code signature, 
inadequate entitlements or its profile has not been explicitly trusted by the user.
```

**The app installed, but iOS won't launch it because the developer certificate isn't trusted.**

---

## Quick Fix: Trust Certificate on iPhone (1 minute)

### Step 1: On Your iPhone

1. **Unlock** your iPhone
2. Go to **Settings** → **General** → **VPN & Device Management**
   - (On older iOS versions, it might be **"Device Management"** or **"Profiles & Device Management"**)

### Step 2: Find Your Developer Profile

1. **Look for a section** called **"Developer App"** or **"Enterprise App"**
2. **You should see** your developer profile (your name/email or "Apple Development")
3. **Tap on it**

### Step 3: Trust the Certificate

1. **Tap "Trust [Your Name]"** or **"Trust Apple Development"**
2. **Confirm** by tapping **"Trust"** again in the popup
3. **Enter your passcode** if prompted

### Step 4: Try Running Again

**In Xcode:**
1. Click **Run** (▶️) again
2. Should work now! ✅

---

## If You Don't See the Profile

### Option 1: Delete App and Reinstall

1. **On your iPhone:**
   - Find the **Metanoia** app
   - **Long press** → **Delete App**
   - Confirm deletion

2. **In Xcode:**
   - **Product** → **Clean Build Folder** (⇧⌘K)
   - Click **Run** (▶️) again
   - The profile should appear after installation

### Option 2: Check Code Signing in Xcode

1. **In Xcode:**
   - **Runner** → **Signing & Capabilities**
   - Make sure:
     - ✅ **"Automatically manage signing"** is checked
     - ✅ **Team** is selected (your Apple ID)
     - ✅ **No red error messages**

2. **If you see errors:**
   - Uncheck and re-check **"Automatically manage signing"**
   - Select your Team again
   - Wait for provisioning profile to regenerate

---

## Step-by-Step Visual Guide

### On iPhone:

```
Settings
  └─ General
      └─ VPN & Device Management
          └─ Developer App
              └─ [Your Name/Email]
                  └─ Trust [Your Name]
                      └─ Trust (confirm)
```

---

## Common Issues

### Issue 1: "VPN & Device Management" Not Visible

**Solution:**
- The profile only appears **after** you try to install an app
- Try running from Xcode first
- Then check Settings

### Issue 2: Profile Appears But Can't Trust

**Solution:**
- Make sure your iPhone is **unlocked**
- Enter your **passcode** when prompted
- Try restarting your iPhone

### Issue 3: Profile Keeps Disappearing

**Solution:**
- Delete the app from iPhone
- In Xcode: **Product** → **Clean Build Folder** (⇧⌘K)
- Rebuild and install
- Trust the profile immediately after installation

---

## Alternative: Use Simulator (No Trusting Needed)

If you just want to test quickly:

```bash
# List simulators
flutter emulators

# Launch one
flutter emulators --launch <simulator_id>

# Run
flutter run
```

**Simulators don't require certificate trusting!**

---

## Summary

**The Issue:**
- Developer certificate not trusted on iPhone
- iOS blocks app launch for security

**The Fix:**
1. ✅ **Settings** → **General** → **VPN & Device Management**
2. ✅ **Find your developer profile**
3. ✅ **Tap it** → **Trust [Your Name]**
4. ✅ **Confirm** by tapping **"Trust"** again
5. ✅ **Run from Xcode** again

**After trusting, the app will launch!** ✅

---

## Quick Checklist

- [ ] iPhone unlocked
- [ ] Settings → General → VPN & Device Management
- [ ] Found developer profile
- [ ] Tapped "Trust [Your Name]"
- [ ] Confirmed by tapping "Trust" again
- [ ] Entered passcode if prompted
- [ ] Tried running from Xcode again

**That's it!** 🎯







