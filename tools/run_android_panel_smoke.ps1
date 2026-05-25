param(
    [string]$PackageName = "com.dungeontrial.v01",
    [string]$AndroidSdkPath = "C:\Users\Lenovo\AppData\Local\Android\Sdk",
    [string]$DeviceSerial = "",
    [ValidateSet("upgrade", "boss_reward", "game_over", "pause", "event")]
    [string]$PanelMode = "upgrade",
    [int]$LaunchWaitSeconds = 4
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

function Resolve-DeviceSerial {
    param([string]$RequestedSerial)

    $ReadyDeviceEntries = @(Get-AdbDeviceEntries | Where-Object { $_.State -eq "device" })
    if ($ReadyDeviceEntries.Count -le 0) {
        throw "No ready Android device/emulator is connected."
    }
    if ($RequestedSerial.Trim().Length -gt 0) {
        foreach ($Entry in $ReadyDeviceEntries) {
            if ($Entry.Serial -eq $RequestedSerial.Trim()) {
                return $Entry.Serial
            }
        }
        throw "Requested device was not found or not ready: $RequestedSerial"
    }
    if ($ReadyDeviceEntries.Count -eq 1) {
        return $ReadyDeviceEntries[0].Serial
    }
    Write-Host "Multiple Android devices/emulators are connected. Choose one with -DeviceSerial."
    foreach ($Entry in $ReadyDeviceEntries) {
        Write-Host "  $($Entry.Serial)"
    }
    exit 3
}

function Invoke-Adb {
    param([string[]]$AdbArgs)
    & $AdbPath @AdbTargetArgs @AdbArgs
    if ($LASTEXITCODE -ne 0) {
        throw "adb command failed: adb $($AdbTargetArgs -join ' ') $($AdbArgs -join ' ')"
    }
}

function Capture-Screenshot {
    param([string]$Name)

    $Path = Join-Path $SmokeDir $Name
    $Process = Start-Process -FilePath $AdbPath -ArgumentList ($AdbTargetArgs + @("exec-out", "screencap", "-p")) -RedirectStandardOutput $Path -NoNewWindow -Wait -PassThru
    if ($Process.ExitCode -ne 0) {
        throw "Failed to capture screenshot: $Name"
    }
    $Item = Get-Item $Path
    if ($Item.Length -lt 50000) {
        $script:Warnings += "$Name is unusually small ($($Item.Length) bytes). It may be a black frame."
    }
    Write-Host "Captured panel screenshot: $Path ($([math]::Round($Item.Length / 1KB, 1)) KiB)"
}

$SelectedDeviceSerial = Resolve-DeviceSerial -RequestedSerial $DeviceSerial
$AdbTargetArgs = @("-s", $SelectedDeviceSerial)
$SmokeDir = Join-Path $ProjectRoot ".godot-user\temp\mobile-smoke"
New-Item -ItemType Directory -Force -Path $SmokeDir | Out-Null
$Warnings = @()

Write-Host "Selected device: $SelectedDeviceSerial"
Write-Host "Re-exporting $PackageName with panel mode: $PanelMode"
& powershell -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "export_android_debug_with_extra_args.ps1") -PanelMode $PanelMode
if ($LASTEXITCODE -ne 0) {
    throw "Export step failed."
}

Write-Host "Installing panel smoke APK"
& powershell -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "install_android_debug.ps1") -AndroidSdkPath $AndroidSdkPath -DeviceSerial $SelectedDeviceSerial -LogSeconds 1 -NoIncremental
if ($LASTEXITCODE -ne 0) {
    throw "Install step failed."
}

Write-Host "Launching $PackageName with exported extra args"
Invoke-Adb -AdbArgs @("logcat", "-c")
Invoke-Adb -AdbArgs @("shell", "am", "force-stop", $PackageName)
Invoke-Adb -AdbArgs @(
    "shell",
    "am",
    "start",
    "-n",
    "$PackageName/com.godot.game.GodotAppLauncher"
)
Start-Sleep -Seconds $LaunchWaitSeconds

$ScreenshotName = switch ($PanelMode) {
    "upgrade" { "05_upgrade_panel.png" }
    "boss_reward" { "06_boss_reward_panel.png" }
    "game_over" { "07_game_over_panel.png" }
    "pause" { "08_pause_panel.png" }
    "event" { "09_event_panel.png" }
}
Capture-Screenshot $ScreenshotName

$LogcatPath = Join-Path $ProjectRoot ".godot-user\temp\android-panel-smoke-logcat-$PanelMode.log"
& $AdbPath @AdbTargetArgs logcat -d -v time | Out-File -FilePath $LogcatPath -Encoding UTF8
Write-Host "Panel smoke logcat: $LogcatPath"

$ExpectedPanelArg = "--mobile-smoke-panel=$PanelMode"
$LogcatText = (Get-Content $LogcatPath -Raw) -replace "`0", ""
if ($LogcatText -notmatch [regex]::Escape($ExpectedPanelArg)) {
    $Warnings += "Panel smoke launch log did not contain expected argument: $ExpectedPanelArg"
}

$AnalyzerPath = Join-Path $PSScriptRoot "analyze_android_launch_logs.ps1"
if (Test-Path $AnalyzerPath) {
    & powershell -ExecutionPolicy Bypass -File $AnalyzerPath -LogcatPath $LogcatPath -PackageName $PackageName
    if ($LASTEXITCODE -ne 0) {
        $Warnings += "Launch log analyzer found warnings."
    }
}

if ($Warnings.Count -eq 0) {
    Write-Host "Android panel smoke completed without obvious launch/render warnings."
    exit 0
}

Write-Host "Android panel smoke completed with warnings:"
foreach ($Warning in $Warnings) {
    Write-Host "- $Warning"
}
exit 1
