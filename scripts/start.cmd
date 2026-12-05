@echo off
setlocal
cd /d "%~dp0.."

if not exist ".venv\Scripts\python.exe" (
    python -m venv .venv
    if errorlevel 1 exit /b 1
)

".venv\Scripts\python.exe" -m pip install --no-input -r requirements.txt > install.log 2>&1
if errorlevel 1 exit /b 1

powershell -NoProfile -Command "Start-Process -FilePath '%CD%\.venv\Scripts\python.exe' -ArgumentList '-m','uvicorn','main:app','--host','127.0.0.1','--port','8047','--workers','1' -WorkingDirectory '%CD%' -WindowStyle Hidden -RedirectStandardOutput '%CD%\start.log' -RedirectStandardError '%CD%\start.err.log'"
