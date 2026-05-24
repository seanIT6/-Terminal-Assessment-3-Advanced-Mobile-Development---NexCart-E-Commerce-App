# Pull NexCart SQLite database from a connected Android device/emulator
# into this folder so you can open it in Cursor (SQLite extension) or DB Browser.
#
# If PowerShell blocks scripts, use either:
#   .\scripts\pull_sqlite.bat
#   powershell -ExecutionPolicy Bypass -File .\scripts\pull_sqlite.ps1
#
# Prerequisites:
#   1. App installed via `flutter run` on Android (debug build).
#   2. Place at least one order in the app.
#   3. Android emulator running OR phone connected with USB debugging.

$ErrorActionPreference = "Stop"
$package = "com.example.mobdev.mobdev_final_app"
$outDir = Join-Path $PSScriptRoot "..\local_db"
$outFile = Join-Path $outDir "mobdev_store.db"

function Find-Adb {
    if (Get-Command adb -ErrorAction SilentlyContinue) { return "adb" }
    $candidates = @(
        "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe",
        "$env:ANDROID_HOME\platform-tools\adb.exe",
        "$env:ANDROID_SDK_ROOT\platform-tools\adb.exe"
    )
    foreach ($p in $candidates) {
        if ($p -and (Test-Path $p)) { return $p }
    }
    return $null
}

function Test-DbFile([string]$Path) {
    return (Test-Path $Path) -and ((Get-Item $Path).Length -gt 100)
}

$adb = Find-Adb
if (-not $adb) {
    Write-Host "adb not found. Install Android SDK platform-tools or add adb to PATH." -ForegroundColor Red
    Write-Host "Download: https://developer.android.com/tools/releases/platform-tools" -ForegroundColor Yellow
    exit 1
}

$devices = & $adb devices | Select-String "device$"
if (-not $devices) {
    Write-Host "No Android device/emulator connected. Start an emulator or connect your phone." -ForegroundColor Red
    exit 1
}

New-Item -ItemType Directory -Force -Path $outDir | Out-Null
if (Test-Path $outFile) { Remove-Item $outFile -Force }

Write-Host "Exporting database from $package ..." -ForegroundColor Cyan

# Method 1: stream DB bytes via run-as (works on debug builds, no SD card needed)
cmd /c "`"$adb`" exec-out run-as $package cat databases/mobdev_store.db > `"$outFile`""

if (-not (Test-DbFile $outFile)) {
    Write-Host "Method 1 failed. Trying emulator direct pull..." -ForegroundColor Yellow
    if (Test-Path $outFile) { Remove-Item $outFile -Force }
    & $adb pull "/data/data/$package/databases/mobdev_store.db" $outFile 2>$null
}

if (-not (Test-DbFile $outFile)) {
    Write-Host ""
    Write-Host "Could not pull the database. Make sure:" -ForegroundColor Red
    Write-Host "  - You ran: flutter run  (on Android, debug build)" -ForegroundColor Yellow
    Write-Host "  - You placed at least one order in the app" -ForegroundColor Yellow
    Write-Host "  - The emulator/phone is still connected (adb devices)" -ForegroundColor Yellow
    exit 1
}

Write-Host ""
Write-Host "Success! Database saved to:" -ForegroundColor Green
Write-Host "  $outFile"
Write-Host ""
Write-Host "Open in Cursor:" -ForegroundColor Cyan
Write-Host "  1. Extensions (Ctrl+Shift+X) -> search 'SQLite Viewer' -> Install"
Write-Host "  2. Open local_db/mobdev_store.db"
Write-Host "  3. Browse the 'orders' table"
Write-Host ""
Write-Host "Or use DB Browser: https://sqlitebrowser.org/" -ForegroundColor Cyan
