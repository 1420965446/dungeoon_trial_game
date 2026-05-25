param(
    [string]$AndroidSdkPath = "C:\Users\Lenovo\AppData\Local\Android\Sdk"
)

$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $ProjectRoot

$AdbPath = Join-Path $AndroidSdkPath "platform-tools\adb.exe"
if (-not (Test-Path $AdbPath)) {
    throw "adb not found: $AdbPath"
}

$RawLines = & $AdbPath devices -l | Select-Object -Skip 1 | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }
if (-not $RawLines -or $RawLines.Count -le 0) {
    Write-Host "No Android device or emulator is connected."
    Write-Host "Connect a phone with USB debugging enabled or start an emulator, then rerun this script."
    exit 2
}

Write-Host "Android devices/emulators:"
foreach ($Line in $RawLines) {
    $Parts = $Line.Trim() -split "\s+"
    if ($Parts.Count -lt 2) {
        continue
    }
    $Serial = $Parts[0]
    $State = $Parts[1]
    Write-Host "- $($Line.Trim())"
    if ($State -eq "device") {
        Write-Host "  Install command: powershell -ExecutionPolicy Bypass -File tools\install_android_debug.ps1 -DeviceSerial $Serial"
    } elseif ($State -eq "unauthorized") {
        Write-Host "  Action: accept the USB debugging authorization prompt on the device."
    } elseif ($State -eq "offline") {
        Write-Host "  Action: reconnect the device or restart adb with 'adb kill-server' then 'adb start-server'."
    } else {
        Write-Host "  Action: device is not ready; resolve ADB state '$State' before installing."
    }
}
