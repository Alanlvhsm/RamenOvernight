@echo off
setlocal
powershell.exe -NoLogo -NoProfile -ExecutionPolicy RemoteSigned -File "%~dp0RamenOvernight.ps1" -Action Status
set "rc=%errorlevel%"
pause
exit /b %rc%
