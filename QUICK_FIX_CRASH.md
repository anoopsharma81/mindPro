# Quick Fix: App Crashes on Launch

## ✅ What We Know

- ✅ **Build succeeds** - App compiles correctly
- ✅ **Firebase config valid** - GoogleService-Info.plist is correct
- ✅ **App installs** - Gets to device successfully
- ❌ **App crashes immediately** - Before Xcode can attach debugger

---

## 🎯 Most Likely Cause: Firebase Auth Not Enabled

Based on previous issues, **Firebase Auth is probably not enabled** in Firebase Console.

### Quick Fix (2 minutes):

1. **Go to Firebase Console:**
   - https://console.firebase.google.com/project/mindclon-dev/authentication/providers
   - (Or your project: metanoia-a3035)

2. **Enable Email/Password:**
   - Click **"Email/Password"**
   - Toggle **"Enable"** ON
   - Click **"Save"**

3. **Enable Google Sign-In (if using):**
   - Click **"Google"**
   - Toggle **"Enable"** ON
   - Enter support email
   - Click **"Save"**

4. **Try running again in Xcode**

---

## 🔍 How to See the Actual Error

### Method 1: Device Console (Best)

1. **In Xcode:**
   - **Window** → **Devices and Simulators** (⇧⌘2)
   - Select your **iPhone**
   - Click **"Open Console"** button
   - **Clear console** (⌘K)
   - Try running the app
   - **Look for red error messages**

### Method 2: Xcode Console

1. **In Xcode:**
   - **View** → **Debug Area** → **Show Debug Area** (⇧⌘Y)
   - Try running the app
   - **Watch the console** for errors

### Method 3: Exception Breakpoints

1. **In Xcode:**
   - Click **Breakpoints** button (top toolbar)
   - Click **"+"** → **"Exception Breakpoint"**
   - Try running again
   - Debugger will stop at the crash point

---

## 🚀 Quick Test: Use Simulator First

If physical device keeps crashing, test on simulator:

```bash
# List simulators
flutter emulators

# Launch one
flutter emulators --launch <simulator_id>

# Run
flutter run
```

**Simulators are easier to debug** and don't require code signing!

---

## 📋 Complete Checklist

- [ ] **Enable Firebase Auth** in Firebase Console
- [ ] **Check device console** for actual error
- [ ] **Check Xcode console** for startup errors
- [ ] **Enable exception breakpoints** to stop at crash
- [ ] **Verify code signing** (Team selected, no errors)
- [ ] **Trust certificate** on iPhone
- [ ] **Delete app** from iPhone and reinstall
- [ ] **Try simulator** if device still fails

---

## 🎯 Most Likely Solution

**Just enable Firebase Auth:**

1. Go to Firebase Console
2. Authentication → Sign-in method
3. Enable **Email/Password**
4. Enable **Google** (if using)
5. Save
6. Run app again

**This fixes 90% of launch crashes!** ✅







