# Fix: redirect_uri_mismatch - Exact Steps

## The Error

```
Error 400: redirect_uri_mismatch
Access blocked: This app's request is invalid
```

## Root Cause

The `google_sign_in` package on web uses the **origin** (protocol + domain) as the redirect URI. For your app, this is:
- `https://mindclon-dev.web.app` (no path, no trailing slash)

This must be **exactly** configured in Google Cloud Console.

---

## Exact Fix Steps

### Step 1: Go to Google Cloud Console

1. Go to: [Google Cloud Console - Credentials](https://console.cloud.google.com/apis/credentials?project=mindclon-dev)
2. Make sure project **mindclon-dev** is selected (top dropdown)

### Step 2: Find Your OAuth Client

1. Look for **OAuth 2.0 Client IDs** section
2. Find: `639783242016-d2vj2tl5fd3pm3jmbeqtm7uqnc21qsri`
3. Click on it to **edit**

### Step 3: Add Redirect URIs (CRITICAL - Must Match Exactly)

Under **Authorized redirect URIs**, click **"+ ADD URI"** and add these **one by one**:

1. `https://mindclon-dev.web.app` (no trailing slash, no path)
2. `https://mindclon-dev.firebaseapp.com` (no trailing slash, no path)

**Important Notes:**
- ✅ Use `https://` (not `http://`)
- ✅ No trailing slash (`/`)
- ✅ No path (just domain)
- ✅ Must match **exactly** what the app sends

### Step 4: Add JavaScript Origins

Under **Authorized JavaScript origins**, make sure you have:

1. `https://mindclon-dev.web.app`
2. `https://mindclon-dev.firebaseapp.com`

### Step 5: Save

1. Click **SAVE** at the bottom
2. **Wait 2-3 minutes** for changes to propagate

---

## Why This Specific Format?

The `google_sign_in` package on web uses:
- **Redirect URI**: Just the origin (`https://mindclon-dev.web.app`)
- **No path**: Not `/oauth2callback` or `/__/auth/handler`
- **No fragment**: The `#/login` part is not sent to server

---

## Verify Configuration

After saving, check:

1. **Authorized redirect URIs** contains:
   - ✅ `https://mindclon-dev.web.app`
   - ✅ `https://mindclon-dev.firebaseapp.com`

2. **Authorized JavaScript origins** contains:
   - ✅ `https://mindclon-dev.web.app`
   - ✅ `https://mindclon-dev.firebaseapp.com`

---

## Test After Configuration

1. **Wait 2-3 minutes** (important!)
2. **Clear browser cache** or use **incognito mode**
3. Go to: https://mindclon-dev.web.app/#/login
4. Click "Continue with Google"
5. Should work without redirect_uri_mismatch error

---

## If Still Not Working

### Debug: Check What Redirect URI is Being Sent

1. Open **Developer Tools** (F12)
2. Go to **Network** tab
3. Try Google Sign-In
4. Look for request to `accounts.google.com` or `oauth2.googleapis.com`
5. Check the `redirect_uri` parameter in the request URL
6. **Copy that exact URI** and add it to Google Cloud Console

### Common Mistakes

❌ **Wrong**: `https://mindclon-dev.web.app/` (trailing slash)
✅ **Correct**: `https://mindclon-dev.web.app` (no trailing slash)

❌ **Wrong**: `https://mindclon-dev.web.app/oauth2callback` (path)
✅ **Correct**: `https://mindclon-dev.web.app` (no path)

❌ **Wrong**: `http://mindclon-dev.web.app` (http instead of https)
✅ **Correct**: `https://mindclon-dev.web.app` (https)

---

## Summary

**The Fix:**
1. ✅ Add `https://mindclon-dev.web.app` to redirect URIs (no trailing slash, no path)
2. ✅ Add `https://mindclon-dev.firebaseapp.com` to redirect URIs
3. ✅ Add both to JavaScript origins
4. ✅ Save and wait 2-3 minutes
5. ✅ Test in incognito mode

**Time to Fix:** ~5 minutes

---

## Direct Links

- [OAuth Client Configuration](https://console.cloud.google.com/apis/credentials?project=mindclon-dev)
- [Firebase Console](https://console.firebase.google.com/project/mindclon-dev)







