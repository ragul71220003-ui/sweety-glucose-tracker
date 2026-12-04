@echo off
setlocal
set "ROOT_DIR=%~dp0.."

call "%~dp0start-db.bat"
if errorlevel 1 exit /b 1

echo === Running Backend Tests ===
pushd "%ROOT_DIR%\server"
call npm.cmd test
set "SERVER_ERR=%errorlevel%"
popd

echo.
echo === Running Frontend Tests ===
pushd "%ROOT_DIR%\client"
call npm.cmd test
set "CLIENT_ERR=%errorlevel%"
popd

echo.
if "%SERVER_ERR%"=="0" if "%CLIENT_ERR%"=="0" (
  echo All backend and frontend tests PASSED.
  exit /b 0
)

echo One or more test suites FAILED (server=%SERVER_ERR%, client=%CLIENT_ERR%).
exit /b 1
