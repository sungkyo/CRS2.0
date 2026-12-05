@echo off
chcp 65001 >nul
setlocal EnableExtensions
title CRS2.0 START
cd /d "%~dp0"

rem ---------------------------------------------------------------
rem  CRS2.0 START  (thin wrapper for start.ps1)
rem    start.bat        -> frontend dev server only  (Vite, port 5173)
rem    start.bat be     -> backend only             (Spring Boot, 8082)
rem    start.bat all    -> backend + frontend
rem    stop  : stop.bat          /  status: stop.bat check
rem ---------------------------------------------------------------

if "%~1"=="" (
  powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0start.ps1" -Target fe
) else (
  powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0start.ps1" -Target %~1
)

echo.
pause
exit /b 0
