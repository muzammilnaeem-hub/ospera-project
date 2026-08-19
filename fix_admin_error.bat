@echo off
REM Quick fix script for Admin Pending Requests Error (Windows)

echo.
echo ════════════════════════════════════════════════════════════
echo   OSPERA - Admin Pending Requests Error Fix
echo ════════════════════════════════════════════════════════════
echo.

REM Check if .env exists
if not exist "frontend\.env" (
    echo ERROR: frontend\.env not found!
    pause
    exit /b 1
)

echo Current .env content:
type frontend\.env
echo.

echo Updating .env for Web development...
echo Changing: http://10.0.2.2:5000 to http://localhost:5000
echo.

REM Update .env using PowerShell
powershell -Command "(Get-Content 'frontend\.env') -replace 'API_BASE_URL=http://10.0.2.2:5000', 'API_BASE_URL=http://localhost:5000' | Set-Content 'frontend\.env'"

echo.
echo Updated .env:
type frontend\.env
echo.

echo Cleaning Flutter...
cd frontend
call flutter clean

echo Getting dependencies...
call flutter pub get

echo.
echo ════════════════════════════════════════════════════════════
echo   ✅ Fix Complete!
echo.
echo   Next: Run the app
echo   $ flutter run -d chrome --web-port=5001
echo.
echo   Then test:
echo   1. Login as admin
echo   2. Click 'Pending Requests'
echo   3. Should see suppliers without error ✅
echo ════════════════════════════════════════════════════════════
echo.
pause
