# Flutter Environment Setup Script
# This script sets up the PATH for Flutter and related tools

Write-Host "============================================="
Write-Host "   SETTING UP FLUTTER ENVIRONMENT"
Write-Host "============================================="

# Define Flutter and related paths
$flutterPath = "C:\flutter\bin"
$npmPath = "Z:\home\bobthebuilder\.npm-global"
$flutterFirePath = "C:\Users\damnd\AppData\Local\Pub\Cache\bin"

# Verify paths exist before adding to PATH
Write-Host "-> Checking paths..."
$pathsToAdd = @()
if (Test-Path $flutterPath) {
    $pathsToAdd += $flutterPath
    Write-Host "   ✓ Flutter path found: $flutterPath" -ForegroundColor Green
} else {
    Write-Host "   ✗ Flutter path not found: $flutterPath" -ForegroundColor Red
}

if (Test-Path $npmPath) {
    $pathsToAdd += $npmPath
    Write-Host "   ✓ NPM path found: $npmPath" -ForegroundColor Green
} else {
    Write-Host "   ⚠ NPM path not found: $npmPath" -ForegroundColor Yellow
}

if (Test-Path $flutterFirePath) {
    $pathsToAdd += $flutterFirePath
    Write-Host "   ✓ FlutterFire path found: $flutterFirePath" -ForegroundColor Green
} else {
    Write-Host "   ⚠ FlutterFire path not found: $flutterFirePath" -ForegroundColor Yellow
}

# Add paths to current session PATH (only if they exist)
if ($pathsToAdd.Count -gt 0) {
    Write-Host "-> Adding paths to session PATH..."
    $env:Path = ($pathsToAdd -join ";") + ";" + $env:Path
} else {
    Write-Host "   ERROR: No valid paths found!" -ForegroundColor Red
    exit 1
}

# Verify Flutter installation
Write-Host "-> Verifying Flutter installation..."
try {
    $flutterVersion = (flutter --version 2>&1 | Select-Object -First 1)
    Write-Host "   Flutter: $flutterVersion" -ForegroundColor Green
    
    # Check if Flutter doctor passes
    Write-Host "-> Running flutter doctor..."
    flutter doctor
} catch {
    Write-Host "   ERROR: Flutter not found at $flutterPath" -ForegroundColor Red
    Write-Host "   Please verify Flutter is installed at: $flutterPath" -ForegroundColor Yellow
    exit 1
}

Write-Host "============================================="
Write-Host "   Flutter environment is ready!"
Write-Host "   You can now run: flutter run -d chrome"
Write-Host "============================================="

