#!/bin/bash
# Kill process on port 3001

PORT=${1:-3001}

echo "🛑 Killing process on port ${PORT}..."

# Find and kill process
PID=$(lsof -ti :${PORT} 2>/dev/null)

if [ -z "$PID" ]; then
  echo "✅ No process found on port ${PORT}"
  exit 0
fi

echo "Found process: $PID"
kill -9 $PID 2>/dev/null

sleep 1

# Verify
if lsof -ti :${PORT} > /dev/null 2>&1; then
  echo "❌ Process still running. Trying force kill..."
  kill -9 $PID 2>/dev/null
  sleep 1
fi

if lsof -ti :${PORT} > /dev/null 2>&1; then
  echo "❌ Could not kill process on port ${PORT}"
  exit 1
else
  echo "✅ Port ${PORT} is now free"
fi
