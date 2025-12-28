# Multiple App Versions Setup Guide

This guide explains how to run multiple versions of the Metanoia app (production and development) simultaneously on the same device.

## Overview

The app is now configured with:
- **Production**: Bundle ID `com.metanoia.flutter.v2` (iOS) / Package `com.metanoia.flutter` (Android)
- **Development**: Bundle ID `com.metanoia.flutter.v2.dev` (iOS) / Package `com.metanoia.flutter.dev` (Android)

## Android Setup

Android flavors are already configured. You can build and run using:

```bash
# Production version
flutter run --flavor production -t lib/main.dart

# Development version
flutter run --flavor development -t lib/main.dart
```

Or build APKs:
```bash
flutter build apk --flavor production
flutter build apk --flavor development
```

## iOS Setup

### Step 1: Create Xcode Schemes

1. Open the project in Xcode:
   ```bash
   open ios/Runner.xcworkspace
   ```

2. Create Production Scheme:
   - Go to **Product > Scheme > Manage Schemes...**
   - Click **+** to add a new scheme
   - Name it **"Runner Production"**
   - Select **Runner** as the target
   - Click **OK**
   - Select the new scheme and click **Edit...**
   - Under **Run**, set Build Configuration to **Debug**
   - Under **Archive**, set Build Configuration to **Release**
   - Under **Profile**, set Build Configuration to **Profile**
   - Click **Close**

3. Create Development Scheme:
   - Click **+** again to add another scheme
   - Name it **"Runner Development"**
   - Select **Runner** as the target
   - Click **OK**
   - Select the new scheme and click **Edit...**
   - Under **Run**, set Build Configuration to **Debug-Dev**
   - Under **Archive**, set Build Configuration to **Release-Dev**
   - Under **Profile**, set Build Configuration to **Profile-Dev**
   - Click **Close**

### Step 2: Build and Run

You can now build using Flutter:

```bash
# Production version (uses default scheme)
flutter run --release -t lib/main.dart

# Development version (requires scheme selection in Xcode or use --flavor)
flutter run --flavor development --release -t lib/main.dart
```

Or use Xcode directly:
- Select **Runner Production** scheme for production builds
- Select **Runner Development** scheme for development builds
- Build and run from Xcode

## Firebase Configuration

### Register New App Identifiers

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: `mindclon-dev`
3. Go to **Project Settings** > **Your apps**
4. For iOS:
   - Click **Add app** > **iOS** (if not already added)
   - Register bundle ID: `com.metanoia.flutter.v2.dev`
   - Download the new `GoogleService-Info.plist`
   - **Note**: You can use the same `GoogleService-Info.plist` file as it supports multiple bundle IDs in the same Firebase project

5. For Android:
   - Click **Add app** > **Android** (if not already added)
   - Register package name: `com.metanoia.flutter.dev`
   - Download the new `google-services.json`
   - **Note**: You may need to merge the new `google-services.json` with the existing one, or use the same file if Firebase supports multiple package names

### Verify Configuration Files

The existing Firebase configuration files should work with both versions if they're registered in the same Firebase project. However, you may need to:

1. **iOS**: Ensure `ios/Runner/GoogleService-Info.plist` includes both bundle IDs
2. **Android**: Ensure `android/app/google-services.json` includes both package names

If Firebase doesn't automatically support multiple apps in one config file, you may need to:
- Use separate config files per flavor (more complex)
- Or register both apps and use the same config file (simpler, if supported)

## Testing

1. **Build both versions**:
   ```bash
   # Android
   flutter build apk --flavor production
   flutter build apk --flavor development
   
   # iOS (use Xcode schemes)
   flutter build ios --release --flavor production
   flutter build ios --release --flavor development
   ```

2. **Install on device**:
   - Both versions should install as separate apps
   - Production: "Metanoia"
   - Development: "Metanoia Dev"

3. **Verify**:
   - Both apps can run simultaneously
   - Each has separate app data
   - Firebase authentication works for both
   - Data is isolated between versions (if using separate Firebase projects) or shared (if using same project)

## Troubleshooting

### Android: "Flavor not found"
- Ensure you're using the correct flavor name: `production` or `development`
- Run `flutter clean` and try again

### iOS: Scheme not found
- Create the schemes manually in Xcode as described above
- Or use Xcode directly to build and run

### Firebase: Authentication fails
- Verify both bundle IDs/package names are registered in Firebase Console
- Check that `GoogleService-Info.plist` and `google-services.json` are up to date
- Ensure the correct config file is being used for each flavor

### App names not showing correctly
- Android: Check that `resValue` is set correctly in `build.gradle.kts`
- iOS: Verify `APP_DISPLAY_NAME` build setting is set in Xcode project

## Notes

- Each version maintains separate app data (local storage, preferences)
- Firebase data sharing depends on whether you use the same or different Firebase projects
- Consider using different app icons for visual distinction (optional)
- Development version uses `.dev` suffix in identifiers to avoid conflicts

