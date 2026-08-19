@echo off
REM Flutter Web Chrome Display Fix Script for Windows
REM This script will clean, rebuild, and restart your Flutter web app

echo.
echo ════════════════════════════════════════════════════════════
echo   OSPERA Flutter Web - Chrome Display Fix
echo ════════════════════════════════════════════════════════════
echo.

REM Check if we're in the right directory
if not exist "pubspec.yaml" (
    echo ERROR: pubspec.yaml not found. Please run this script from the frontend directory.
    echo.
    echo Usage: 
    echo   cd frontend
    echo   FLUTTER_WEB_FIX.bat
    pause
    exit /b 1
)

echo [1/6] Checking .env file...
if not exist ".env" (
    echo WARNING: .env file not found!
    echo Creating .env file...
    (
        echo API_BASE_URL=http://localhost:5000
    ) > .env
    echo ✓ Created .env file
) else (
    echo ✓ .env file exists
)

echo.
echo [2/6] Cleaning Flutter build...
call flutter clean
if errorlevel 1 (
    echo ERROR: Flutter clean failed
    pause
    exit /b 1
)
echo ✓ Flutter cleaned

echo.
echo [3/6] Removing build directory...
if exist "build\" (
    rmdir /s /q build
    echo ✓ Build directory removed
) else (
    echo ✓ Build directory not found (OK)
)

echo.
echo [4/6] Removing web directory...
if exist "web\build\" (
    rmdir /s /q web\build
    echo ✓ Web build directory removed
) else (
    echo ✓ Web build directory not found (OK)
)

echo.
echo [5/6] Getting dependencies...
call flutter pub get
if errorlevel 1 (
    echo ERROR: Flutter pub get failed
    pause
    exit /b 1
)
echo ✓ Dependencies updated

echo.
echo [6/6] Checking if backend is running...
echo Attempting to connect to http://localhost:5000/api/health...

REM Check if backend is running
for /f "tokens=*" %%i in ('curl -s http://localhost:5000/api/health 2^>nul') do set BACKEND_RESPONSE=%%i

if "%BACKEND_RESPONSE%"=="" (
    echo ⚠ WARNING: Backend is not responding!
    echo Please start the backend server in another terminal:
    echo.
    echo   cd backend
    echo   npm start
    echo.
    echo Do you want to continue anyway? (Y/N)
    set /p choice="Enter choice: "
    if /i not "%choice%"=="Y" (
        echo Aborted.
        pause
        exit /b 0
    )
) else (
    echo ✓ Backend is running
)

echo.
echo ════════════════════════════════════════════════════════════
echo   Starting Flutter Web on Chrome (port 5001)
echo ════════════════════════════════════════════════════════════
echo.
echo Opening Chrome to http://localhost:5001
echo If it doesn't open automatically, paste this URL in your browser.
echo.
echo Press Ctrl+C in this window to stop the development server.
echo.
pause

REM Start Flutter web
call flutter run -d chrome --web-port=5001

pause
