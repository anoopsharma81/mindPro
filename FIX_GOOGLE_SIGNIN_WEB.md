# Fix: Google Sign-In Web - Invalid Credential Error

## The Problem

```
[firebase_auth/invalid-credential] Invalid Idp Response: access_token audience is not for this project
```

**The web OAuth client ID doesn't match your Firebase project.**

---

## Root Cause

The web client ID in `web/index.html` is:
```
1083790628363-20bq29lpdgrjr4g74dkfrn4qv2ejjsks.apps.googleusercontent.com
```

But your Firebase project number is `639783242016` (from iOS config).

**The client ID should start with `639783242016-...` not `1083790628363-...`**

---

## Quick Fix: Get Correct Web Client ID

### Step 1: Get Web Client ID from Firebase Console

1. **Go to Firebase Console:**
   - https://console.firebase.google.com/project/mindclon-dev/settings/general

2. **Scroll to "Your apps" section**

3. **Find your Web app** (or create one if it doesn't exist)

4. **Copy the Web Client ID**
   - Should look like: `639783242016-xxxxxxxxxxxxx.apps.googleusercontent.com`
   - Should start with `639783242016-` (your project number)

### Step 2: Update web/index.html

Replace the client ID in `web/index.html` line 38:

```html
<!-- Change from: -->
<meta name="google-signin-client_id" content="1083790628363-20bq29lpdgrjr4g74dkfrn4qv2ejjsks.apps.googleusercontent.com">

<!-- To: -->
<meta name="google-signin-client_id" content="639783242016-YOUR_ACTUAL_WEB_CLIENT_ID.apps.googleusercontent.com">
```

### Step 3: Restart the App

```bash
# Hot restart (press 'R' in terminal)
# Or full restart:
flutter run
```

---

## Alternative: Create New Web App in Firebase

If you don't have a Web app configured:

1. **Firebase Console** → **Project Settings** → **General**
2. **Scroll to "Your apps"**
3. **Click "Add app"** → **Web** (</> icon)
4. **Register app:**
   - App nickname: `Metanoia Web`
   - Click **"Register app"**
5. **Copy the config:**
   - Look for **"Web Client ID"** in the config
   - Should be: `639783242016-xxxxx.apps.googleusercontent.com`
6. **Add to `web/index.html`** (line 38)

---

## Verify Configuration

### Check Firebase Project Settings:

1. **Firebase Console** → **Project Settings** → **General**
2. **Project ID**: Should be `mindclon-dev`
3. **Project number**: Should be `639783242016`

### Check OAuth Clients:

1. **Google Cloud Console:**
   - https://console.cloud.google.com/apis/credentials?project=mindclon-dev
2. **Look for OAuth 2.0 Client IDs:**
   - Should see one for **Web** starting with `639783242016-`
   - Should see one for **iOS** starting with `639783242016-`

---

## Why This Happens

- **Different projects**: The old client ID (`1083790628363-...`) is from a different Firebase/Google Cloud project
- **Mismatch**: Firebase Auth expects tokens from the same project
- **Web vs iOS**: Web and iOS can use different client IDs, but they must be from the same Firebase project

---

## Summary

**The Fix:**
1. ✅ Get correct Web Client ID from Firebase Console
2. ✅ Update `web/index.html` with correct client ID
3. ✅ Restart app

**The client ID must start with `639783242016-` to match your Firebase project!**

---

## Quick Check

After fixing, the client ID in `web/index.html` should:
- ✅ Start with `639783242016-` (your project number)
- ✅ End with `.apps.googleusercontent.com`
- ✅ Match the Web Client ID in Firebase Console

**Then Google Sign-In will work!** ✅







