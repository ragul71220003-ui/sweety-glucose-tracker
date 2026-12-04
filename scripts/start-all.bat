@echo off
setlocal
set "ROOT_DIR=%~dp0.."

call "%~dp0start-db.bat"
if errorlevel 1 (
  pause
  exit /b 1
)

echo Starting Sweety Express API on http://localhost:5000 ...
start "Sweety API (Port 5000)" cmd /k "cd /d "%ROOT_DIR%\server" && npm.cmd run dev"

echo Starting Sweety React Client on http://localhost:5173 ...
start "Sweety Client (Port 5173)" cmd /k "cd /d "%ROOT_DIR%\client" && npm.cmd run dev"

timeout /t 3 /nobreak >nul
start "" "http://localhost:5173"

echo.
echo Sweety is launching!
echo   Frontend: http://localhost:5173
echo   API:      http://localhost:5000/api/health
echo   Demo:     demo@sweety.app / Sweety123!
