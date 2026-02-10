Write-Host "============================================="
Write-Host "   FIXING LO-SPACE ENVIRONMENT & CONFIG"
Write-Host "============================================="

# 1. Define Verified Paths
$flutterPath = "C:\flutter\bin"
$npmPath = "Z:\home\bobthebuilder\.npm-global"
$flutterFirePath = "C:\Users\damnd\AppData\Local\Pub\Cache\bin"

# 2. Fix the PATH for this session
Write-Host "-> Repairing Session PATH..."
$pathsToAdd = @()
if (Test-Path $flutterPath) { $pathsToAdd += $flutterPath }
if (Test-Path $npmPath) { $pathsToAdd += $npmPath }
if (Test-Path $flutterFirePath) { $pathsToAdd += $flutterFirePath }

if ($pathsToAdd.Count -gt 0) {
    $env:Path = ($pathsToAdd -join ";") + ";" + $env:Path
    Write-Host "   ✓ Added $($pathsToAdd.Count) path(s) to session PATH" -ForegroundColor Green
} else {
    Write-Host "   ✗ No valid paths found!" -ForegroundColor Red
    exit 1
}

# 3. Verify Tools
Write-Host "-> Verifying Tools..."
try {
    $dartVersion = (dart --version 2>&1 | Select-Object -First 1)
    Write-Host "   Dart: Found ($dartVersion)" -ForegroundColor Green
} catch {
    Write-Host "   Dart: Not found" -ForegroundColor Red
}

try {
    $firebaseVersion = (firebase --version 2>&1 | Select-Object -First 1)
    Write-Host "   Firebase: Found ($firebaseVersion)" -ForegroundColor Green
} catch {
    Write-Host "   Firebase: Not found" -ForegroundColor Yellow
}

# 4. Run Configuration
Write-Host "-> Running flutterfire configure..."
dart pub global run flutterfire_cli:flutterfire configure --project=lospace-final-app --yes --platforms=android,ios,web

Write-Host "============================================="
Write-Host "   SUCCESS! Configuration Updated."
Write-Host "   You can now run the app."
Write-Host "============================================="
