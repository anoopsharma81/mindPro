#!/bin/bash
# Backend Setup Script
# Installs dependencies and sets up the backend

set -e

echo "🚀 Setting up Metanoia Backend..."
echo ""

# Check if node_modules exists
if [ ! -d "node_modules" ]; then
  echo "📦 Installing dependencies..."
  npm install
  echo "✅ Dependencies installed"
else
  echo "✅ Dependencies already installed"
fi

# Create logs directory
echo "📁 Creating logs directory..."
mkdir -p logs
echo "✅ Logs directory created"

# Check for .env file
if [ ! -f ".env" ]; then
  echo "⚠️  Warning: .env file not found"
  echo "   Create .env file with:"
  echo "   - OPENAI_API_KEY=your-key"
  echo "   - PORT=3001"
  echo "   - NODE_ENV=development"
  echo ""
else
  echo "✅ .env file found"
fi

# Check for required environment variables
if [ -f ".env" ]; then
  source .env
  if [ -z "$OPENAI_API_KEY" ]; then
    echo "⚠️  Warning: OPENAI_API_KEY not set in .env"
  else
    echo "✅ OPENAI_API_KEY configured"
  fi
fi

echo ""
echo "✅ Setup complete!"
echo ""
echo "Next steps:"
echo "1. Start the server: npm start"
echo "2. Check health: curl http://localhost:3001/api/health"
echo "3. Check status: curl http://localhost:3001/api/status"
echo ""
