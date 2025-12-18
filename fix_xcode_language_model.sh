#!/bin/bash

# Fix Xcode Language Model Download Error
# This script disables Xcode's AI language model features to prevent download errors

echo "🔧 Fixing Xcode Language Model Download Error..."
echo ""

# Close Xcode if it's running
echo "📱 Closing Xcode if running..."
osascript -e 'quit app "Xcode"' 2>/dev/null || true
sleep 2

# Clear Xcode language model caches
echo "🧹 Clearing Xcode language model caches..."
rm -rf ~/Library/Developer/Xcode/DerivedData/*/IDELanguageModelKit* 2>/dev/null || true
rm -rf ~/Library/Caches/com.apple.dt.Xcode/*/IDELanguageModelKit* 2>/dev/null || true
rm -rf ~/Library/Developer/Xcode/UserData/IDELanguageModelKit* 2>/dev/null || true

# Disable language model features via defaults
echo "⚙️  Disabling Xcode language model features..."
defaults write com.apple.dt.Xcode IDELanguageModelKitEnabled -bool false 2>/dev/null || true
defaults write com.apple.dt.Xcode IDEPredictiveCodeCompletionEnabled -bool false 2>/dev/null || true

# Clear general Xcode caches
echo "🧹 Clearing Xcode derived data..."
rm -rf ~/Library/Developer/Xcode/DerivedData/* 2>/dev/null || true

echo ""
echo "✅ Fix complete!"
echo ""
echo "📝 Next steps:"
echo "   1. Reopen Xcode"
echo "   2. Go to Xcode → Settings → Features"
echo "   3. Make sure 'Predictive Code Completion' is disabled"
echo "   4. The error should no longer appear"
echo ""
echo "💡 Note: This disables Xcode's AI code completion features,"
echo "   but your builds will work perfectly fine!"








