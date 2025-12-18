#!/bin/bash
# Flutter iOS Runner - Handles the common hanging issue
# This script builds and deploys, avoiding the Flutter CLI launch hang

set -e

DEVICE_ID="${1:-00008101-000A386A1446001E}"

# Use the reliable deployment script
echo "Using reliable iOS deployment method..."
exec "$(dirname "$0")/run_ios_device.sh" "$DEVICE_ID" "debug"


