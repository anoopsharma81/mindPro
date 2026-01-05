#!/bin/bash
# Quick restart script for backend server

echo "🔄 Restarting backend server..."

# Kill existing process on port 3001
echo "🛑 Stopping existing server..."
lsof -ti :3001 | xargs kill -9 2>/dev/null

# Wait a moment
sleep 2

# Check if port is free
if lsof -ti :3001 > /dev/null 2>&1; then
  echo "❌ Port 3001 is still in use. Please stop the process manually."
  exit 1
fi

echo "✅ Port 3001 is free"
echo "🚀 Starting server..."
npm start
