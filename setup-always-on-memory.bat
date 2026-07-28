@echo off
setlocal

echo ==========================================
echo   Always-On-Memory Setup Script (CMD)
echo ==========================================

:: 1. Check for Conda
where conda >nul 2>nul
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Conda not found. Please install Anaconda or Miniconda.
    pause
    exit /b 1
)

:: 2. Create Environment
echo [1/3] Creating Conda environment 'always-on-memory' with Python 3.10...
call conda create -n always-on-memory python=3.10 -y

:: 3. Install Dependencies
echo [2/3] Installing dependencies...
call conda run -n always-on-memory pip install -r requirements.txt

:: 4. Create .env file template
echo [3/3] Setting up configuration...
if not exist .env (
    echo GOOGLE_API_KEY="your-gemini-api-key-here" > .env
    echo MODEL="gemini-3.1-flash-lite" >> .env
    echo MEMORY_DB="memory.db" >> .env
    echo [INFO] .env template created.
) else (
    echo [INFO] .env already exists.
)

:: 5. Create inbox folder
if not exist inbox mkdir inbox

echo ==========================================
echo   SETUP COMPLETE!
echo ==========================================
echo NEXT STEPS:
echo 1. Open the file ".env" and paste your Google API Key.
echo 2. Start the Agent:
echo    conda activate always-on-memory
echo    python agent.py
echo 3. Start the Dashboard (in a new window):
echo    conda activate always-on-memory
echo    streamlit run dashboard.py
echo ==========================================

pause
