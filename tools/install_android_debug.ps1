param(
    [string]$ApkPath = "builds\android\dungeon_trial_v0_1_debug.apk",
    [string]$PackageName = "com.dungeontrial.v01",
    [string]$AndroidSdkPath = "C:\Users\Lenovo\AppData\Local\Android\Sdk",
    [int]$LogSeconds = 8,
    [string]$DeviceSerial = "",
    [switch]$NoIncremental
)

$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $ProjectRoot

$ResolvedApkPath = Join-Path $ProjectRoot $ApkPath
if (-not (Test-Path $ResolvedApkPath)) {
    throw "APK not found: $ResolvedApkPath. Run the Android debug export first."
}

$TempDir = Join-Path $ProjectRoot ".godot-user\temp"
New-Item -ItemType Directory -Force -Path $TempDir | Out-Null
$InstallLogPath = Join-Path $TempDir "android-install-check.log"
$LogcatPath = Join-Path $TempDir "android-launch-logcat.log"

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

function Get-ReadyDeviceEntriesWithRetry {
	param([int]$MaxAttempts = 6)

	for ($Attempt = 1; $Attempt -le $MaxAttempts; $Attempt++) {
		$DeviceEntries = Get-AdbDeviceEntries
		$ReadyDeviceEntries = @($DeviceEntries | Where-Object { $_.State -eq "device" })
		if ($ReadyDeviceEntries.Count -gt 0) {
			return [PSCustomObject]@{
				All = $DeviceEntries
				Ready = $ReadyDeviceEntries
			}
		}
		if ($Attempt -lt $MaxAttempts) {
			Write-Host "Waiting for Android device to become ready ($Attempt/$MaxAttempts)..."
			& $AdbPath wait-for-device
			Start-Sleep -Seconds 2
		}
	}

	return [PSCustomObject]@{
		All = Get-AdbDeviceEntries
		Ready = @()
	}
}

$DeviceState = Get-ReadyDeviceEntriesWithRetry
$DeviceEntries = @($DeviceState.All)
$ReadyDeviceEntries = @($DeviceState.Ready)
if ($ReadyDeviceEntries.Count -le 0) {
    $BlockedDeviceEntries = @($DeviceEntries | Where-Object { $_.State -ne "device" })
    if ($BlockedDeviceEntries.Count -gt 0) {
        Write-Host "Android device/emulator is connected but not ready:"
        foreach ($Entry in $BlockedDeviceEntries) {
            Write-Host "  $($Entry.Raw)"
        }
        Write-Host "If the state is unauthorized, accept the USB debugging prompt on the device. If offline, reconnect or restart adb."
        exit 4
    }
    Write-Host "No Android device or emulator is connected."
    Write-Host "Next step: connect a phone with USB debugging enabled or start an emulator, then rerun:"
    Write-Host "powershell -ExecutionPolicy Bypass -File tools\install_android_debug.ps1"
    exit 2
}

$DeviceSerials = @()
foreach ($Entry in $ReadyDeviceEntries) {
    $DeviceSerials += $Entry.Serial
}

$SelectedDeviceSerial = $DeviceSerial.Trim()
if ($SelectedDeviceSerial.Length -gt 0) {
    if (-not ($DeviceSerials -contains $SelectedDeviceSerial)) {
        Write-Host "Requested device was not found: $SelectedDeviceSerial"
        Write-Host "Connected devices:"
        foreach ($Serial in $DeviceSerials) {
            Write-Host "  $Serial"
        }
        exit 3
    }
} elseif ($DeviceSerials.Count -eq 1) {
    $SelectedDeviceSerial = $DeviceSerials[0]
} else {
    Write-Host "Multiple Android devices/emulators are connected. Choose one with -DeviceSerial."
    foreach ($Serial in $DeviceSerials) {
        Write-Host "  powershell -ExecutionPolicy Bypass -File tools\install_android_debug.ps1 -DeviceSerial $Serial"
    }
    exit 3
}

$AdbTargetArgs = @("-s", $SelectedDeviceSerial)
Write-Host "Selected device: $SelectedDeviceSerial"
"Selected device: $SelectedDeviceSerial" | Out-File -FilePath $InstallLogPath -Encoding UTF8

$InstallArgs = @("install")
if ($NoIncremental) {
    $InstallArgs += "--no-incremental"
}
$InstallArgs += @("-r", $ResolvedApkPath)

Write-Host "Installing $ResolvedApkPath"
Write-Host "adb $($AdbTargetArgs -join ' ') $($InstallArgs -join ' ')" | Tee-Object -Append -FilePath $InstallLogPath
$InstallSucceeded = $false
$InstallExitCode = 0
for ($Attempt = 1; $Attempt -le 3; $Attempt++) {
    if ($Attempt -gt 1) {
        Write-Host "Retrying adb install after transient device issue ($Attempt/3)..."
        & $AdbPath @AdbTargetArgs wait-for-device
        Start-Sleep -Seconds 2
    }
    & $AdbPath @AdbTargetArgs @InstallArgs | Tee-Object -Append -FilePath $InstallLogPath
    $InstallExitCode = $LASTEXITCODE
    if ($InstallExitCode -eq 0) {
        $InstallSucceeded = $true
        break
    }
}
if (-not $InstallSucceeded) {
    throw "adb install failed with exit code $InstallExitCode"
}

Write-Host "Clearing device logcat"
& $AdbPath @AdbTargetArgs logcat -c

Write-Host "Launching $PackageName"
& $AdbPath @AdbTargetArgs shell monkey -p $PackageName -c android.intent.category.LAUNCHER 1
if ($LASTEXITCODE -ne 0) {
    throw "adb launch failed with exit code $LASTEXITCODE"
}

Write-Host "Capturing package info"
& $AdbPath @AdbTargetArgs shell dumpsys package $PackageName | Select-String -Pattern "versionName|versionCode|firstInstallTime|lastUpdateTime" | Tee-Object -Append -FilePath $InstallLogPath

Write-Host "Capturing logcat for $LogSeconds seconds"
$LogcatProcess = Start-Process -FilePath $AdbPath -ArgumentList ($AdbTargetArgs + @("logcat", "-v", "time")) -NoNewWindow -RedirectStandardOutput $LogcatPath -PassThru
Start-Sleep -Seconds $LogSeconds
if (-not $LogcatProcess.HasExited) {
    Stop-Process -Id $LogcatProcess.Id -Force
}

Write-Host "Install and launch completed."
Write-Host "Install log: $InstallLogPath"
Write-Host "Launch logcat: $LogcatPath"
Write-Host "Analyzing launch logs"
$AnalyzerPath = Join-Path $PSScriptRoot "analyze_android_launch_logs.ps1"
if (Test-Path $AnalyzerPath) {
    & powershell -ExecutionPolicy Bypass -File $AnalyzerPath -InstallLogPath $InstallLogPath -LogcatPath $LogcatPath -PackageName $PackageName
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Launch log analysis found warnings. Check the log files above before marking mobile smoke test as passed."
    }
} else {
    Write-Host "Launch log analyzer not found: $AnalyzerPath"
}
Write-Host "Please verify touch controls, upgrades, Boss rewards, settlement, and restart on device."
