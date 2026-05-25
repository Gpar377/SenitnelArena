#!/bin/bash
# SentinelArena — Linux/macOS/Codespaces Launcher
# Usage: ./run.sh [--rounds 3] [--reset]

set -e

echo ""
echo " ============================================"
echo "  SentinelArena — Red vs Blue AI Defense"
echo " ============================================"
echo ""

# Move to poc directory
cd "$(dirname "$0")/poc"

# Check .env
if [ ! -f ".env" ]; then
    echo "[ERROR] .env file not found!"
    echo "Run: cp .env.example .env  then add your GEMINI_API_KEY"
    exit 1
fi

# Create venv if not exists
if [ ! -d "venv" ]; then
    echo "[SETUP] Creating virtual environment..."
    python3 -m venv venv
    echo "[SETUP] Installing dependencies..."
    venv/bin/pip install -r requirements.txt --quiet
fi

# Activate and run
source venv/bin/activate
echo "[START] Launching arena..."
echo ""
python main.py "$@"
