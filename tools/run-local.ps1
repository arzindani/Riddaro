param(
    [ValidateSet("app", "website")]
    [string]$Project = "app",

    [ValidateSet("web", "android")]
    [string]$Platform = "web",

    [string]$EmulatorId = "Pixel_6_API_35"
)

$ErrorActionPreference = "Stop"
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$projectDirectory = Join-Path $repoRoot $Project

if (-not (Test-Path (Join-Path $projectDirectory "pubspec.yaml"))) {
    throw "Flutter project not found: $projectDirectory"
}

Set-Location $projectDirectory

if ($Platform -eq "web") {
    $port = if ($Project -eq "app") { "4173" } else { "4174" }
    Write-Host "Starting $Project on http://127.0.0.1:$port"
    & flutter run -d chrome --web-hostname 127.0.0.1 --web-port $port
    exit $LASTEXITCODE
}

$adb = Join-Path $env:LOCALAPPDATA "Android\Sdk\platform-tools\adb.exe"

if (Test-Path $adb) {
    $deviceOutput = & $adb devices 2>$null
    $runningDevice = $deviceOutput |
        Select-String '^(emulator-\d+)\s+device\s*$' |
        Select-Object -First 1

    if (-not $runningDevice) {
        Write-Host "Starting Android emulator '$EmulatorId'..."
        & flutter emulators --launch $EmulatorId
    } else {
        Write-Host "Reusing Android emulator $($runningDevice.Matches[0].Groups[1].Value)"
    }

    $deviceId = $null
    $deadline = [DateTime]::UtcNow.AddSeconds(120)

    while ([DateTime]::UtcNow -lt $deadline) {
        $deviceOutput = & $adb devices 2>$null
        $readyDevice = $deviceOutput |
            Select-String '^(emulator-\d+)\s+device\s*$' |
            Select-Object -First 1

        if ($readyDevice) {
            $deviceId = $readyDevice.Matches[0].Groups[1].Value
            break
        }

        Start-Sleep -Seconds 2
    }

    if (-not $deviceId) {
        throw "Android emulator did not become ready within 120 seconds."
    }
} else {
    $flutterDevices = & flutter devices --machine | ConvertFrom-Json
    $readyDevice = $flutterDevices |
        Where-Object { $_.targetPlatform -like "android*" -and $_.emulator -eq $true } |
        Select-Object -First 1

    if (-not $readyDevice) {
        Write-Host "Starting Android emulator '$EmulatorId'..."
        & flutter emulators --launch $EmulatorId
        throw "adb was not found. Start the emulator, then rerun this command."
    }

    $deviceId = $readyDevice.id
}

Write-Host "Starting $Project on Android device $deviceId"
& flutter run -d $deviceId
exit $LASTEXITCODE
