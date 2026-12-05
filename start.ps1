param(
    [string]$Target = 'fe'
)

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$feDir = Join-Path $root 'frontend'
$logDir = 'C:\tmp\workspace\log'
if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Force -Path $logDir | Out-Null }

function Test-Port {
    param([int]$Port)
    $c = @(Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue)
    if ($c.Count -gt 0) { return $c[0].OwningProcess }
    return 0
}

function Start-Frontend {
    $pid5173 = Test-Port 5173
    if ($pid5173 -ne 0) {
        Write-Host ("   [skip] 5173 already in use - PID " + $pid5173) -ForegroundColor Yellow
        return
    }
    if (-not (Test-Path $feDir)) { Write-Host "   [error] frontend folder not found" -ForegroundColor Red; return }
    $log = Join-Path $logDir 'vite.log'
    $p = Start-Process -FilePath 'cmd.exe' `
        -ArgumentList '/c', "npx vite --port 5173 --strictPort > $log 2>&1" `
        -WorkingDirectory $feDir -WindowStyle Hidden -PassThru
    Write-Host ("   [ok] vite started - launcher PID " + $p.Id) -ForegroundColor Green
    Write-Host ("        log : " + $log) -ForegroundColor DarkGray
}

function Start-Backend {
    $pid8082 = Test-Port 8082
    if ($pid8082 -ne 0) {
        Write-Host ("   [skip] 8082 already in use - PID " + $pid8082) -ForegroundColor Yellow
        return
    }
    $log = Join-Path $logDir 'server.log'
    $p = Start-Process -FilePath 'cmd.exe' `
        -ArgumentList '/c', "mvn -o spring-boot:run > $log 2>&1" `
        -WorkingDirectory $root -WindowStyle Minimized -PassThru
    Write-Host ("   [ok] spring-boot started - launcher PID " + $p.Id) -ForegroundColor Green
    Write-Host ("        log : " + $log) -ForegroundColor DarkGray
}

Write-Host '=========================================================='
Write-Host ("   CRS2.0 START   target: " + $Target)
Write-Host ("   root: " + $root)
Write-Host '=========================================================='

switch ($Target.ToLower()) {
    'be'       { Write-Host ''; Write-Host '[backend]  Spring Boot  port 8082'; Start-Backend }
    'backend'  { Write-Host ''; Write-Host '[backend]  Spring Boot  port 8082'; Start-Backend }
    'all'      { Write-Host ''; Write-Host '[backend]  Spring Boot  port 8082'; Start-Backend
                 Write-Host ''; Write-Host '[frontend] Vite dev     port 5173'; Start-Frontend }
    default    { Write-Host ''; Write-Host '[frontend] Vite dev     port 5173'; Start-Frontend }
}

Write-Host ''
Write-Host '----------------------------------------------------------'
Write-Host '   http://localhost:5173   (frontend dev)'
Write-Host '   http://localhost:8082   (backend)'
Write-Host '   stop.bat         -> stop both'
Write-Host '   stop.bat check   -> status only'
Write-Host '----------------------------------------------------------'

if ($Target.ToLower() -in @('fe', 'frontend', 'all')) {
    # wait briefly so the caller can report a live port
    for ($i = 0; $i -lt 20; $i++) {
        Start-Sleep -Milliseconds 500
        if ((Test-Port 5173) -ne 0) {
            Write-Host ("   [up] 5173 listening - PID " + (Test-Port 5173)) -ForegroundColor Green
            break
        }
        if ($i -eq 19) { Write-Host '   [warn] 5173 not listening yet - check the log' -ForegroundColor Yellow }
    }
}
