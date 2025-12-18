# Quick Start: iOS Deployment (FIXED) ✅

## The Problem (SOLVED)
Flutter CLI was hanging on "Installing and launching..." for 20+ minutes.

## The Solution
Use the reliable deployment script instead of `flutter run`.

## One Command to Deploy

```bash
./run_ios_device.sh
```

That's it! It will:
1. ✅ Build your app
2. ✅ Install on iPhone  
3. ✅ Launch the app
4. ✅ Complete in 2-3 minutes

## Available Options

```bash
# Default (debug mode, default device)
./run_ios_device.sh

# Specific device
./run_ios_device.sh 00008101-000A386A1446001E

# Release build
./run_ios_device.sh 00008101-000A386A1446001E release
```

## Why This Works

- ✅ Uses Flutter for building (reliable)
- ✅ Uses `xcrun devicectl` for installation (fast, no hangs)
- ✅ Launches separately (no waiting for debug connection)
- ✅ Cleans up temp directories automatically

## Comparison

| Method | Time | Reliability |
|--------|------|-------------|
| `flutter run` | 20+ min (hangs) | ❌ Unreliable |
| `./run_ios_device.sh` | 2-3 min | ✅ Reliable |

## Troubleshooting

**Device not found?**
```bash
flutter devices  # Check device ID
```

**Build fails?**
```bash
flutter clean
flutter pub get
cd ios && pod install && cd ..
./run_ios_device.sh
```

**App installed but not launching?**
- Check iPhone - app should be there
- Tap the icon manually
- Or run: `xcrun devicectl device process launch --device <device-id> com.metanoia.flutter.v2`

## That's It!

No more waiting 20+ minutes. Just run the script! 🚀


