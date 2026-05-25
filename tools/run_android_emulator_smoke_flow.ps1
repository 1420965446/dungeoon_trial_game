param(
    [string]$AvdName = "Pixel_8",
    [string]$AndroidSdkPath = "C:\Users\Lenovo\AppData\Local\Android\Sdk",
    [int]$BootTimeoutSeconds = 180,
    [int]$LogSeconds = 8
)

$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $ProjectRoot

Write-Host "Starting emulator smoke flow for AVD: $AvdName"

& powershell -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "start_android_emulator.ps1") -AndroidSdkPath $AndroidSdkPath -AvdName $AvdName
if ($LASTEXITCODE -ne 0) {
    throw "Failed to start Android emulator flow."
}

& powershell -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "wait_android_boot.ps1") -AndroidSdkPath $AndroidSdkPath -TimeoutSeconds $BootTimeoutSeconds
if ($LASTEXITCODE -ne 0) {
    throw "Android emulator did not finish booting."
}

& powershell -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "list_android_devices.ps1") -AndroidSdkPath $AndroidSdkPath
if ($LASTEXITCODE -ne 0) {
    throw "No ready Android device was found after boot."
}

& powershell -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "install_android_debug.ps1") -AndroidSdkPath $AndroidSdkPath -LogSeconds $LogSeconds
if ($LASTEXITCODE -ne 0) {
    throw "Android debug install or launch failed."
}

Write-Host "Emulator smoke flow completed. Continue with tools\mobile_smoke_test.md on the emulator."
