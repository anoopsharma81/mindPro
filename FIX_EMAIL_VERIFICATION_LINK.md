# 🔧 Fix Email Verification Link - Step by Step

## Problem
Email verification link shows "Site Not Found" because it points to the wrong Firebase project URL.

## Root Cause
The Firebase email template in the console has a hardcoded URL that overrides our code settings.

## ✅ Solution: Update Firebase Email Template (2 minutes)

### Step 1: Open Firebase Console
1. Go to: **https://console.firebase.google.com/project/mindclon-dev/authentication/emails**
2. Make sure you're in the **`mindclon-dev`** project (check the project name at the top)

### Step 2: Update Email Verification Template
1. Click on **"Email address verification"** template
2. Scroll down to find **"Action URL"** or **"Continue URL"** field
3. **Current value** (wrong): Probably `https://metanoia-a3035.web.app/email-verification` or similar
4. **Change it to**: `https://mindclon-dev.web.app/email-verification`
5. Click **"Save"**

### Step 3: Verify Authorized Domains
1. Go to: **https://console.firebase.google.com/project/mindclon-dev/authentication/settings**
2. Scroll to **"Authorized domains"** section
3. Make sure these are listed:
   - ✅ `localhost` (for development)
   - ✅ `mindclon-dev.web.app`
   - ✅ `mindclon-dev.firebaseapp.com`
4. If any are missing, click **"Add domain"** and add them
5. Click **"Save"**

### Step 4: Request New Verification Email
1. Go to your app: **https://mindclon-dev.web.app/email-verification**
2. Click **"Resend verification email"**
3. Wait 2-5 minutes for the email
4. The new email will have the correct URL: `https://mindclon-dev.web.app/email-verification`

## 🎯 Quick Test
After updating the template:
1. Request a new verification email
2. Check the link in the email - it should point to `mindclon-dev.web.app`
3. Click the link - it should work!

## 📸 Visual Guide

### Where to Find Action URL:
```
Firebase Console
  → Authentication
    → Templates
      → Email address verification
        → Action URL field (scroll down)
```

### What to Change:
- ❌ **Wrong**: `https://metanoia-a3035.web.app/email-verification`
- ✅ **Correct**: `https://mindclon-dev.web.app/email-verification`

## ⚠️ Important Notes

1. **Old emails won't work**: Emails sent before updating the template will still have the wrong URL
2. **Request new email**: You must request a new verification email after updating the template
3. **Code is correct**: The code already uses the correct URL, but the template overrides it
4. **Template takes precedence**: Firebase email templates override `ActionCodeSettings` in code

## 🔍 Verify It's Fixed

After updating:
1. Request a new verification email
2. Open the email
3. Right-click the verification link → "Copy link address"
4. Check if it contains `mindclon-dev.web.app`
5. If yes → ✅ Fixed!
6. If no → The template wasn't saved correctly, try again

## 🆘 Still Not Working?

If the link still doesn't work after updating the template:

1. **Check the actual link in the email**:
   - Right-click the button → "Inspect" or "Copy link"
   - Verify it says `mindclon-dev.web.app`

2. **Try manual verification**:
   - Go to: https://mindclon-dev.web.app/email-verification
   - Click "I've verified my email"
   - Or use Firebase Console to manually verify

3. **Check Firebase project**:
   - Make sure you're in `mindclon-dev` project (not `metanoia-a3035`)
   - Verify the app is deployed to `mindclon-dev.web.app`

## ✅ Success Checklist

- [ ] Updated email template Action URL to `https://mindclon-dev.web.app/email-verification`
- [ ] Saved the template
- [ ] Verified authorized domains include `mindclon-dev.web.app`
- [ ] Requested a new verification email
- [ ] New email link points to `mindclon-dev.web.app`
- [ ] Clicking the link works (no "Site Not Found")
