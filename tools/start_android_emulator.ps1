param(
    [string]$AndroidSdkPath = "C:\Users\Lenovo\AppData\Local\Android\Sdk",
    [string]$AvdName = "",
    [switch]$List
)

$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $ProjectRoot

$EmulatorPath = Join-Path $AndroidSdkPath "emulator\emulator.exe"
if (-not (Test-Path $EmulatorPath)) {
    throw "Android emulator not found: $EmulatorPath"
}

$Avds = @(& $EmulatorPath -list-avds | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
if ($Avds.Count -le 0) {
    Write-Host "No Android Virtual Devices were found."
    Write-Host "Create an AVD in Android Studio Device Manager, then rerun this script."
    exit 2
}

if ($List -or $AvdName.Trim().Length -le 0) {
    Write-Host "Available Android Virtual Devices:"
    foreach ($Avd in $Avds) {
        Write-Host "  $Avd"
        Write-Host "  Start command: powershell -ExecutionPolicy Bypass -File tools\start_android_emulator.ps1 -AvdName $Avd"
    }
    exit 0
}

$ResolvedAvdName = $AvdName.Trim()
if (-not ($Avds -contains $ResolvedAvdName)) {
    Write-Host "Requested AVD was not found: $ResolvedAvdName"
    Write-Host "Available Android Virtual Devices:"
    foreach ($Avd in $Avds) {
        Write-Host "  $Avd"
    }
    exit 3
}

Write-Host "Starting Android emulator: $ResolvedAvdName"
Start-Process -FilePath $EmulatorPath -ArgumentList @("-avd", $ResolvedAvdName)
Write-Host "After the emulator finishes booting, run:"
Write-Host "powershell -ExecutionPolicy Bypass -File tools\wait_android_boot.ps1"
Write-Host "powershell -ExecutionPolicy Bypass -File tools\list_android_devices.ps1"
