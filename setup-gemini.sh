#!/bin/bash

# Script to add Gemini API configuration to .env file

ENV_FILE="backend/.env"

echo "🔧 Adding Gemini API configuration to $ENV_FILE"

# Check if .env exists
if [ ! -f "$ENV_FILE" ]; then
    echo "❌ Error: $ENV_FILE not found!"
    echo "Please create it first or run from the project root directory."
    exit 1
fi

# Check if GEMINI_API_KEY already exists
if grep -q "GEMINI_API_KEY" "$ENV_FILE"; then
    echo "⚠️  GEMINI_API_KEY already exists in .env file"
    echo "Current value:"
    grep "GEMINI_API_KEY" "$ENV_FILE"
    read -p "Do you want to update it? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Skipping GEMINI_API_KEY update"
    else
        # Remove old entry
        sed -i.bak '/GEMINI_API_KEY/d' "$ENV_FILE"
        echo "" >> "$ENV_FILE"
        echo "# Google Gemini API Key" >> "$ENV_FILE"
        echo "GEMINI_API_KEY=AIzaSyA_EpBk4uiUTwADFahzDx51K0nTfA5wd2E" >> "$ENV_FILE"
        echo "✅ GEMINI_API_KEY updated"
    fi
else
    echo "" >> "$ENV_FILE"
    echo "# Google Gemini API Key" >> "$ENV_FILE"
    echo "GEMINI_API_KEY=AIzaSyA_EpBk4uiUTwADFahzDx51K0nTfA5wd2E" >> "$ENV_FILE"
    echo "✅ GEMINI_API_KEY added"
fi

# Check if AI_PROVIDER already exists
if grep -q "AI_PROVIDER" "$ENV_FILE"; then
    echo "⚠️  AI_PROVIDER already exists in .env file"
    echo "Current value:"
    grep "AI_PROVIDER" "$ENV_FILE"
else
    echo "" >> "$ENV_FILE"
    echo "# AI Provider: 'openai' or 'gemini' (defaults to 'gemini')" >> "$ENV_FILE"
    echo "AI_PROVIDER=gemini" >> "$ENV_FILE"
    echo "✅ AI_PROVIDER added (set to 'gemini')"
fi

echo ""
echo "✨ Configuration complete!"
echo ""
echo "Your backend is now configured to use Google Gemini API by default."
echo ""
echo "To switch between providers:"
echo "  - Gemini: Edit backend/.env and set AI_PROVIDER=gemini"
echo "  - OpenAI: Edit backend/.env and set AI_PROVIDER=openai"
echo ""
echo "Restart your backend server for changes to take effect:"
echo "  cd backend && npm start"
echo ""
