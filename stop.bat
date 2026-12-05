@echo off
chcp 65001 >nul
setlocal EnableExtensions
title CRS2.0 STOP
cd /d "%~dp0"

rem ---------------------------------------------------------------
rem  CRS2.0 STOP
rem    stop.bat         -> 5173(Vite) + 8082(Boot) + CRS2.0 java 종료
rem    stop.bat check   -> 종료 없이 현재 상태만 확인
rem ---------------------------------------------------------------

set "MODE=stop"
if /i "%~1"=="check" set "MODE=check"
if /i "%~1"=="-c"    set "MODE=check"
if /i "%~1"=="--check" set "MODE=check"

echo ==========================================================
if /i "%MODE%"=="check" (
  echo    CRS2.0 STATUS CHECK  ^(nothing will be stopped^)
) else (
  echo    CRS2.0 STOP
)
echo    root: %~dp0
echo ==========================================================

echo.
echo [1/3] Vite dev server   port 5173
call :handlePort 5173

echo.
echo [2/3] Spring Boot       port 8082
call :handlePort 8082

echo.
echo [3/3] Project java.exe  ^(command line contains CRS2.0^)
call :handleJava

echo.
echo ----------------------------------------------------------
if /i "%MODE%"=="check" (
  echo    Current status
) else (
  echo    Result
)
powershell -NoProfile -ExecutionPolicy Bypass -Command "$r=@(Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue | Where-Object { $_.LocalPort -in 5173,8082 }); if($r.Count -eq 0){ Write-Host '   5173 / 8082 : no listener (stopped)' -ForegroundColor Green } else { foreach($x in $r){ Write-Host ('   port ' + $x.LocalPort + ' : still listening - PID ' + $x.OwningProcess) -ForegroundColor Red } }"
echo ----------------------------------------------------------

if /i not "%MODE%"=="check" (
  echo.
  ping -n 3 127.0.0.1 >nul 2>&1
)
exit /b 0

rem ---------------------------------------------------------------
:handlePort
set "PORT=%~1"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$p=%PORT%; $c=@(Get-NetTCPConnection -LocalPort $p -State Listen -ErrorAction SilentlyContinue); if($c.Count -eq 0){ Write-Host ('   port ' + $p + ' : not listening') -ForegroundColor DarkGray; exit 0 }; foreach($procId in ($c.OwningProcess | Sort-Object -Unique)){ $pr=Get-Process -Id $procId -ErrorAction SilentlyContinue; $n=if($pr){$pr.ProcessName}else{'unknown'}; if('%MODE%' -eq 'check'){ Write-Host ('   port ' + $p + ' : RUNNING  PID ' + $procId + ' (' + $n + ')') -ForegroundColor Cyan } else { Write-Host ('   port ' + $p + ' : kill PID ' + $procId + ' (' + $n + ')') -ForegroundColor Yellow; Stop-Process -Id $procId -Force -ErrorAction SilentlyContinue } }"
exit /b 0

rem ---------------------------------------------------------------
:handleJava
powershell -NoProfile -ExecutionPolicy Bypass -Command "$list=@(Get-CimInstance Win32_Process -ErrorAction SilentlyContinue | Where-Object { $_.Name -eq 'java.exe' -and $_.CommandLine -like '*CRS2.0*' }); if($list.Count -eq 0){ Write-Host '   no CRS2.0 java process' -ForegroundColor DarkGray; exit 0 }; foreach($x in $list){ if('%MODE%' -eq 'check'){ Write-Host ('   java RUNNING  PID ' + $x.ProcessId) -ForegroundColor Cyan } else { Write-Host ('   java kill PID ' + $x.ProcessId) -ForegroundColor Yellow; Stop-Process -Id $x.ProcessId -Force -ErrorAction SilentlyContinue } }"
exit /b 0
