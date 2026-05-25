param(
    [string]$InstallLogPath = ".godot-user\temp\android-install-check.log",
    [string]$LogcatPath = ".godot-user\temp\android-launch-logcat.log",
    [string]$PackageName = "com.dungeontrial.v01"
)

$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $ProjectRoot

$Warnings = @()
$PackagePattern = [regex]::Escape($PackageName)

if (-not (Test-Path $InstallLogPath)) {
    $Warnings += "Install log not found: $InstallLogPath"
} else {
    $InstallText = (Get-Content $InstallLogPath -Raw) -replace "`0", ""
    if ($InstallText -notmatch "Success" -and $InstallText -notmatch "versionName") {
        $Warnings += "Install log does not clearly show a successful install or package info."
    }
}

if (-not (Test-Path $LogcatPath)) {
    $Warnings += "Launch logcat not found: $LogcatPath"
} else {
    $LogText = (Get-Content $LogcatPath -Raw) -replace "`0", ""
    $FailureChecks = @(
        @{ Label = "FATAL EXCEPTION"; Pattern = "FATAL EXCEPTION" },
        @{ Label = "ANR in package"; Pattern = "ANR in\s+$PackagePattern" },
        @{ Label = "Force finishing package activity"; Pattern = "Force finishing activity.*$PackagePattern" },
        @{ Label = "INSTALL_FAILED"; Pattern = "INSTALL_FAILED" },
        @{ Label = "Permission Denial for package"; Pattern = "Permission Denial.*$PackagePattern" },
        @{ Label = "ClassNotFoundException"; Pattern = "ClassNotFoundException" },
        @{ Label = "UnsatisfiedLinkError"; Pattern = "UnsatisfiedLinkError" },
        @{ Label = "No implementation found"; Pattern = "No implementation found" },
        @{ Label = "Vulkan present failure"; Pattern = "QueuePresentKHR failed" }
    )
    foreach ($Check in $FailureChecks) {
        if ($LogText -match $Check.Pattern) {
            $Warnings += "Launch log contains: $($Check.Label)"
        }
    }
    if ($LogText -notmatch [regex]::Escape($PackageName)) {
        $Warnings += "Launch log does not mention package: $PackageName"
    }
}

if ($Warnings.Count -eq 0) {
    Write-Host "Android launch logs look clean for obvious crash/install patterns."
    exit 0
}

Write-Host "Android launch log review found warnings:"
foreach ($Warning in $Warnings) {
    Write-Host "- $Warning"
}
exit 1
