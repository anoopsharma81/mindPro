# OAuth Authentication Setup Guide

This guide explains how to configure Google, Facebook, and Apple sign-in for the Metanoia app.

## Overview

The app now supports multiple authentication methods:
- ✅ Email/Password (already configured)
- ✅ Google Sign-In
- ✅ Facebook Sign-In
- ✅ Apple Sign-In

## 1. Firebase Console Configuration

### Enable Authentication Providers

1. Go to [Firebase Console](https://console.firebase.google.com/project/metanoia-a3035/authentication/providers)

2. **Enable Email/Password** (if not already enabled):
   - Click "Email/Password"
   - Toggle "Enable" ON
   - Click "Save"

3. **Enable Google Sign-In**:
   - Click "Google"
   - Toggle "Enable" ON
   - Enter your support email
   - Click "Save"
   - Note: The Web Client ID is already configured in `web/index.html`

4. **Enable Facebook Sign-In**:
   - Click "Facebook"
   - Toggle "Enable" ON
   - You'll need to add your Facebook App ID and App Secret (see Facebook setup below)
   - Enter your support email
   - Click "Save"

5. **Enable Apple Sign-In**:
   - Click "Apple"
   - Toggle "Enable" ON
   - Enter your support email
   - Click "Save"
   - Note: Apple Sign-In requires additional configuration in Apple Developer Console

## 2. Facebook Developer Console Setup

### Create Facebook App

1. Go to [Facebook for Developers](https://developers.facebook.com/)
2. Click "My Apps" → "Create App"
3. Select "Consumer" as the app type
4. Fill in app details:
   - App Name: Metanoia
   - App Contact Email: (your email)
   - Click "Create App"

### Configure Facebook App

1. **Get App ID and Client Token**:
   - Go to Settings → Basic
   - Copy your "App ID"
   - Copy your "App Secret" (click "Show" to reveal)
   - Copy your "Client Token"

2. **Add Facebook Login Product**:
   - Go to "Add Product" → Find "Facebook Login" → Click "Set Up"
   - Choose "Web" as the platform
   - Add your site URL (e.g., `https://your-domain.com`)

3. **Configure OAuth Redirect URIs**:
   - Go to Facebook Login → Settings
   - Add Valid OAuth Redirect URIs:
     - `https://metanoia-a3035.firebaseapp.com/__/auth/handler`
     - `https://your-domain.com/__/auth/handler` (if using custom domain)

4. **Add Platform Configurations**:
   
   **For iOS:**
   - Go to Settings → Basic → Add Platform → iOS
   - Bundle ID: (your iOS bundle ID, e.g., `com.yourcompany.metanoia`)
   - iPhone Store ID: (optional)
   
   **For Android:**
   - Go to Settings → Basic → Add Platform → Android
   - Package Name: (your Android package name, e.g., `com.yourcompany.metanoia`)
   - Class Name: `com.yourcompany.metanoia.MainActivity`
   - Key Hashes: (generate using: `keytool -exportcert -alias androiddebugkey -keystore ~/.android/debug.keystore | openssl sha1 -binary | openssl base64`)

### Update App Configuration Files

1. **iOS (`ios/Runner/Info.plist`)**:
   - Replace `YOUR_FACEBOOK_APP_ID` with your Facebook App ID
   - Replace `YOUR_FACEBOOK_CLIENT_TOKEN` with your Facebook Client Token
   - Replace `fbYOUR_FACEBOOK_APP_ID` in URL schemes with `fb[YOUR_APP_ID]`

2. **Android (`android/app/src/main/res/values/strings.xml`)**:
   - Replace `YOUR_FACEBOOK_APP_ID` with your Facebook App ID
   - Replace `YOUR_FACEBOOK_CLIENT_TOKEN` with your Facebook Client Token

3. **Web (`web/index.html`)**:
   - Replace `YOUR_FACEBOOK_APP_ID` with your Facebook App ID (in both meta tag and script)

4. **Firebase Console**:
   - Go to Authentication → Sign-in method → Facebook
   - Enter your Facebook App ID
   - Enter your Facebook App Secret
   - Click "Save"

## 3. Apple Sign-In Setup (iOS/macOS only)

### Apple Developer Console

1. Go to [Apple Developer Console](https://developer.apple.com/account/)
2. Navigate to Certificates, Identifiers & Profiles
3. Select your App ID
4. Enable "Sign In with Apple" capability
5. Save changes

### Firebase Console

1. Go to Authentication → Sign-in method → Apple
2. Enable Apple Sign-In
3. Configure OAuth client ID and secret (if using custom OAuth flow)

### iOS Configuration

The app already includes Apple Sign-In configuration. Make sure:
- Your iOS bundle ID matches the one in Apple Developer Console
- "Sign In with Apple" capability is enabled in Xcode

## 4. Testing OAuth Sign-In

### Test Each Provider

1. **Google Sign-In**:
   - Click "Continue with Google" on login/signup page
   - Should open Google sign-in flow
   - After successful sign-in, should redirect to dashboard

2. **Facebook Sign-In**:
   - Click "Continue with Facebook" on login/signup page
   - Should open Facebook sign-in flow
   - After successful sign-in, should redirect to dashboard

3. **Apple Sign-In**:
   - Click "Continue with Apple" on login/signup page
   - Should open Apple sign-in flow (iOS/macOS only)
   - After successful sign-in, should redirect to dashboard

### Troubleshooting

**Google Sign-In Issues:**
- Ensure People API is enabled in Google Cloud Console
- Check that Web Client ID is correct in `web/index.html`
- Verify Google Sign-In is enabled in Firebase Console

**Facebook Sign-In Issues:**
- Verify Facebook App ID is correct in all configuration files
- Check OAuth Redirect URIs in Facebook Developer Console
- Ensure Facebook Login product is added to your Facebook app
- Verify App ID and App Secret in Firebase Console match Facebook Developer Console

**Apple Sign-In Issues:**
- Ensure "Sign In with Apple" capability is enabled in Apple Developer Console
- Verify bundle ID matches in Xcode and Apple Developer Console
- Check that Apple Sign-In is enabled in Firebase Console

## 5. Production Checklist

Before deploying to production:

- [ ] All OAuth providers enabled in Firebase Console
- [ ] Facebook App ID and Client Token updated in all config files
- [ ] Facebook App Secret added to Firebase Console
- [ ] OAuth Redirect URIs configured for production domain
- [ ] Tested Google Sign-In on all platforms
- [ ] Tested Facebook Sign-In on all platforms
- [ ] Tested Apple Sign-In on iOS
- [ ] Error handling tested for each provider
- [ ] Profile creation verified for OAuth users

## 6. Security Notes

- Never commit Facebook App Secret to version control
- Use environment variables for sensitive credentials in production
- Regularly rotate OAuth credentials
- Monitor authentication logs in Firebase Console
- Set up proper OAuth redirect URI validation

## Support

For issues or questions:
- Check Firebase Console authentication logs
- Review Facebook Developer Console app insights
- Check app logs for authentication errors
- Verify all configuration files are updated correctly

