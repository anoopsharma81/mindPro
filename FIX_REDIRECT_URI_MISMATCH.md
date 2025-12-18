# Fix: Error 400: redirect_uri_mismatch

## The Error

```
Error 400: redirect_uri_mismatch
Access blocked: This app's request is invalid
```

## Root Cause

The redirect URI in your Google OAuth client doesn't match what the app is sending. Google Sign-In on web uses a specific redirect URI format.

---

## Quick Fix: Update OAuth Client Configuration

### Step 1: Go to Google Cloud Console

1. Go to: [Google Cloud Console - Credentials](https://console.cloud.google.com/apis/credentials?project=mindclon-dev)
2. Find your **Web Client ID**: `639783242016-d2vj2tl5fd3pm3jmbeqtm7uqnc21qsri`
3. Click on it to **edit**

### Step 2: Add Correct Redirect URIs

Under **Authorized redirect URIs**, you need to add:

**For Firebase Hosting:**
- `https://mindclon-dev.web.app/__/auth/handler`
- `https://mindclon-dev.firebaseapp.com/__/auth/handler`

**For Google Sign-In Web SDK:**
- `https://mindclon-dev.web.app`
- `https://mindclon-dev.firebaseapp.com`
- `http://localhost` (for local development)
- `http://localhost:3000` (if testing locally)

**Important:** The `/__/auth/handler` path is used by Firebase Auth for web OAuth callbacks.

### Step 3: Add JavaScript Origins

Under **Authorized JavaScript origins**, make sure you have:

- `https://mindclon-dev.web.app`
- `https://mindclon-dev.firebaseapp.com`
- `http://localhost` (for local development)
- `http://localhost:3000` (if testing locally)

### Step 4: Save

Click **SAVE** and wait 1-2 minutes for changes to propagate.

---

## Alternative: Use Firebase Auth Domain

If the above doesn't work, try using Firebase's auth domain:

1. Go to [Firebase Console](https://console.firebase.google.com/project/mindclon-dev/authentication/providers)
2. Click on **Google** provider
3. Note the **Authorized domains** section
4. Make sure `mindclon-dev.web.app` is listed
5. The redirect URI might be: `https://mindclon-dev.firebaseapp.com/__/auth/handler`

---

## Common Redirect URI Formats

For **Firebase Auth Web**:
- `https://YOUR-PROJECT.web.app/__/auth/handler`
- `https://YOUR-PROJECT.firebaseapp.com/__/auth/handler`

For **Google Sign-In Web SDK** (direct):
- `https://YOUR-DOMAIN`
- `http://localhost` (development)

---

## Verify Configuration

After updating:

1. **Wait 1-2 minutes** for changes to propagate
2. **Clear browser cache** or use incognito mode
3. **Test Google Sign-In** at: https://mindclon-dev.web.app/#/login
4. **Check browser console** for any remaining errors

---

## If Still Not Working

### Check What Redirect URI is Being Sent

1. Open **Developer Tools** (F12)
2. Go to **Network** tab
3. Try Google Sign-In
4. Look for the OAuth request
5. Check the `redirect_uri` parameter in the request
6. Make sure that exact URI is in your OAuth client configuration

### Debug Steps

1. Check browser console for the exact redirect URI being used
2. Compare it with what's configured in Google Cloud Console
3. They must match **exactly** (including protocol, domain, and path)

---

## Summary

**The Fix:**
1. ✅ Add `/__/auth/handler` redirect URIs to OAuth client
2. ✅ Add your domain as JavaScript origin
3. ✅ Save and wait 1-2 minutes
4. ✅ Test again

**Time to Fix:** ~3 minutes

---

## Direct Links

- [OAuth Client Configuration](https://console.cloud.google.com/apis/credentials?project=mindclon-dev)
- [Firebase Auth Settings](https://console.firebase.google.com/project/mindclon-dev/authentication/providers)







