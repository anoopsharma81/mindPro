# Android Development Setup Plan for macOS

**Date**: Created for macOS setup  
**Project**: Metanoia Flutter App  
**Current Status**: Flutter installed ✅ | Android toolchain missing ❌

---

## 📋 Prerequisites Checklist

### Current System Status
- ✅ **Flutter**: 3.38.1 (installed at `/opt/homebrew/share/flutter`)
- ✅ **Xcode**: 26.1.1 (installed)
- ✅ **Chrome**: Installed
- ❌ **Java JDK**: Not installed
- ❌ **Android Studio**: Not installed
- ❌ **Android SDK**: Not installed
- ❌ **ANDROID_HOME**: Not configured

---

## 🎯 Setup Steps Overview

### Phase 1: Install Java JDK (Required)
### Phase 2: Install Android Studio (Recommended)
### Phase 3: Install Android SDK Components
### Phase 4: Configure Environment Variables
### Phase 5: Verify Setup
### Phase 6: Project-Specific Configuration

---

## 📦 Phase 1: Install Java JDK

### Option A: Install via Homebrew (Recommended for macOS)

```bash
# Install Java 11 (required by Android Gradle)
brew install openjdk@11

# Link it so it's available system-wide
sudo ln -sfn /opt/homebrew/opt/openjdk@11/libexec/openjdk.jdk /Library/Java/JavaVirtualMachines/openjdk-11.jdk

# Add to PATH (add to ~/.zshrc)
echo 'export PATH="/opt/homebrew/opt/openjdk@11/bin:$PATH"' >> ~/.zshrc
echo 'export JAVA_HOME="/opt/homebrew/opt/openjdk@11"' >> ~/.zshrc

# Reload shell
source ~/.zshrc

# Verify installation
java -version
# Should show: openjdk version "11.x.x"
```

### Option B: Install via Android Studio (Automatic)
- Android Studio will install its own JDK automatically
- But you may want JDK available in terminal too

### Option C: Download from Oracle/Adoptium
- Visit: https://adoptium.net/
- Download OpenJDK 11 for macOS ARM64
- Install the .pkg file

**Verification**:
```bash
java -version
javac -version
echo $JAVA_HOME
```

---

## 📦 Phase 2: Install Android Studio

### Step 1: Download Android Studio
1. Visit: https://developer.android.com/studio
2. Download Android Studio for macOS (Apple Silicon if M1/M2/M3 Mac)
3. File size: ~1 GB

### Step 2: Install Android Studio
1. Open the downloaded `.dmg` file
2. Drag Android Studio to Applications folder
3. Open Android Studio from Applications
4. Follow the setup wizard:
   - Choose "Standard" installation
   - Accept licenses
   - Let it download SDK components (this takes 10-20 minutes)

### Step 3: First Launch Configuration
1. **Welcome Screen**: Click "More Actions" → "SDK Manager"
2. **SDK Platforms Tab**: Install:
   - ✅ Android 14.0 (API 34) - Recommended
   - ✅ Android 13.0 (API 33) - For compatibility
   - ✅ Android 12.0 (API 31) - For older devices
3. **SDK Tools Tab**: Ensure these are checked:
   - ✅ Android SDK Build-Tools
   - ✅ Android SDK Command-line Tools
   - ✅ Android SDK Platform-Tools
   - ✅ Android Emulator
   - ✅ Google Play services
   - ✅ Intel x86 Emulator Accelerator (HAXM installer) - if Intel Mac
   - ✅ Android SDK Command-line Tools (latest)

### Step 4: Note SDK Location
- Default location: `~/Library/Android/sdk`
- You'll need this for environment variables

---

## 📦 Phase 3: Install Android SDK Components (Command Line)

### If you prefer command line installation:

```bash
# Install Android SDK via Homebrew (alternative to Android Studio)
brew install --cask android-sdk

# Or use sdkmanager directly (if Android Studio is installed)
# SDK location: ~/Library/Android/sdk
```

### Install Required SDK Components:
```bash
# Set SDK location (adjust if different)
export ANDROID_HOME=~/Library/Android/sdk
export PATH=$PATH:$ANDROID_HOME/tools:$ANDROID_HOME/platform-tools

# Install SDK platforms
$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager "platforms;android-34"
$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager "platforms;android-33"
$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager "platforms;android-31"

# Install build tools
$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager "build-tools;34.0.0"

# Install platform tools
$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager "platform-tools"

# Accept licenses
yes | $ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager --licenses
```

---

## ⚙️ Phase 4: Configure Environment Variables

### Add to `~/.zshrc` (since you're using zsh):

```bash
# Open your shell config
nano ~/.zshrc

# Add these lines:
export JAVA_HOME="/opt/homebrew/opt/openjdk@11"
export PATH="$JAVA_HOME/bin:$PATH"

export ANDROID_HOME="$HOME/Library/Android/sdk"
export PATH="$PATH:$ANDROID_HOME/emulator"
export PATH="$PATH:$ANDROID_HOME/platform-tools"
export PATH="$PATH:$ANDROID_HOME/tools"
export PATH="$PATH:$ANDROID_HOME/tools/bin"

# Save and exit (Ctrl+X, then Y, then Enter)

# Reload shell configuration
source ~/.zshrc
```

### Verify Environment Variables:
```bash
echo $JAVA_HOME
echo $ANDROID_HOME
which adb
which emulator
```

---

## ✅ Phase 5: Verify Setup

### Run Flutter Doctor:
```bash
flutter doctor -v
```

**Expected Output**:
```
[✓] Flutter (Channel stable, 3.38.1, ...)
[✓] Android toolchain - develop for Android devices
    • Android SDK at ~/Library/Android/sdk
    • Platform android-34, build-tools 34.0.0
    • Java binary at: /opt/homebrew/opt/openjdk@11/bin/java
    • Java version: OpenJDK Runtime Environment 11.x.x
[✓] Xcode - develop for iOS and macOS
[✓] Chrome - develop for the web
```

### Test Android Build:
```bash
# Navigate to project
cd /Users/gbc/code/mindPro

# Check for connected devices
flutter devices

# If you have an Android device/emulator:
flutter run -d android
```

---

## 🔧 Phase 6: Project-Specific Configuration

### Current Project Configuration Status:
✅ **Android Gradle Plugin**: 8.9.1  
✅ **Kotlin Version**: 1.9.25  
✅ **compileSdk**: 36  
✅ **minSdk**: 23  
✅ **NDK Version**: 27.0.12077973  
✅ **Core Library Desugaring**: Enabled  
✅ **Firebase**: Configured (`google-services.json` present)

### No Additional Configuration Needed!
The project is already configured correctly. Once Android SDK is installed, you should be able to build immediately.

### Known Issues (Already Resolved):
- ✅ NDK version mismatch → Fixed
- ✅ Core library desugaring → Enabled
- ✅ minSdk too low → Updated to 23
- ✅ Kotlin version → Set to 1.9.25
- ✅ share_plus Kotlin 2.2.0 issue → Downgraded to 10.0.3

### Optional: Create Android Emulator

1. **Via Android Studio**:
   - Open Android Studio
   - Tools → Device Manager
   - Create Virtual Device
   - Choose a device (e.g., Pixel 7)
   - Download a system image (e.g., Android 14)
   - Finish setup

2. **Via Command Line**:
   ```bash
   # List available system images
   $ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager --list | grep system-images
   
   # Install a system image
   $ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager "system-images;android-34;google_apis;arm64-v8a"
   
   # Create AVD (Android Virtual Device)
   $ANDROID_HOME/cmdline-tools/latest/bin/avdmanager create avd -n pixel7 -k "system-images;android-34;google_apis;arm64-v8a"
   ```

---

## 🚀 Quick Start Commands

### After Setup is Complete:

```bash
# 1. Verify setup
flutter doctor

# 2. List available devices
flutter devices

# 3. Run on Android device/emulator
flutter run -d android

# 4. Build APK
flutter build apk

# 5. Build App Bundle (for Play Store)
flutter build appbundle
```

---

## 📱 Testing on Physical Android Device

### Option 1: USB Debugging
1. Enable Developer Options on your Android device:
   - Settings → About Phone → Tap "Build Number" 7 times
2. Enable USB Debugging:
   - Settings → Developer Options → USB Debugging
3. Connect device via USB
4. Accept debugging prompt on device
5. Run: `flutter devices` (should see your device)
6. Run: `flutter run -d <device-id>`

### Option 2: Wireless Debugging (Android 11+)
1. Connect device via USB first
2. Enable Wireless Debugging in Developer Options
3. Pair device: `adb pair <ip>:<port>`
4. Connect: `adb connect <ip>:<port>`
5. Disconnect USB
6. Run: `flutter run -d <device-id>`

---

## 🔍 Troubleshooting

### ✅ FIXED: "cmdline-tools component is missing"
**Solution Applied**: Downloaded and installed command-line tools
```bash
# Download cmdline-tools
cd ~/Library/Android/sdk
mkdir -p cmdline-tools
cd cmdline-tools
curl -o cmdline-tools.zip https://dl.google.com/android/repository/commandlinetools-mac-11076708_latest.zip
unzip cmdline-tools.zip
mv cmdline-tools latest
```

### ✅ FIXED: "Android license status unknown"
**Solution Applied**: Accepted all licenses
```bash
yes | flutter doctor --android-licenses
```

### ✅ FIXED: "Unable to locate Android SDK"
**Solution Applied**: Configured Flutter to use SDK location
```bash
flutter config --android-sdk ~/Library/Android/sdk
```

### Issue: "Java not found"
**Solution**: Java is bundled with Android Studio (detected automatically)
- Java 21 is available at: `/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin/java`
- Flutter auto-detects this, no manual configuration needed

### Issue: "Gradle build failed"
**Solution**: Check project configuration
- Ensure `android/app/build.gradle.kts` has correct settings
- Run: `cd android && ./gradlew clean`

### Issue: "NDK version mismatch"
**Solution**: Already fixed in project (NDK 27.0.12077973)

### Issue: "Kotlin version incompatible"
**Solution**: Already fixed in project (Kotlin 1.9.25)

---

## 📊 Estimated Setup Time

| Phase | Time | Notes |
|-------|------|-------|
| Java JDK Installation | 5-10 min | Via Homebrew |
| Android Studio Download | 5-10 min | ~1 GB download |
| Android Studio Installation | 10-20 min | Includes SDK download |
| SDK Components | 10-15 min | If installing separately |
| Environment Variables | 2-3 min | Quick configuration |
| Verification | 2-3 min | Flutter doctor |
| **Total** | **35-60 min** | Depending on internet speed |

---

## ✅ Setup Checklist

- [x] Install Java JDK 11 (Bundled with Android Studio)
- [x] Install Android Studio
- [x] Install Android SDK (API 36 detected)
- [x] Install Android SDK Build Tools (36.1.0)
- [x] Install Android Platform Tools
- [x] Install Android Command-line Tools (cmdline-tools)
- [x] Set JAVA_HOME environment variable (Auto-detected)
- [x] Set ANDROID_HOME environment variable
- [x] Add Android tools to PATH
- [x] Accept Android licenses (`flutter doctor --android-licenses`)
- [x] Verify with `flutter doctor` ✅
- [ ] Test build with `flutter run -d android`
- [ ] (Optional) Create Android emulator
- [ ] (Optional) Connect physical Android device

**Status**: ✅ **Android setup complete!** All required components installed and configured.

---

## 🎯 Next Steps After Setup

1. **Test the build**:
   ```bash
   cd /Users/gbc/code/mindPro
   flutter run -d android
   ```

2. **Verify Firebase**:
   - Ensure `android/app/google-services.json` is present
   - Test authentication flow

3. **Test all features**:
   - Voice notes (microphone permission)
   - Image picker (camera/storage permissions)
   - Firebase authentication
   - Firestore sync

4. **Build for release** (when ready):
   ```bash
   flutter build appbundle
   ```

---

## 📚 Additional Resources

- **Flutter Android Setup**: https://flutter.dev/to/macos-android-setup
- **Android Studio Guide**: https://developer.android.com/studio/intro
- **Android SDK Manager**: https://developer.android.com/studio/command-line/sdkmanager
- **Flutter Build Modes**: https://docs.flutter.dev/deployment/android

---

## 🎉 Summary

Once you complete these steps, you'll have:
- ✅ Java JDK 11 installed
- ✅ Android Studio installed
- ✅ Android SDK configured
- ✅ Environment variables set
- ✅ Flutter Android toolchain working
- ✅ Ready to build and run Android apps

**Your project is already configured correctly**, so once the Android SDK is installed, you should be able to build immediately without any code changes!

---

**Created**: $(date)  
**For**: macOS setup on this laptop  
**Project**: Metanoia Flutter App

