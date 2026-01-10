# Email Verification Troubleshooting Guide

## Issue: Not Receiving Verification Emails

If you're not receiving verification emails, try these steps:

### 1. Check Your Spam/Junk Folder
- Firebase emails sometimes end up in spam
- Check all email folders including "Promotions" (Gmail)
- Add `noreply@metanoia-a3035.firebaseapp.com` to your contacts

### 2. Wait a Few Minutes
- Email delivery can take 1-5 minutes
- Some email providers delay delivery
- Try waiting 5 minutes before resending

### 3. Verify Email Address
- Make sure you entered the correct email address
- Check for typos in the email
- The email is shown (masked) on the verification page

### 4. Check Firebase Console Settings

#### Enable Email Templates in Firebase:
1. Go to [Firebase Console](https://console.firebase.google.com/project/metanoia-a3035/authentication/emails)
2. Navigate to **Authentication** → **Templates** tab
3. Click on **Email address verification**
4. Make sure the template is enabled
5. Customize the email template if needed
6. Click **Save**

#### Check Email Sending Limits:
- Firebase has rate limits on email sending
- If you've sent too many emails, wait 15-30 minutes
- The app will show a countdown timer if rate limited

### 5. Try Different Email Provider
- Some email providers (like corporate emails) may block Firebase emails
- Try using a personal email (Gmail, Outlook, Yahoo)
- Check if your email provider has spam filters blocking Firebase

### 6. Check Firebase Project Settings
1. Go to [Firebase Console](https://console.firebase.google.com/project/metanoia-a3035/settings/general)
2. Check that your project is not in a restricted state
3. Verify that email sending is enabled for your project

### 7. Resend Verification Email
- Use the "Resend verification email" button on the verification page
- Wait for the countdown timer (1 minute cooldown)
- Check your email again after resending

### 8. Check App Logs
- Look at the console/terminal output when sending verification
- You should see: `[INFO] Sending verification email to: your@email.com`
- If you see errors, note them down

### 9. Common Error Messages

**"Too many requests"**
- Wait 15-30 minutes before trying again
- Firebase limits email sending to prevent spam

**"Invalid email"**
- Check that your email address is correctly formatted
- Try signing up again with a different email

**"Network error"**
- Check your internet connection
- Try again when connection is stable

### 10. Alternative: Skip Email Verification (Development Only)

If you're in development and need to test without email verification:

1. Go to Firebase Console → Authentication → Users
2. Find your user account
3. Click on the user
4. Manually verify the email by clicking "Verify email"

**Note**: This is only for development. In production, users must verify their email.

### 11. Contact Support

If none of the above works:
1. Note the exact error message you see
2. Check the email address you're using
3. Check Firebase Console for any error logs
4. Contact support with:
   - Your email address (masked for privacy)
   - Error messages you see
   - Steps you've already tried

## Firebase Email Configuration

### Default Email Template
Firebase uses a default email template. You can customize it:

1. Go to Firebase Console → Authentication → Templates
2. Click "Email address verification"
3. Customize:
   - Email subject
   - Email body
   - Action URL (where users are redirected after clicking)
4. Save changes

### Email Sender
- Default sender: `noreply@metanoia-a3035.firebaseapp.com`
- You can customize this in Firebase Console → Authentication → Templates → Settings

## Testing Email Verification

### Test Checklist:
- [ ] Email arrives within 5 minutes
- [ ] Email is not in spam folder
- [ ] Clicking the link in email verifies the account
- [ ] App automatically detects verification
- [ ] User is redirected to onboarding after verification

## Still Having Issues?

1. **Check Firebase Console Logs**:
   - Go to Firebase Console → Authentication → Users
   - Check if the user account exists
   - Check if email is marked as verified

2. **Test with Different Email**:
   - Try signing up with a different email address
   - Use a well-known provider (Gmail, Outlook)

3. **Check Network/Firewall**:
   - Some networks block Firebase emails
   - Try from a different network
   - Check if your firewall is blocking Firebase

4. **Verify Firebase Project Status**:
   - Make sure your Firebase project is active
   - Check billing status (if applicable)
   - Verify project hasn't been suspended
