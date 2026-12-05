@echo off
REM Called by Jenkins after each deploy. Returns quickly; start.cmd does the work.
setlocal
cd /d "%~dp0.."
set "TASK=HizoConstructionDev-API"
set "LOG=%CD%\deploy.log"
echo [%DATE% %TIME%] restart.cmd running as %USERNAME% > "%LOG%"

schtasks /End /TN "%TASK%" >> "%LOG%" 2>&1
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":8047 " ^| findstr "LISTENING"') do (
    taskkill /F /PID %%a >> "%LOG%" 2>&1
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0register-task.ps1" -TaskName "%TASK%" -StartCmd "%~dp0start.cmd" >> "%LOG%" 2>&1
if errorlevel 1 (
    echo ERROR: could not register the Scheduled Task >> "%LOG%"
    exit /b 1
)
schtasks /Run /TN "%TASK%" >> "%LOG%" 2>&1
if errorlevel 1 exit /b 1
echo Task started. See start.log for progress. >> "%LOG%"
