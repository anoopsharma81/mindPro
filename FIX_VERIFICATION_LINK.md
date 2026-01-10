# Fix Email Verification Link Issue

## Problem
Email verification link points to `metanoia-a3035.web.app/email-verification` but app is deployed to `mindclon-dev.web.app`.

## Quick Fix (2 options)

### Option 1: Update Firebase Email Template (Recommended)

1. Go to [Firebase Console → Authentication → Templates](https://console.firebase.google.com/project/mindclon-dev/authentication/emails)
2. Click **"Email address verification"**
3. Find the **"Action URL"** field
4. Change it to: `https://mindclon-dev.web.app/email-verification`
5. Click **"Save"**

**Then**: Request a new verification email - it will have the correct URL.

### Option 2: Manual Verification (Immediate)

Since you already have the email, you can verify manually:

1. Go directly to: **https://mindclon-dev.web.app/email-verification**
2. Click **"I've verified my email"** button
3. The app will check your verification status automatically

**OR** manually verify in Firebase Console:
1. Go to [Firebase Console → Authentication → Users](https://console.firebase.google.com/project/mindclon-dev/authentication/users)
2. Find your user account
3. Click on the user
4. Click **"Verify email"** button (if available)

## Why This Happened

- Old email was sent with URL: `metanoia-a3035.web.app` (doesn't exist)
- App is actually deployed to: `mindclon-dev.web.app` (correct)
- Firebase email template needs to be updated to use correct URL

## After Fixing

New verification emails will have the correct URL and work immediately.
