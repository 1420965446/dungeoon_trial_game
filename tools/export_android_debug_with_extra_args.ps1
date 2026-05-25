param(
    [string]$GodotConsole = "tools\godot-portable\Godot_v4.6.3-stable_win64_console.exe",
    [string]$ApkPath = "builds\android\dungeon_trial_v0_1_debug.apk",
    [ValidateSet("upgrade", "boss_reward", "game_over", "pause", "event")]
    [string]$PanelMode = "upgrade"
)

$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $ProjectRoot

if (-not (Test-Path $GodotConsole)) {
    throw "Godot console not found: $GodotConsole"
}

$ExportPresetPath = Join-Path $ProjectRoot "export_presets.cfg"
if (-not (Test-Path $ExportPresetPath)) {
    throw "export_presets.cfg not found: $ExportPresetPath"
}

$BackupPath = Join-Path $ProjectRoot ".godot-user\temp\export_presets.backup.cfg"
$TempLogPath = Join-Path $ProjectRoot ".godot-user\temp\android-export-panel-smoke.log"
$PanelArg = "--mobile-smoke-panel=$PanelMode"
$MutexName = "Global\DungeonTrialGodotExportPresets"
$Mutex = New-Object System.Threading.Mutex($false, $MutexName)
$HasMutex = $false

try {
    $HasMutex = $Mutex.WaitOne([TimeSpan]::FromMinutes(5))
    if (-not $HasMutex) {
        throw "Timed out waiting for export preset lock."
    }

    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $BackupPath) | Out-Null
    Copy-Item $ExportPresetPath $BackupPath -Force

    try {
        $OriginalText = Get-Content $ExportPresetPath -Raw
        if ($OriginalText -match 'command_line/extra_args="[^"]*"') {
            $PatchedText = [regex]::Replace($OriginalText, 'command_line/extra_args="[^"]*"', 'command_line/extra_args="' + $PanelArg + '"', 1)
        } else {
            $PatchedText = $OriginalText -replace '(?m)^(package/show_as_launcher_app=.*)$', "command_line/extra_args=`"$PanelArg`"`r`n`$1"
        }
        $Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
        [System.IO.File]::WriteAllText($ExportPresetPath, $PatchedText, $Utf8NoBom)

        & $GodotConsole --headless --path . --export-debug Android $ApkPath --log-file $TempLogPath
        if ($LASTEXITCODE -ne 0) {
            throw "Android export with extra args failed."
        }
    }
    finally {
        Copy-Item $BackupPath $ExportPresetPath -Force
    }
}
finally {
    if ($HasMutex) {
        $Mutex.ReleaseMutex()
    }
    $Mutex.Dispose()
}
