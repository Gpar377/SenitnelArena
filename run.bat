@echo off
REM SentinelArena — Windows Launcher
REM Run this from the project root: .\run.bat

echo.
echo  ============================================
echo   SentinelArena — Red vs Blue AI Defense
echo  ============================================
echo.

REM Check Python
where python >nul 2>nul
if %errorlevel% neq 0 (
    echo [ERROR] Python not found. Install from https://python.org
    exit /b 1
)

REM Move to poc directory
cd /d "%~dp0poc"

REM Check .env exists
if not exist ".env" (
    echo [ERROR] .env file not found!
    echo Copy .env.example to .env and add your GEMINI_API_KEY
    exit /b 1
)

REM Install dependencies if venv not set up
if not exist "venv" (
    echo [SETUP] Creating virtual environment...
    python -m venv venv
    echo [SETUP] Installing dependencies...
    venv\Scripts\pip install -r requirements.txt --quiet
)

REM Activate venv and run
call venv\Scripts\activate
echo [START] Launching arena...
echo.

REM Pass all arguments through (e.g. --rounds 3 --reset)
python main.py %*
