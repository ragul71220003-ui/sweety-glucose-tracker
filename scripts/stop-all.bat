@echo off
setlocal
set "PG_BIN=%LOCALAPPDATA%\Programs\pgsql\bin"
set "PG_DATA=%LOCALAPPDATA%\Programs\pgsql\data"

if exist "%PG_BIN%\pg_ctl.exe" (
  set "PATH=%PG_BIN%;%PATH%"
)

echo Stopping Sweety API and Client windows...
taskkill /FI "WINDOWTITLE eq Sweety API (Port 5000)*" /T /F >nul 2>&1
taskkill /FI "WINDOWTITLE eq Sweety Client (Port 5173)*" /T /F >nul 2>&1

if exist "%PG_DATA%\postmaster.pid" (
  echo Stopping PostgreSQL...
  pg_ctl -D "%PG_DATA%" stop -m fast
) else (
  echo PostgreSQL is not running via %PG_DATA%.
)

echo Done.
pause
