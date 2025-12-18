#!/bin/bash
# Extract PhaseScriptExecution error from Xcode build logs

echo "Looking for PhaseScriptExecution errors in recent build logs..."
echo ""

# Check DerivedData for recent build logs
DERIVED_DATA="$HOME/Library/Developer/Xcode/DerivedData"
if [ -d "$DERIVED_DATA" ]; then
    # Find most recent Runner build
    LATEST_BUILD=$(find "$DERIVED_DATA" -name "Runner-*" -type d -maxdepth 1 | sort -r | head -1)
    
    if [ -n "$LATEST_BUILD" ]; then
        echo "Found build: $LATEST_BUILD"
        echo ""
        
        # Look for script execution errors
        LOGS_DIR="$LATEST_BUILD/Logs/Build"
        if [ -d "$LOGS_DIR" ]; then
            LATEST_LOG=$(find "$LOGS_DIR" -name "*.xcactivitylog" -type f | sort -r | head -1)
            
            if [ -n "$LATEST_LOG" ]; then
                echo "Checking log: $LATEST_LOG"
                echo ""
                echo "=== PhaseScriptExecution Errors ==="
                gunzip -c "$LATEST_LOG" 2>/dev/null | grep -A 10 -i "PhaseScriptExecution\|Run Script\|ERROR\|FAILED" | head -50
            fi
        fi
    fi
fi

echo ""
echo "=== Alternative: Check Xcode Report Navigator ==="
echo "1. In Xcode, press ⌘9 (Report Navigator)"
echo "2. Click the failed build (red X)"
echo "3. Search for 'PhaseScriptExecution'"
echo "4. Expand that section to see the actual error"
