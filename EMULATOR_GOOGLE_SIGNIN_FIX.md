# Android Emulator Google Sign-In Fix

**Error**: `ApiException: 10 (DEVELOPER_ERROR)` on Android Emulator  
**Status**: ⚠️ **Requires Firebase Console Configuration**

---

## Quick Fix (5 minutes)

### Step 1: Get SHA-1 Fingerprint

#### Option A: Using Android Studio (Easiest)

1. Open Android Studio
2. Open your project: `/Users/gbc/code/mindPro`
3. Click **Gradle** tab (right side)
4. Navigate: `metanoia_flutter` → `android` → `Tasks` → `android` → `signingReport`
5. Double-click `signingReport`
6. Look for output in **Run** tab:
   ```
   Variant: debug
   Config: debug
   SHA1: XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX
   ```
7. **Copy the SHA1 value** (with colons)

#### Option B: Using Terminal (if Java is available)

```bash
cd /Users/gbc/code/mindPro/android
./gradlew signingReport
```

Look for SHA1 in the output.

#### Option C: Using Keytool (if Java is in PATH)

```bash
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android | grep SHA1
```

---

### Step 2: Add SHA-1 to Firebase Console

1. **Go to Firebase Console**:
   - https://console.firebase.google.com/project/mindclon-dev/settings/general

2. **Find Your Android App**:
   - Scroll to "Your apps" section
   - Find: `com.example.metanoia_flutter`
   - Click **gear icon** ⚙️

3. **Add SHA-1**:
   - Click **"Add fingerprint"**
   - Paste SHA-1 (with or without colons)
   - Click **"Save"**

4. **Wait 1-2 minutes** for Firebase to process

5. **Download Updated Config**:
   - Click **"Download google-services.json"**
   - Replace `android/app/google-services.json`

---

### Step 3: Verify OAuth Client

Open `android/app/google-services.json` and check:

```json
{
  "oauth_client": [
    {
      "client_id": "YOUR_CLIENT_ID.apps.googleusercontent.com",
      "client_type": 1,
      "android_info": {
        "package_name": "com.example.metanoia_flutter",
        "certificate_hash": "YOUR_SHA1"
      }
    }
  ]
}
```

If `oauth_client` is still empty `[]`, wait a few more minutes and download again.

---

### Step 4: Rebuild App

```bash
flutter clean
cd android && ./gradlew clean && cd ..
flutter run -d emulator-5554
```

---

## Verify Google Sign-In is Enabled

1. Go to: https://console.firebase.google.com/project/mindclon-dev/authentication/providers
2. Click **"Google"** provider
3. Ensure **"Enable"** is toggled ON
4. Set support email
5. Click **"Save"**

---

## Alternative: Use Email/Password (Works Now)

While fixing Google Sign-In, you can use **Email/Password authentication** which works immediately:

1. Click **"Sign up"** in the app
2. Enter email and password
3. Sign in works perfectly

---

## Troubleshooting

### Issue: Can't find SHA-1

**Solution**: Use Android Studio Gradle panel (Option A above) - it's the most reliable.

### Issue: OAuth client still empty after adding SHA-1

**Solutions**:
1. Wait 3-5 minutes (Firebase needs time to process)
2. Download `google-services.json` again
3. Verify you're using the correct Firebase project: `mindclon-dev`
4. Check package name matches: `com.example.metanoia_flutter`

### Issue: Still getting error 10

**Checklist**:
- [ ] SHA-1 added to Firebase Console
- [ ] Downloaded new `google-services.json`
- [ ] Rebuilt app (`flutter clean` then `flutter run`)
- [ ] Google Sign-In enabled in Firebase Console
- [ ] Package name matches exactly

---

## Quick Reference

**Firebase Console**: https://console.firebase.google.com/project/mindclon-dev/settings/general  
**Authentication Settings**: https://console.firebase.google.com/project/mindclon-dev/authentication/providers  
**SHA-1 Script**: Run `./get_sha1.sh` (if Java is available)

---

## Summary

**Root Cause**: SHA-1 fingerprint not in Firebase Console  
**Fix Time**: ~5 minutes  
**Steps**: Get SHA-1 → Add to Firebase → Download config → Rebuild

**After Fix**: Google Sign-In will work on emulator and physical devices! ✅

---

**Created**: $(date)  
**For**: Android Emulator Google Sign-In







