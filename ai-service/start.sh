#!/bin/bash
set -e

# Navigate to the script's directory (ai-service)
cd "$(dirname "$0")"

# Ensure .env exists
if [ ! -f ".env" ] && [ -f ".env.example" ]; then
    echo "Creating .env from .env.example..."
    cp .env.example .env
fi

# Determine python command
PYTHON_BIN="python3"
if ! command -v python3 &>/dev/null; then
    PYTHON_BIN="python"
fi

# Check if virtual environment exists; if not, create it
if [ ! -d "venv" ]; then
    echo "Virtual environment not found. Creating venv..."
    $PYTHON_BIN -m venv venv
    echo "Installing dependencies..."
    ./venv/bin/pip install --upgrade pip
    ./venv/bin/pip install -r requirements.txt
fi

# Activate virtual environment
source venv/bin/activate

# Free port 8001 if a stuck process is holding it
PID=$(lsof -ti :8001 2>/dev/null || true)
if [ -n "$PID" ]; then
    echo "Port 8001 is already in use by PID $PID. Freeing port..."
    kill -9 $PID 2>/dev/null || true
    sleep 1
fi

echo "Starting KrishiSetu AI Market Intelligence Service on port 8001..."
exec uvicorn app.main:app --host 0.0.0.0 --port 8001 --reload
