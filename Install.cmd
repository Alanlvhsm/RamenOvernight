@echo off
setlocal
powershell.exe -NoLogo -NoProfile -ExecutionPolicy RemoteSigned -File "%~dp0RamenOvernight.ps1" -Action Install
set "rc=%errorlevel%"
pause
exit /b %rc%
