# Fix: Google People API Error

## The Problem

```
Error accessing Google People API
uri=https://content-people.googleapis.com/v1/people/me
```

**Google Sign-In is trying to fetch user profile info, but the People API isn't enabled.**

---

## Quick Fix: Enable People API (2 minutes)

### Step 1: Go to Google Cloud Console

**Direct Link:**
https://console.cloud.google.com/apis/library/people.googleapis.com?project=mindclon-dev

**Or manually:**
1. Go to: https://console.cloud.google.com/
2. Select project: **mindclon-dev**
3. Go to **APIs & Services** → **Library**
4. Search for **"People API"**

### Step 2: Enable People API

1. **Click on "People API"** in the search results
2. **Click "ENABLE"** button
3. **Wait ~30 seconds** for it to activate

### Step 3: Restart App

```bash
# Hot restart (press 'R' in terminal)
# Or full restart:
flutter run
```

---

## Why This Happens

Google Sign-In needs the **People API** to fetch:
- User's name
- User's email
- User's profile photo

Without it enabled, Google Sign-In can authenticate but can't fetch profile information.

---

## Alternative: Disable Profile Fetching (Not Recommended)

If you don't want to enable People API, you can modify the Google Sign-In to not request profile info:

**In `lib/services/auth_service.dart`:**

```dart
final GoogleSignIn _googleSignIn = GoogleSignIn(
  scopes: ['email'], // Remove 'profile' to avoid People API
  signInOption: SignInOption.standard,
);
```

**But this means you won't get:**
- User's name
- User's profile photo

**Recommendation:** Just enable People API - it's free and takes 30 seconds!

---

## Verify It's Enabled

1. **Google Cloud Console** → **APIs & Services** → **Enabled APIs**
2. **Look for "People API"** in the list
3. Should show **"Enabled"** status

---

## Summary

**The Issue:**
- Google Sign-In needs People API to fetch profile info
- People API not enabled in Google Cloud Console

**The Fix:**
1. ✅ Enable People API in Google Cloud Console
2. ✅ Wait 30 seconds for activation
3. ✅ Restart app

**Direct Link:**
https://console.cloud.google.com/apis/library/people.googleapis.com?project=mindclon-dev

**After enabling, Google Sign-In will work completely!** ✅







