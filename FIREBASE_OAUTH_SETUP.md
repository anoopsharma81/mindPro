# Firebase Console OAuth Setup Guide

This guide shows you exactly what to do in Firebase Console to enable Google and Apple Sign-In.

## Prerequisites

- Access to [Firebase Console](https://console.firebase.google.com/)
- Your project: `metanoia-a3035`

---

## 1. Enable Google Sign-In

### Step 1: Navigate to Authentication

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: **metanoia-a3035**
3. In the left sidebar, click **Authentication**
4. Click on the **Sign-in method** tab (should be selected by default)

### Step 2: Enable Google Provider

1. In the list of providers, find **Google** and click on it
2. Toggle the **Enable** switch to **ON** (it will turn blue)
3. Enter a **Project support email** (this is required):
   - Use your email address or a support email for your project
   - Example: `support@yourdomain.com` or `your-email@gmail.com`
4. Click **Save**

### Step 3: Verify Google Sign-In is Enabled

- You should see a green checkmark next to "Google" in the providers list
- The status should show "Enabled"

**That's it for Google!** ✅

**Note:** The Web Client ID is already configured in your `web/index.html` file, so no additional configuration is needed.

---

## 2. Enable Apple Sign-In

### Step 1: Navigate to Authentication

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: **metanoia-a3035**
3. In the left sidebar, click **Authentication**
4. Click on the **Sign-in method** tab

### Step 2: Enable Apple Provider

1. In the list of providers, find **Apple** and click on it
2. Toggle the **Enable** switch to **ON** (it will turn blue)
3. Enter a **Project support email** (this is required):
   - Use your email address or a support email for your project
   - Example: `support@yourdomain.com` or `your-email@gmail.com`
4. Click **Save**

### Step 3: Verify Apple Sign-In is Enabled

- You should see a green checkmark next to "Apple" in the providers list
- The status should show "Enabled"

**That's it for Apple!** ✅

---

## Additional Apple Sign-In Configuration (iOS Only)

If you're deploying to iOS, you also need to configure Apple Sign-In in Apple Developer Console:

### Apple Developer Console Setup

1. Go to [Apple Developer Console](https://developer.apple.com/account/)
2. Navigate to **Certificates, Identifiers & Profiles**
3. Click on **Identifiers**
4. Select your App ID (e.g., `com.yourcompany.metanoia`)
5. Check the **Sign In with Apple** capability
6. Click **Save**

### Xcode Configuration

1. Open your project in Xcode
2. Select your app target
3. Go to **Signing & Capabilities** tab
4. Click **+ Capability**
5. Add **Sign In with Apple**

**Note:** Apple Sign-In will only work on iOS/macOS devices. On other platforms, the button will appear but may not function.

---

## Quick Checklist

### Google Sign-In
- [ ] Go to Firebase Console → Authentication → Sign-in method
- [ ] Click on "Google"
- [ ] Toggle "Enable" to ON
- [ ] Enter Project support email
- [ ] Click "Save"
- [ ] Verify green checkmark appears

### Apple Sign-In
- [ ] Go to Firebase Console → Authentication → Sign-in method
- [ ] Click on "Apple"
- [ ] Toggle "Enable" to ON
- [ ] Enter Project support email
- [ ] Click "Save"
- [ ] Verify green checkmark appears
- [ ] (iOS only) Enable in Apple Developer Console
- [ ] (iOS only) Add capability in Xcode

---

## Testing After Setup

1. **Restart your app** (hot restart may not be enough, do a full restart)
2. Go to the login or signup page
3. You should see:
   - "Continue with Google" button
   - "Continue with Apple" button
4. Click each button to test:
   - Google: Should open Google sign-in flow
   - Apple: Should open Apple sign-in flow (iOS only)

---

## Troubleshooting

### Google Sign-In Not Working

**Issue:** Google Sign-In button doesn't work or shows error

**Solutions:**
1. Verify Google is enabled in Firebase Console (green checkmark)
2. Check that Web Client ID is correct in `web/index.html`:
   - Current: `1083790628363-20bq29lpdgrjr4g74dkfrn4qv2ejjsks.apps.googleusercontent.com`
3. For web: Ensure People API is enabled in Google Cloud Console
4. Check Firebase Console → Authentication → Users to see if sign-in attempts are being logged

### Apple Sign-In Not Working

**Issue:** Apple Sign-In button doesn't work or shows error

**Solutions:**
1. Verify Apple is enabled in Firebase Console (green checkmark)
2. **iOS only:** Ensure "Sign In with Apple" capability is enabled in:
   - Apple Developer Console (for your App ID)
   - Xcode (Signing & Capabilities tab)
3. Apple Sign-In only works on iOS/macOS devices
4. Check Firebase Console → Authentication → Users to see if sign-in attempts are being logged

### General Issues

**Issue:** OAuth buttons don't appear

**Solution:** 
- Make sure you've restarted the app after enabling providers
- Check that the code changes are saved and the app is rebuilt

**Issue:** "Provider not enabled" error

**Solution:**
- Double-check that the provider is enabled in Firebase Console
- Wait a few minutes after enabling (sometimes there's a short delay)
- Restart the app

---

## Direct Links

- **Firebase Console - Authentication**: https://console.firebase.google.com/project/metanoia-a3035/authentication/providers
- **Firebase Console - Users**: https://console.firebase.google.com/project/metanoia-a3035/authentication/users
- **Apple Developer Console**: https://developer.apple.com/account/

---

## Summary

**Google Sign-In:**
1. Firebase Console → Authentication → Sign-in method → Google → Enable → Save ✅

**Apple Sign-In:**
1. Firebase Console → Authentication → Sign-in method → Apple → Enable → Save ✅
2. (iOS only) Apple Developer Console → Enable capability ✅
3. (iOS only) Xcode → Add capability ✅

That's all you need to do in Firebase Console! The code is already set up and ready to use.

