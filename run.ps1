# GrainVision AI — start all services
$ErrorActionPreference = "Stop"
$Root = $PSScriptRoot
$FlutterBin = Join-Path $Root "tools\flutter\bin"

if (Test-Path $FlutterBin) {
    $env:Path = "$FlutterBin;$env:Path"
}

Write-Host "=== GrainVision AI ===" -ForegroundColor Green

# Backend API (port 3000)
$backendRunning = $false
try {
    $health = Invoke-RestMethod "http://localhost:3000/api/health" -TimeoutSec 2
    $backendRunning = $true
    Write-Host "[OK] Backend already running: http://localhost:3000" -ForegroundColor Cyan
} catch {
    Write-Host "Starting backend..." -ForegroundColor Yellow
    Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$Root\backend'; npm start"
    Start-Sleep -Seconds 3
}

# Flutter web app (port 8080)
if (Get-Command flutter -ErrorAction SilentlyContinue) {
    Write-Host "Setting up Flutter (first run may take several minutes)..." -ForegroundColor Yellow
    Set-Location (Join-Path $Root "mobile")
    flutter config --enable-web 2>$null
    if (-not (Test-Path "web\index.html")) {
        flutter create . --org com.grainvision --project-name grainvision_ai
    }
    flutter pub get
    flutter gen-l10n
    Write-Host "Launching app in Chrome: http://localhost:8080" -ForegroundColor Green
    flutter run -d chrome --web-port=8080
} else {
    Write-Host "Flutter not ready. Run once:" -ForegroundColor Red
    Write-Host "  git clone -b stable --depth 1 https://github.com/flutter/flutter.git tools\flutter"
    Write-Host "  tools\flutter\bin\flutter.bat --version"
    Write-Host "  .\run.ps1"
}
