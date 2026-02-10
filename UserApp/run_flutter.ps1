# Run Flutter App Script
# This script sets up the environment and runs Flutter

param(
    [string]$Device = "chrome",
    [string]$FlutterPath = "C:\flutter\bin",
    [string]$NpmPath = "Z:\home\bobthebuilder\.npm-global",
    [string]$FlutterFirePath = "C:\Users\damnd\AppData\Local\Pub\Cache\bin"
)

# Verify and set up PATH
Write-Host "Setting up Flutter environment..." -ForegroundColor Cyan
$pathsToAdd = @()

if (Test-Path $FlutterPath) {
    $pathsToAdd += $FlutterPath
} else {
    Write-Host "WARNING: Flutter path not found: $FlutterPath" -ForegroundColor Yellow
}

if (Test-Path $NpmPath) {
    $pathsToAdd += $NpmPath
}

if (Test-Path $FlutterFirePath) {
    $pathsToAdd += $FlutterFirePath
}

if ($pathsToAdd.Count -gt 0) {
    $env:Path = ($pathsToAdd -join ";") + ";" + $env:Path
} else {
    Write-Host "ERROR: No valid paths found. Cannot run Flutter." -ForegroundColor Red
    exit 1
}

# Change to project directory
Set-Location $PSScriptRoot

# Verify Flutter is accessible
try {
    $null = flutter --version 2>&1
} catch {
    Write-Host "ERROR: Flutter command not available after PATH setup." -ForegroundColor Red
    Write-Host "Please check if Flutter is installed at: $FlutterPath" -ForegroundColor Yellow
    exit 1
}

# Run Flutter
Write-Host "Running Flutter on device: $Device" -ForegroundColor Cyan
flutter run -d $Device

