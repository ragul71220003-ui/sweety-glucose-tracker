@echo off
setlocal
set "ROOT_DIR=%~dp0.."
set "PG_BIN=%LOCALAPPDATA%\Programs\pgsql\bin"
set "PG_DATA=%LOCALAPPDATA%\Programs\pgsql\data"
set "PG_LOG=%LOCALAPPDATA%\Programs\pgsql\logfile.txt"

if exist "%PG_BIN%\pg_ctl.exe" (
  set "PATH=%PG_BIN%;%PATH%"
)

echo [1/4] Checking environment files...
if not exist "%ROOT_DIR%\server\.env" (
  copy "%ROOT_DIR%\server\.env.example" "%ROOT_DIR%\server\.env" >nul
  echo Created server\.env from server\.env.example
)
if not exist "%ROOT_DIR%\client\.env" (
  copy "%ROOT_DIR%\client\.env.example" "%ROOT_DIR%\client\.env" >nul
  echo Created client\.env from client\.env.example
)

echo [2/4] Installing dependencies if needed...
if not exist "%ROOT_DIR%\server\node_modules" (
  pushd "%ROOT_DIR%\server"
  call npm.cmd install
  popd
)
if not exist "%ROOT_DIR%\client\node_modules" (
  pushd "%ROOT_DIR%\client"
  call npm.cmd install
  popd
)

echo [3/4] Ensuring PostgreSQL is running and database sweety_db exists...
pg_isready -h localhost -p 5432 >nul 2>&1
if errorlevel 1 (
  if exist "%PG_DATA%\PG_VERSION" (
    pg_ctl -D "%PG_DATA%" -l "%PG_LOG%" -o "-p 5432" start
    timeout /t 2 /nobreak >nul
  ) else (
    echo ERROR: PostgreSQL is not running on localhost:5432 and no local data dir was found at %PG_DATA%.
    exit /b 1
  )
)

set "PGPASSWORD=postgres"
psql -U postgres -h localhost -p 5432 -tc "SELECT 1 FROM pg_database WHERE datname = 'sweety_db';" | findstr /C:"1" >nul
if errorlevel 1 (
  createdb -U postgres -h localhost -p 5432 sweety_db
  echo Created database sweety_db.
)

echo [4/4] Running migrations and seeding demo data...
pushd "%ROOT_DIR%\server"
call npm.cmd run migrate
if errorlevel 1 (
  popd
  exit /b 1
)
call npm.cmd run seed
if errorlevel 1 (
  popd
  exit /b 1
)
popd

echo.
echo Setup and seed complete!
echo Demo login: demo@sweety.app / Sweety123!
pause
