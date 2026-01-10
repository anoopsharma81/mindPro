# Firebase Email Verification Configuration Fix

## Problem
Yahoo emails not receiving verification emails even though Firebase reports success. Other apps work fine with Yahoo.

## Root Cause
Firebase email verification needs proper configuration:
1. **Action Code Settings** - Need proper redirect URL
2. **Email Templates** - May need to be enabled/configured in Firebase Console
3. **Authorized Domains** - Firebase needs to know which domains are authorized

## Solution: Configure Firebase Email Templates

### Step 1: Configure Email Template in Firebase Console

1. Go to [Firebase Console → Authentication → Templates](https://console.firebase.google.com/project/metanoia-a3035/authentication/emails)
2. Click on **"Email address verification"**
3. Make sure it's **Enabled**
4. Configure the email:
   - **Subject**: "Verify your Metanoia account"
   - **Action URL**: This is critical - it should be your app's URL
     - For web: `https://metanoia-a3035.web.app/email-verification` or your custom domain
     - Or use: `https://metanoia-a3035.firebaseapp.com/__/auth/action`
   - **Email body**: Customize if needed
5. Click **"Save"**

### Step 2: Add Authorized Domains

1. Go to [Firebase Console → Authentication → Settings](https://console.firebase.google.com/project/metanoia-a3035/authentication/settings)
2. Scroll to **"Authorized domains"**
3. Make sure these domains are listed:
   - `localhost` (for development)
   - `metanoia-a3035.web.app`
   - `metanoia-a3035.firebaseapp.com`
   - Your custom domain (if you have one)
4. Add any missing domains
5. Click **"Save"**

### Step 3: Check Email Sending Settings

1. Go to [Firebase Console → Authentication → Settings](https://console.firebase.google.com/project/metanoia-a3035/authentication/settings)
2. Check **"Email sending"** section
3. Verify:
   - Email sending is enabled
   - Sender email is configured (default: `noreply@metanoia-a3035.firebaseapp.com`)
   - No sending limits are blocking emails

### Step 4: Test Email Delivery

1. Try sending a verification email again
2. Check Firebase Console → Authentication → Users
3. Look for your user account
4. Check if there are any error messages

## Alternative: Manual Verification (Development)

If emails still don't work, you can manually verify in Firebase Console:

1. Go to [Firebase Console → Authentication → Users](https://console.firebase.google.com/project/metanoia-a3035/authentication/users)
2. Find your user: `anu22g@yahoo.co.uk`
3. Click on the user
4. Click **"Verify email"** button (if available)
5. Or manually set `emailVerified` to `true`

## Code Changes Made

The code now:
- ✅ Configures `ActionCodeSettings` with proper redirect URL
- ✅ Uses web-appropriate settings for email verification
- ✅ Adds manual verification option in the UI
- ✅ Provides better error logging

## Testing

After configuring Firebase:

1. **Try resending verification email** in the app
2. **Check email** (including spam) - should arrive within 2-5 minutes
3. **Click the verification link** in the email
4. **App should automatically detect** verification and redirect

## If Still Not Working

1. **Check Firebase Console logs**:
   - Go to Firebase Console → Authentication → Users
   - Check for any error indicators
   
2. **Try different email provider**:
   - Gmail or Outlook work more reliably
   - Use for testing, then switch back

3. **Check Firebase project status**:
   - Make sure project is active
   - Check billing status (if applicable)
   - Verify no restrictions on email sending

4. **Contact Firebase Support**:
   - If emails are being sent but not delivered
   - Firebase can check email delivery logs

## Quick Fix: Use Manual Verification

For immediate testing:
1. Use the "Open Firebase Console" button in the app
2. Manually verify the email in Firebase Console
3. Click "I've verified my email" in the app
4. App will detect verification and proceed
