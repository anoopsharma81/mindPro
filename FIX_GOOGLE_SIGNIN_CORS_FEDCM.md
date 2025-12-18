# Fix: Google Sign-In CORS and FedCM Errors

## Errors You're Seeing

1. **CORS Error**: "Server did not send the correct CORS headers"
2. **FedCM Warning**: "Your client application uses one of the Google One Tap prompt UI status methods"
3. **Network Error**: "The fetch of the id assertion endpoint resulted in a network error: ERR_FAILED"
4. **FedCM Error**: "FedCM get() rejects with IdentityCredentialError"

## Root Cause

These errors occur because:
1. **CORS not configured** - Your domain isn't authorized in Google Cloud Console
2. **FedCM migration needed** - Google is transitioning to FedCM (Future of Federated Credential Management)
3. **OAuth consent screen** - May need proper configuration

---

## Quick Fix: Configure Authorized Domains

### Step 1: Add Authorized Domains in Google Cloud Console

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Select project: **mindclon-dev** (or project number: 639783242016)
3. Navigate to **APIs & Services** → **OAuth consent screen**
4. Scroll to **Authorized domains**
5. Click **+ ADD DOMAIN**
6. Add these domains:
   - `mindclon-dev.web.app`
   - `mindclon-dev.firebaseapp.com`
   - `web.app` (if you want all Firebase hosting domains)
   - `firebaseapp.com` (if you want all Firebase hosting domains)

### Step 2: Configure OAuth Consent Screen

1. In **OAuth consent screen**:
   - **User Type**: External (or Internal if using Google Workspace)
   - **App name**: Metanoia
   - **User support email**: Your email
   - **Developer contact information**: Your email
   - **Scopes**: Make sure `email`, `profile`, `openid` are added
2. Click **SAVE AND CONTINUE**

### Step 3: Add Authorized JavaScript Origins

1. Go to **APIs & Services** → **Credentials**
2. Find your **Web Client ID**: `639783242016-d2vj2tl5fd3pm3jmbeqtm7uqnc21qsri`
3. Click on it to edit
4. Under **Authorized JavaScript origins**, add:
   - `https://mindclon-dev.web.app`
   - `https://mindclon-dev.firebaseapp.com`
5. Under **Authorized redirect URIs**, add:
   - `https://mindclon-dev.web.app`
   - `https://mindclon-dev.firebaseapp.com`
6. Click **SAVE**

---

## Fix FedCM Warnings (Optional - Future-Proofing)

The FedCM warnings are informational. Google is transitioning to FedCM, but the current implementation still works.

### To Future-Proof (Optional):

1. The `google_sign_in` package will eventually support FedCM natively
2. For now, the warnings are safe to ignore
3. When the package updates, we'll migrate automatically

---

## Verify Configuration

### Check 1: Authorized Domains
- ✅ `mindclon-dev.web.app` is in authorized domains
- ✅ `mindclon-dev.firebaseapp.com` is in authorized domains

### Check 2: OAuth Client
- ✅ JavaScript origins include your domains
- ✅ Redirect URIs include your domains
- ✅ OAuth consent screen is configured

### Check 3: Test Sign-In
1. Go to: https://mindclon-dev.web.app/#/login
2. Click "Continue with Google"
3. Should work without CORS errors

---

## If Errors Persist

### Check Browser Console
1. Open Developer Tools (F12)
2. Go to **Network** tab
3. Try Google Sign-In
4. Look for failed requests (red)
5. Check the **Response Headers** for CORS errors

### Common Issues

**Issue**: "CORS policy: No 'Access-Control-Allow-Origin' header"
- **Fix**: Add domain to Authorized JavaScript origins (Step 3 above)

**Issue**: "ERR_FAILED" network error
- **Fix**: Check that OAuth consent screen is published (not in testing mode if needed)

**Issue**: FedCM errors
- **Fix**: These are warnings - functionality still works. Will be fixed when package migrates.

---

## Summary

**Critical Fixes:**
1. ✅ Add authorized domains in OAuth consent screen
2. ✅ Add JavaScript origins in OAuth client
3. ✅ Add redirect URIs in OAuth client

**Optional:**
- FedCM warnings are informational (safe to ignore for now)
- Noto fonts added for better character support

**Time to Fix:** ~5 minutes

---

## Direct Links

- [OAuth Consent Screen](https://console.cloud.google.com/apis/credentials/consent?project=mindclon-dev)
- [Credentials (OAuth Client)](https://console.cloud.google.com/apis/credentials?project=mindclon-dev)
- [APIs & Services](https://console.cloud.google.com/apis?project=mindclon-dev)







