@echo off
setlocal
set "PG_BIN=%LOCALAPPDATA%\Programs\pgsql\bin"
set "PG_DATA=%LOCALAPPDATA%\Programs\pgsql\data"
set "PG_LOG=%LOCALAPPDATA%\Programs\pgsql\logfile.txt"

if exist "%PG_BIN%\pg_ctl.exe" (
  set "PATH=%PG_BIN%;%PATH%"
)

pg_isready -h localhost -p 5432 >nul 2>&1
if not errorlevel 1 (
  echo PostgreSQL is already running on localhost:5432.
  exit /b 0
)

if not exist "%PG_DATA%\PG_VERSION" (
  echo ERROR: PostgreSQL data folder not found at %PG_DATA%.
  exit /b 1
)

echo Starting PostgreSQL on port 5432...
pg_ctl -D "%PG_DATA%" -l "%PG_LOG%" -o "-p 5432" start
if errorlevel 1 (
  echo Failed to start PostgreSQL.
  exit /b 1
)

echo PostgreSQL started.
