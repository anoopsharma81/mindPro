# 🍎 Apple Sign-In Implementation Plan

## Current Status

### ✅ Already Implemented
- **Code**: `signInWithApple()` method exists in `lib/services/auth_service.dart` (lines 120-143)
- **UI**: Apple Sign-In button exists in login page (lines 305-314) and signup page
- **Package**: `sign_in_with_apple: ^6.1.3` in `pubspec.yaml`
- **Firebase Integration**: Uses Firebase Auth with Apple OAuth provider

### ⚠️ Needs Configuration
- **Firebase Console**: Enable Apple Sign-In provider
- **iOS**: Add Sign In with Apple capability (entitlements)
- **Android**: Configure Apple Sign-In (works on Android too!)
- **Web**: Configure Apple Sign-In for web (optional)

---

## Implementation Steps

### Phase 1: Firebase Console Configuration (5 minutes)

#### Step 1: Enable Apple Sign-In in Firebase
1. Go to [Firebase Console](https://console.firebase.google.com/project/metanoia-a3035/authentication/providers)
2. Click **Authentication** → **Sign-in method** tab
3. Find **Apple** in the providers list
4. Click on **Apple**
5. Toggle **Enable** to **ON**
6. Enter **Project support email** (required)
   - Use your email or support email
   - Example: `support@yourdomain.com` or `your-email@gmail.com`
7. Click **Save**
8. Verify green checkmark appears ✅

**Status**: ⏳ TODO

---

### Phase 2: iOS Configuration (10 minutes)

#### Step 2.1: Add Sign In with Apple Capability in Xcode

**Option A: Using Xcode GUI (Recommended)**
1. Open `ios/Runner.xcworkspace` in Xcode
2. Select **Runner** target in the left sidebar
3. Go to **Signing & Capabilities** tab
4. Click **+ Capability** button (top left)
5. Search for "Sign In with Apple"
6. Double-click to add it
7. Verify it appears in the capabilities list ✅

**Option B: Manual Entitlements File**
1. Create `ios/Runner/Runner.entitlements` file (if doesn't exist)
2. Add Sign In with Apple capability:
```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>com.apple.developer.applesignin</key>
    <array>
        <string>Default</string>
    </array>
</dict>
</plist>
```
3. In Xcode, select Runner target → Signing & Capabilities
4. Ensure entitlements file is linked

**Status**: ⏳ TODO

#### Step 2.2: Configure App ID in Apple Developer Console

**Only if you have Apple Developer Account ($99/year):**
1. Go to [Apple Developer Console](https://developer.apple.com/account/)
2. Navigate to **Certificates, Identifiers & Profiles**
3. Click **Identifiers**
4. Select your App ID (e.g., `com.yourcompany.metanoia`)
5. Check the **Sign In with Apple** capability
6. Click **Save**

**Note**: For development/testing, you can use a free Apple ID, but Sign In with Apple requires a paid developer account for production.

**Status**: ⏳ TODO (Optional for production)

---

### Phase 3: Android Configuration (5 minutes)

**Good News**: Apple Sign-In works on Android! 🎉

#### Step 3.1: No Additional Code Needed
- The `sign_in_with_apple` package handles Android automatically
- Uses Apple's web-based sign-in flow on Android

#### Step 3.2: Test on Android
- Apple Sign-In will work on Android devices
- Uses web-based authentication flow
- No additional configuration required

**Status**: ✅ Ready (no configuration needed)

---

### Phase 4: Web Configuration (Optional - 5 minutes)

#### Step 4.1: Apple Sign-In for Web
Apple Sign-In on web requires additional setup:

1. **Apple Developer Account Required** (for web)
2. **Service ID Configuration**:
   - Go to [Apple Developer Console](https://developer.apple.com/account/)
   - Create a Service ID
   - Configure domains and redirect URLs
   - Add to Firebase Console

**Note**: Web support is optional. Most users will use iOS/Android apps.

**Status**: ⏳ Optional

---

### Phase 5: Code Enhancements (Optional)

#### Step 5.1: Platform-Specific UI
Currently, Apple Sign-In button shows on all platforms. Consider:

```dart
// Show Apple Sign-In only on iOS/macOS
if (Platform.isIOS || Platform.isMacOS) {
  OutlinedButton.icon(
    onPressed: () => _signInWithOAuth('apple'),
    icon: const Icon(Icons.apple),
    label: const Text('Continue with Apple'),
  ),
}
```

**Status**: ⏳ Optional Enhancement

#### Step 5.2: Error Handling Improvements
Add better error messages for Apple Sign-In:

```dart
catch (e) {
  if (e.toString().contains('not available')) {
    // Apple Sign-In not available on this platform
  } else if (e.toString().contains('cancelled')) {
    // User cancelled
  }
  // ... existing error handling
}
```

**Status**: ⏳ Optional Enhancement

#### Step 5.3: Handle Name/Email on First Sign-In
Apple may not provide name/email on first sign-in. Handle this:

```dart
// In auth_service.dart, after getting credential
if (appleCredential.givenName != null || appleCredential.familyName != null) {
  // Update user profile with name
  await user.updateDisplayName(
    '${appleCredential.givenName ?? ''} ${appleCredential.familyName ?? ''}'.trim()
  );
}
```

**Status**: ⏳ Optional Enhancement

---

## Testing Checklist

### iOS Testing
- [ ] Open app on iOS device/simulator
- [ ] Navigate to login page
- [ ] Tap "Continue with Apple" button
- [ ] Apple Sign-In sheet appears
- [ ] Sign in with Apple ID
- [ ] App redirects back and user is signed in
- [ ] User profile created/updated

### Android Testing
- [ ] Open app on Android device
- [ ] Navigate to login page
- [ ] Tap "Continue with Apple" button
- [ ] Web-based Apple Sign-In opens
- [ ] Sign in with Apple ID
- [ ] App redirects back and user is signed in
- [ ] User profile created/updated

### Web Testing (if configured)
- [ ] Open app in browser
- [ ] Navigate to login page
- [ ] Tap "Continue with Apple" button
- [ ] Apple Sign-In flow opens
- [ ] Sign in with Apple ID
- [ ] App redirects back and user is signed in

---

## Platform Support Summary

| Platform | Support | Configuration Needed |
|----------|---------|---------------------|
| **iOS** | ✅ Full | Firebase Console + Xcode Capability |
| **Android** | ✅ Full | Firebase Console only |
| **Web** | ⚠️ Optional | Firebase Console + Apple Developer Setup |
| **macOS** | ✅ Full | Same as iOS |

---

## Quick Start (Minimum Setup)

### For Testing/Development (15 minutes):

1. **Firebase Console** (5 min):
   - Enable Apple Sign-In provider
   - Add support email
   - Save

2. **Xcode** (10 min):
   - Open `ios/Runner.xcworkspace`
   - Add "Sign In with Apple" capability
   - Build and test

**That's it!** Apple Sign-In will work on iOS and Android.

---

## Common Issues & Solutions

### Issue 1: "Apple Sign-In not available"
**Cause**: Capability not added in Xcode  
**Fix**: Add "Sign In with Apple" capability in Xcode

### Issue 2: "Provider not enabled"
**Cause**: Not enabled in Firebase Console  
**Fix**: Enable Apple provider in Firebase Console → Authentication

### Issue 3: Button doesn't work on Android
**Cause**: May need web configuration  
**Fix**: Ensure Firebase Console has Apple enabled (works without web config)

### Issue 4: "User cancelled"
**Cause**: User cancelled Apple Sign-In  
**Fix**: This is normal - handle gracefully in UI

### Issue 5: Name/Email not available
**Cause**: Apple only provides this on first sign-in  
**Fix**: Handle null values, request from user if needed

---

## Files to Modify

### Already Done ✅
- `lib/services/auth_service.dart` - `signInWithApple()` method
- `lib/features/auth/login_page.dart` - Apple Sign-In button
- `lib/features/auth/signup_page.dart` - Apple Sign-Up button
- `pubspec.yaml` - `sign_in_with_apple` package

### Need to Create/Modify ⏳
- `ios/Runner/Runner.entitlements` - Add Sign In with Apple capability (or add via Xcode)

### Firebase Console ⏳
- Enable Apple Sign-In provider

---

## Implementation Priority

### High Priority (Required for Apple Sign-In)
1. ✅ Enable Apple Sign-In in Firebase Console
2. ✅ Add Sign In with Apple capability in Xcode

### Medium Priority (Better UX)
3. ⏳ Platform-specific UI (hide on unsupported platforms)
4. ⏳ Better error handling

### Low Priority (Nice to Have)
5. ⏳ Web configuration
6. ⏳ Handle name/email on first sign-in
7. ⏳ Apple Developer Console App ID configuration

---

## Estimated Time

- **Minimum Setup**: 15 minutes (Firebase + Xcode)
- **Full Setup**: 30 minutes (including enhancements)
- **With Web**: 45 minutes (requires Apple Developer account)

---

## Next Steps

1. **Review this plan**
2. **Enable Apple Sign-In in Firebase Console**
3. **Add capability in Xcode**
4. **Test on iOS device/simulator**
5. **Test on Android device** (optional)
6. **Deploy and verify**

---

## Resources

- **Firebase Console**: https://console.firebase.google.com/project/metanoia-a3035/authentication/providers
- **Apple Developer Console**: https://developer.apple.com/account/
- **sign_in_with_apple Package**: https://pub.dev/packages/sign_in_with_apple
- **Firebase Apple Auth Docs**: https://firebase.google.com/docs/auth/ios/apple

---

## Status Summary

| Component | Status | Notes |
|-----------|--------|-------|
| Code Implementation | ✅ Complete | Method exists, UI buttons ready |
| Package Dependency | ✅ Complete | `sign_in_with_apple` installed |
| Firebase Console | ⏳ TODO | Need to enable provider |
| iOS Capability | ⏳ TODO | Need to add in Xcode |
| Android Support | ✅ Ready | Works automatically |
| Web Support | ⏳ Optional | Requires additional setup |

**Overall Status**: 🟡 **80% Complete** - Code ready, needs configuration

