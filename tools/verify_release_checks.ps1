param(
    [string]$GodotConsole = "tools\godot-portable\Godot_v4.6.3-stable_win64_console.exe",
    [string]$DebugApkPath = "builds\android\dungeon_trial_v0_1_debug.apk"
)

$ErrorActionPreference = "Stop"

function Invoke-Check {
    param(
        [string]$Name,
        [scriptblock]$Command
    )

    Write-Host ""
    Write-Host "== $Name =="
    & $Command
    if ($LASTEXITCODE -ne 0) {
        throw "$Name failed with exit code $LASTEXITCODE"
    }
    Write-Host "PASS: $Name"
}

$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $ProjectRoot

if (-not (Test-Path $GodotConsole)) {
    throw "Godot console not found: $GodotConsole"
}

$TempDir = Join-Path $ProjectRoot ".godot-user\temp"
New-Item -ItemType Directory -Force -Path $TempDir | Out-Null

Invoke-Check "Project headless load" {
    & $GodotConsole --headless --path . --log-file (Join-Path $TempDir "headless-check.log") --quit
}

Invoke-Check "Projectile followup regression" {
    & $GodotConsole --headless --path . --script "res://tools/verify_projectile_followup.gd"
}

Invoke-Check "Multishot projectile regression" {
    & $GodotConsole --headless --path . --script "res://tools/verify_multishot_projectiles.gd"
}

Invoke-Check "Upgrade and boss reward panel regression" {
    & $GodotConsole --headless --path . --script "res://tools/verify_upgrade_boss_panels.gd"
}

Write-Host ""
Write-Host "== Export readiness notes =="
$ExportPresetPath = Join-Path $ProjectRoot "export_presets.cfg"
if (Test-Path $ExportPresetPath) {
    $ExportPresetText = Get-Content $ExportPresetPath -Raw
    if ($ExportPresetText -match "architectures/arm64-v8a=true") {
        Write-Host "PASS: Android arm64-v8a export enabled"
    } else {
        Write-Host "WARN: Android arm64-v8a export is not enabled"
    }
    if ($ExportPresetText -match "architectures/x86_64=true") {
        Write-Host "PASS: Android x86_64 export enabled for emulator smoke tests"
    } else {
        Write-Host "WARN: Android x86_64 export is disabled; x86_64 emulators will fail with INSTALL_FAILED_NO_MATCHING_ABIS"
    }
} else {
    Write-Host "WARN: export_presets.cfg not found"
}

$ResolvedDebugApkPath = Join-Path $ProjectRoot $DebugApkPath
if (Test-Path $ResolvedDebugApkPath) {
    $ApkItem = Get-Item $ResolvedDebugApkPath
    $ApkSizeMiB = [math]::Round($ApkItem.Length / 1MB, 1)
    Write-Host "PASS: Debug APK exists ($ApkSizeMiB MiB): $DebugApkPath"
} else {
    Write-Host "WARN: Debug APK missing: $DebugApkPath"
}

$TemplateRoot = Join-Path $ProjectRoot "tools\godot-portable\editor_data\export_templates\4.6.3.stable"
$AndroidDebugTemplate = Join-Path $TemplateRoot "android_debug.apk"
$AndroidReleaseTemplate = Join-Path $TemplateRoot "android_release.apk"
if (Test-Path $AndroidDebugTemplate) {
    Write-Host "PASS: Android debug template present"
} else {
    Write-Host "WARN: Android debug template missing: $AndroidDebugTemplate"
}
if (Test-Path $AndroidReleaseTemplate) {
    Write-Host "PASS: Android release template present"
} else {
    Write-Host "WARN: Android release template missing: $AndroidReleaseTemplate"
}

$EditorSettings = Join-Path $ProjectRoot "tools\godot-portable\editor_data\editor_settings-4.6.tres"
if (Test-Path $EditorSettings) {
    $SettingsText = Get-Content $EditorSettings -Raw
    $JavaMatch = [regex]::Match($SettingsText, 'export/android/java_sdk_path = "([^"]+)"')
    $AndroidSdkMatch = [regex]::Match($SettingsText, 'export/android/android_sdk_path = "([^"]+)"')
    if ($JavaMatch.Success -and (Test-Path $JavaMatch.Groups[1].Value)) {
        Write-Host "PASS: Java SDK path exists"
    } else {
        Write-Host "WARN: Java SDK path missing or not configured"
    }
    if ($AndroidSdkMatch.Success -and (Test-Path $AndroidSdkMatch.Groups[1].Value)) {
        Write-Host "PASS: Android SDK path exists"
    } else {
        Write-Host "WARN: Android SDK path missing or not configured"
    }
} else {
    Write-Host "WARN: Editor settings not found: $EditorSettings"
}

Write-Host ""
Write-Host "== Android device notes =="
$AdbPath = "C:\Users\Lenovo\AppData\Local\Android\Sdk\platform-tools\adb.exe"
if ($EditorSettings -and (Test-Path $EditorSettings)) {
    $SettingsText = Get-Content $EditorSettings -Raw
    $AndroidSdkMatch = [regex]::Match($SettingsText, 'export/android/android_sdk_path = "([^"]+)"')
    if ($AndroidSdkMatch.Success) {
        $AdbPath = Join-Path $AndroidSdkMatch.Groups[1].Value "platform-tools\adb.exe"
    }
}
if (Test-Path $AdbPath) {
    Write-Host "PASS: adb exists"
    $DeviceEntries = @()
    $RawDeviceLines = & $AdbPath devices -l | Select-Object -Skip 1 | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }
    foreach ($DeviceLine in $RawDeviceLines) {
        $Parts = $DeviceLine.Trim() -split "\s+"
        if ($Parts.Count -lt 2) {
            continue
        }
        $DeviceEntries += [PSCustomObject]@{
            Serial = $Parts[0]
            State = $Parts[1]
            Raw = $DeviceLine.Trim()
        }
    }
    $ReadyDeviceEntries = @($DeviceEntries | Where-Object { $_.State -eq "device" })
    $BlockedDeviceEntries = @($DeviceEntries | Where-Object { $_.State -ne "device" })
    if ($ReadyDeviceEntries.Count -gt 0) {
        Write-Host "PASS: Android device/emulator connected"
        foreach ($Entry in $ReadyDeviceEntries) {
            Write-Host "  $($Entry.Raw)"
        }
    } elseif ($BlockedDeviceEntries.Count -gt 0) {
        Write-Host "WARN: Android device/emulator connected but not ready"
        foreach ($Entry in $BlockedDeviceEntries) {
            Write-Host "  $($Entry.Raw)"
        }
        Write-Host "INFO: unauthorized means accept the USB debugging prompt; offline means reconnect or restart adb."
    } else {
        Write-Host "INFO: No Android device/emulator connected; run tools\install_android_debug.ps1 after connecting one."
    }
} else {
    Write-Host "WARN: adb not found"
}

Write-Host ""
Write-Host "Release checks completed."
