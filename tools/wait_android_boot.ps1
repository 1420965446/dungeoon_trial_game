param(
    [string]$AndroidSdkPath = "C:\Users\Lenovo\AppData\Local\Android\Sdk",
    [int]$TimeoutSeconds = 180
)

$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $ProjectRoot

$AdbPath = Join-Path $AndroidSdkPath "platform-tools\adb.exe"
if (-not (Test-Path $AdbPath)) {
    throw "adb not found: $AdbPath"
}

function Get-AdbDeviceEntries {
    $Entries = @()
    $RawLines = & $AdbPath devices -l | Select-Object -Skip 1 | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }
    foreach ($Line in $RawLines) {
        $Parts = $Line.Trim() -split "\s+"
        if ($Parts.Count -lt 2) {
            continue
        }
        $Entries += [PSCustomObject]@{
            Serial = $Parts[0]
            State = $Parts[1]
            Raw = $Line.Trim()
        }
    }
    return $Entries
}

$Deadline = (Get-Date).AddSeconds($TimeoutSeconds)
while ((Get-Date) -lt $Deadline) {
    $DeviceEntries = Get-AdbDeviceEntries
    $ReadyDeviceEntries = @($DeviceEntries | Where-Object { $_.State -eq "device" })
    if ($ReadyDeviceEntries.Count -gt 0) {
        $Selected = $ReadyDeviceEntries[0]
        Write-Host "ADB device ready: $($Selected.Raw)"
        $BootCompleted = (& $AdbPath -s $Selected.Serial shell getprop sys.boot_completed).Trim()
        if ($BootCompleted -eq "1") {
            Write-Host "Android boot completed on $($Selected.Serial)."
            exit 0
        }
        Write-Host "Waiting for Android boot to complete on $($Selected.Serial)..."
    } elseif ($DeviceEntries.Count -gt 0) {
        Write-Host "Connected Android device is not ready yet:"
        foreach ($Entry in $DeviceEntries) {
            Write-Host "  $($Entry.Raw)"
        }
    } else {
        Write-Host "Waiting for Android device or emulator to appear..."
    }
    Start-Sleep -Seconds 5
}

Write-Host "Timed out waiting for Android boot after $TimeoutSeconds seconds."
exit 2
