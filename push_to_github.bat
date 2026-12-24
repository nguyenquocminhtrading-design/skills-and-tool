@echo off
setlocal EnableExtensions
chcp 65001 >nul

cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0push_to_github.ps1" %*
set "RC=%ERRORLEVEL%"
endlocal & exit /b %RC%
