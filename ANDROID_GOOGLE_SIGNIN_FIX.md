# Android Google Sign-In Fix - ApiException: 10 (DEVELOPER_ERROR)

**Error**: `PlatformException(sign_in_failed, com.google.android.gms.common.api.ApiException: 10: , null, null)`  
**Status**: ⚠️ **Requires Firebase Console Configuration**

---

## Problem

Error code **10** is `DEVELOPER_ERROR`, which means:
- ❌ SHA-1 fingerprint not added to Firebase Console
- ❌ OAuth client not configured for Android

**Current Status**: `android/app/google-services.json` has empty `oauth_client: []` - no OAuth client configured.

---

## Solution: Add SHA-1 Fingerprint to Firebase

### Step 1: Get Your SHA-1 Fingerprint

#### Option A: Using Gradle (Recommended)

```bash
cd android
./gradlew signingReport
```

Look for output like:
```
Variant: debug
Config: debug
Store: ~/.android/debug.keystore
Alias: AndroidDebugKey
SHA1: XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX
```

#### Option B: Using Keytool (Manual)

```bash
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
```

Look for the **SHA1** line in the output.

#### Option C: Using Flutter Command

```bash
cd android
flutter build apk --debug
# Then check the build output or use gradlew signingReport
```

---

### Step 2: Add SHA-1 to Firebase Console

1. **Go to Firebase Console**:
   - https://console.firebase.google.com/project/mindclon-dev/settings/general

2. **Find Your Android App**:
   - Scroll down to "Your apps" section
   - Find the Android app: `com.example.metanoia_flutter`
   - Click the **gear icon** ⚙️ next to it

3. **Add SHA-1 Fingerprint**:
   - Click **"Add fingerprint"**
   - Paste your SHA-1 fingerprint (without colons or with colons, both work)
   - Click **"Save"**

4. **Download Updated google-services.json**:
   - After adding SHA-1, Firebase will automatically generate an OAuth client
   - Click **"Download google-services.json"**
   - Replace `android/app/google-services.json` with the new file

---

### Step 3: Verify OAuth Client is Created

After adding SHA-1 and downloading the new `google-services.json`, check that it contains an OAuth client:

```json
{
  "oauth_client": [
    {
      "client_id": "YOUR_CLIENT_ID.apps.googleusercontent.com",
      "client_type": 1,
      "android_info": {
        "package_name": "com.example.metanoia_flutter",
        "certificate_hash": "YOUR_SHA1_HASH"
      }
    }
  ]
}
```

If `oauth_client` is still empty, wait a few minutes and download again.

---

### Step 4: Rebuild and Test

```bash
# Clean build
flutter clean
cd android
./gradlew clean

# Rebuild
cd ..
flutter run -d android
```

---

## Alternative: Quick Test Without Google Sign-In

If you want to test the app without fixing Google Sign-In immediately:

1. **Use Email/Password Authentication** (already working)
2. **Disable Google Sign-In button** in the login page (if not already disabled)

The app is fully functional with email/password authentication.

---

## Troubleshooting

### Issue: SHA-1 not found

**Solution**: Create debug keystore if it doesn't exist:
```bash
keytool -genkey -v -keystore ~/.android/debug.keystore -storepass android -alias androiddebugkey -keypass android -keyalg RSA -keysize 2048 -validity 10000
```

### Issue: OAuth client still empty after adding SHA-1

**Solutions**:
1. Wait 2-5 minutes for Firebase to process
2. Download `google-services.json` again
3. Make sure you're using the correct Firebase project (`mindclon-dev`)
4. Verify package name matches: `com.example.metanoia_flutter`

### Issue: Still getting error 10 after adding SHA-1

**Check**:
1. ✅ SHA-1 fingerprint is correct (no typos)
2. ✅ Package name matches exactly: `com.example.metanoia_flutter`
3. ✅ `google-services.json` is in `android/app/` directory
4. ✅ Rebuilt the app after updating `google-services.json`
5. ✅ Google Sign-In is enabled in Firebase Console → Authentication → Sign-in method

---

## Firebase Console Checklist

- [ ] **Enable Google Sign-In Provider**:
  - Go to: Authentication → Sign-in method
  - Click "Google"
  - Toggle "Enable" to ON
  - Set support email
  - Click "Save"

- [ ] **Add SHA-1 Fingerprint**:
  - Go to: Project Settings → General
  - Find Android app
  - Add SHA-1 fingerprint
  - Download updated `google-services.json`

- [ ] **Verify OAuth Client**:
  - Check `google-services.json` has `oauth_client` array with entries
  - Should contain client_id for Android

---

## Quick Command Reference

```bash
# Get SHA-1 fingerprint
cd android
./gradlew signingReport

# Or using keytool
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android | grep SHA1

# Clean and rebuild
flutter clean
cd android && ./gradlew clean && cd ..
flutter run -d android
```

---

## Summary

**Root Cause**: SHA-1 fingerprint not configured in Firebase Console  
**Fix**: Add SHA-1 to Firebase Console → Download updated `google-services.json` → Rebuild  
**Time**: ~5 minutes

**After Fix**:
- ✅ Google Sign-In will work on Android
- ✅ OAuth client will be automatically created
- ✅ No more `ApiException: 10` error

---

**Created**: $(date)  
**For**: Android Google Sign-In configuration  
**Project**: Metanoia Flutter App

