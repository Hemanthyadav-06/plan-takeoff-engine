@echo off
REM Runs under the Scheduled Task. Sets up .venv, installs packages, runs the app.
setlocal
cd /d "%~dp0.."
set "LOG=%CD%\start.log"
echo [%DATE% %TIME%] start.cmd running as %USERNAME% in %CD% > "%LOG%"

if exist ".venv\Scripts\python.exe" goto :install

set "PY="
for %%C in ("py -3.12" "py -3.11" "py -3.10" "C:\Python312\python.exe" "C:\Python311\python.exe" "C:\Python310\python.exe" "C:\Program Files\Python312\python.exe" "C:\Program Files\Python311\python.exe" "C:\Program Files\Python310\python.exe" "python") do call :try_python %%C
if not defined PY (
    echo ERROR: Python 3.10 - 3.12 not found for this account. >> "%LOG%"
    exit /b 1
)
echo Using Python: %PY% >> "%LOG%"
%PY% -m venv .venv >> "%LOG%" 2>&1
if not exist ".venv\Scripts\python.exe" (
    echo ERROR: could not create .venv >> "%LOG%"
    exit /b 1
)

:install
echo Installing packages... >> "%LOG%"
".venv\Scripts\python.exe" -m pip install --no-input -r requirements.txt >> "%LOG%" 2>&1
if errorlevel 1 (
    echo ERROR: pip install failed >> "%LOG%"
    exit /b 1
)

:run
echo [%DATE% %TIME%] Starting uvicorn on port 8047 >> "%LOG%"
".venv\Scripts\python.exe" -m uvicorn main:app --host 127.0.0.1 --port 8047 >> "%LOG%" 2>&1
echo [%DATE% %TIME%] uvicorn stopped, restarting in 5 seconds >> "%LOG%"
ping -n 6 127.0.0.1 >nul
goto :run

:try_python
if defined PY exit /b 0
if exist "%~1" (set CANDIDATE="%~1") else (set "CANDIDATE=%~1")
%CANDIDATE% -c "import sys; sys.exit(0 if (3,10) <= sys.version_info[:2] <= (3,12) else 1)" >nul 2>&1
if not errorlevel 1 set "PY=%CANDIDATE%"
exit /b 0
