param(
    [string]$PackageName = "com.dungeontrial.v01",
    [string]$AndroidSdkPath = "C:\Users\Lenovo\AppData\Local\Android\Sdk",
    [string]$DeviceSerial = "",
    [switch]$Install,
    [switch]$ExerciseCampPurchase,
    [int]$LaunchWaitSeconds = 3,
    [int]$CombatWaitSeconds = 3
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

    $DeviceEntries = Get-AdbDeviceEntries
    $ReadyDeviceEntries = @($DeviceEntries | Where-Object { $_.State -eq "device" })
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
    param(
        [string]$Name,
        [string]$Label
    )

    $Path = Join-Path $SmokeDir $Name
    $Process = Start-Process -FilePath $AdbPath -ArgumentList ($AdbTargetArgs + @("exec-out", "screencap", "-p")) -RedirectStandardOutput $Path -NoNewWindow -Wait -PassThru
    if ($Process.ExitCode -ne 0) {
        throw "Failed to capture screenshot: $Name"
    }
    $Item = Get-Item $Path
    if ($Item.Length -lt 50000) {
        $script:Warnings += "$Label screenshot is unusually small ($($Item.Length) bytes). It may be a black frame."
    }
    Write-Host "Captured $Label screenshot: $Path ($([math]::Round($Item.Length / 1KB, 1)) KiB)"
}

function Get-LandscapeSize {
    $RawSize = (& $AdbPath @AdbTargetArgs shell wm size | Select-Object -First 1)
    $SizeMatch = [regex]::Match($RawSize, "(\d+)x(\d+)")
    if (-not $SizeMatch.Success) {
        throw "Unable to parse adb wm size output: $RawSize"
    }
    $Width = [int]$SizeMatch.Groups[1].Value
    $Height = [int]$SizeMatch.Groups[2].Value
    if ($Height -gt $Width) {
        $Temp = $Width
        $Width = $Height
        $Height = $Temp
    }
    return [PSCustomObject]@{
        Width = $Width
        Height = $Height
        Raw = $RawSize
    }
}

function Tap-Ratio {
    param([double]$XRatio, [double]$YRatio)
    $X = [int]($Screen.Width * $XRatio)
    $Y = [int]($Screen.Height * $YRatio)
    Invoke-Adb -AdbArgs @("shell", "input", "tap", "$X", "$Y")
}

function Swipe-Ratio {
    param([double]$X1Ratio, [double]$Y1Ratio, [double]$X2Ratio, [double]$Y2Ratio, [int]$DurationMs)
    $X1 = [int]($Screen.Width * $X1Ratio)
    $Y1 = [int]($Screen.Height * $Y1Ratio)
    $X2 = [int]($Screen.Width * $X2Ratio)
    $Y2 = [int]($Screen.Height * $Y2Ratio)
    Invoke-Adb -AdbArgs @("shell", "input", "swipe", "$X1", "$Y1", "$X2", "$Y2", "$DurationMs")
}

$SelectedDeviceSerial = Resolve-DeviceSerial -RequestedSerial $DeviceSerial
$AdbTargetArgs = @("-s", $SelectedDeviceSerial)
$SmokeDir = Join-Path $ProjectRoot ".godot-user\temp\mobile-smoke"
New-Item -ItemType Directory -Force -Path $SmokeDir | Out-Null
$Warnings = @()

Write-Host "Selected device: $SelectedDeviceSerial"
if ($Install) {
    & powershell -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "install_android_debug.ps1") -AndroidSdkPath $AndroidSdkPath -DeviceSerial $SelectedDeviceSerial -LogSeconds 3
    if ($LASTEXITCODE -ne 0) {
        throw "Install step failed."
    }
}

$Screen = Get-LandscapeSize
Write-Host "Device screen: $($Screen.Raw); smoke coordinates use landscape $($Screen.Width)x$($Screen.Height)."

Write-Host "Clearing logcat and launching $PackageName"
Invoke-Adb -AdbArgs @("logcat", "-c")
Invoke-Adb -AdbArgs @("shell", "am", "force-stop", $PackageName)
Invoke-Adb -AdbArgs @("shell", "monkey", "-p", $PackageName, "-c", "android.intent.category.LAUNCHER", "1")
Start-Sleep -Seconds $LaunchWaitSeconds

Capture-Screenshot "01_menu.png" "menu"

Write-Host "Opening menu archetype overlay"
Tap-Ratio 0.63 0.35
Start-Sleep -Seconds 1
Capture-Screenshot "01a_archetype_overlay.png" "archetype overlay"
Tap-Ratio 0.44 0.76
Start-Sleep -Milliseconds 600

Write-Host "Opening menu camp overlay"
Tap-Ratio 0.63 0.42
Start-Sleep -Seconds 1
Capture-Screenshot "01b_camp_overlay.png" "camp overlay"
if ($ExerciseCampPurchase) {
    Write-Host "Buying recommended camp blessing"
    Tap-Ratio 0.44 0.47
    Start-Sleep -Seconds 1
    Capture-Screenshot "01d_camp_after_purchase.png" "camp overlay after purchase"
    Write-Host "Returning home after camp purchase"
    Tap-Ratio 0.62 0.71
    Start-Sleep -Seconds 1
    Capture-Screenshot "01e_menu_after_camp_purchase.png" "menu after camp purchase"
    Write-Host "Re-opening camp overlay after purchase"
    Tap-Ratio 0.63 0.42
    Start-Sleep -Milliseconds 700
}
Tap-Ratio 0.62 0.71
Start-Sleep -Milliseconds 600

Write-Host "Opening menu report overlay"
Tap-Ratio 0.63 0.61
Start-Sleep -Seconds 1
Capture-Screenshot "01c_report_overlay.png" "report overlay"
Tap-Ratio 0.50 0.61
Start-Sleep -Milliseconds 600

Write-Host "Tapping Start Game"
Tap-Ratio 0.63 0.50
Start-Sleep -Seconds $CombatWaitSeconds
Capture-Screenshot "02_combat_entry.png" "combat entry"

Write-Host "Opening combat detail panel"
Tap-Ratio 0.835 0.067
Start-Sleep -Seconds 1
Capture-Screenshot "03_detail_open.png" "detail panel"
Tap-Ratio 0.835 0.067
Start-Sleep -Milliseconds 500

Write-Host "Exercising touch controls"
Swipe-Ratio 0.14 0.78 0.22 0.78 650
Swipe-Ratio 0.88 0.78 0.88 0.78 900
Tap-Ratio 0.88 0.61
Start-Sleep -Seconds 1
Capture-Screenshot "04_after_touch_inputs.png" "post-input"

Write-Host "Tapping Restart on settlement if visible"
Tap-Ratio 0.47 0.80
Start-Sleep -Seconds 2
Capture-Screenshot "05_after_restart.png" "post-restart"

$LogcatPath = Join-Path $ProjectRoot ".godot-user\temp\android-touch-smoke-logcat.log"
& $AdbPath @AdbTargetArgs logcat -d -v time | Out-File -FilePath $LogcatPath -Encoding UTF8
Write-Host "Touch smoke logcat: $LogcatPath"

$AnalyzerPath = Join-Path $PSScriptRoot "analyze_android_launch_logs.ps1"
if (Test-Path $AnalyzerPath) {
    & powershell -ExecutionPolicy Bypass -File $AnalyzerPath -LogcatPath $LogcatPath -PackageName $PackageName
    if ($LASTEXITCODE -ne 0) {
        $Warnings += "Launch log analyzer found warnings."
    }
}

$ActivityText = (& $AdbPath @AdbTargetArgs shell dumpsys activity activities | Select-String -Pattern "ResumedActivity|topResumedActivity|$PackageName" | Select-Object -First 8 | Out-String).Trim()
if ($ActivityText -notmatch [regex]::Escape($PackageName)) {
    $Warnings += "The game package was not found in the resumed activity summary."
}

if ($Warnings.Count -eq 0) {
    Write-Host "Android touch smoke completed without obvious launch/render warnings."
    exit 0
}

Write-Host "Android touch smoke completed with warnings:"
foreach ($Warning in $Warnings) {
    Write-Host "- $Warning"
}
exit 1
