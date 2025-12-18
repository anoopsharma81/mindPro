#!/bin/bash
# Quick iOS Build Speed Fix
# This script cleans build caches to speed up iOS builds

echo "🧹 Cleaning Flutter build cache..."
flutter clean

echo "🧹 Cleaning Xcode Derived Data (6GB found)..."
rm -rf ~/Library/Developer/Xcode/DerivedData/*

echo "📦 Getting Flutter dependencies..."
flutter pub get

echo "📱 Installing CocoaPods..."
cd ios && export LANG=en_US.UTF-8 && pod install && cd ..

echo "✅ Clean complete! Next build should be faster."
echo ""
echo "🚀 To build now, run:"
echo "   flutter run -d [YOUR_DEVICE_ID]"

