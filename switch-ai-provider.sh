#!/bin/bash

# Quick test script to switch between OpenAI and Gemini

ENV_FILE="backend/.env"

echo "🔄 AI Provider Switcher"
echo ""
echo "Current configuration:"
grep "AI_PROVIDER" "$ENV_FILE"
echo ""

PS3="Select AI Provider: "
options=("Gemini (Google)" "OpenAI (GPT)" "Cancel")
select opt in "${options[@]}"
do
    case $opt in
        "Gemini (Google)")
            sed -i.bak 's/AI_PROVIDER=.*/AI_PROVIDER=gemini/' "$ENV_FILE"
            echo "✅ Switched to Gemini"
            echo "Restart your backend server: cd backend && npm restart"
            break
            ;;
        "OpenAI (GPT)")
            sed -i.bak 's/AI_PROVIDER=.*/AI_PROVIDER=openai/' "$ENV_FILE"
            echo "✅ Switched to OpenAI"
            echo "Restart your backend server: cd backend && npm restart"
            break
            ;;
        "Cancel")
            echo "No changes made"
            break
            ;;
        *) echo "Invalid option $REPLY";;
    esac
done

echo ""
echo "New configuration:"
grep "AI_PROVIDER" "$ENV_FILE"
