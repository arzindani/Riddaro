$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$failures = @()

$checks = @{
    'Android namespace/application ID' = Select-String -Path (Join-Path $root 'app/android/app/build.gradle.kts') -Pattern 'com.riddaro.app' -Quiet
    'iOS display name' = Select-String -Path (Join-Path $root 'app/ios/Runner/Info.plist') -Pattern '<string>Riddaro</string>' -Quiet
    'Riddaro pubspec description' = Select-String -Path (Join-Path $root 'app/pubspec.yaml') -Pattern 'Riddaro cross-platform' -Quiet
    'Privacy policy page' = Test-Path (Join-Path $root 'website/web/privacy.html')
    'Terms page' = Test-Path (Join-Path $root 'website/web/terms.html')
    'Design system docs' = Test-Path (Join-Path $root 'docs/DESIGN_SYSTEM.md')
    'Release readiness docs' = Test-Path (Join-Path $root 'docs/RELEASE_READINESS.md')
}

foreach ($check in $checks.GetEnumerator()) {
    if (-not $check.Value) {
        $failures += $check.Key
    }
}

if ($failures.Count -gt 0) {
    Write-Host 'Release readiness checks failed:' -ForegroundColor Red
    $failures | ForEach-Object { Write-Host "- $_" -ForegroundColor Red }
    exit 1
}

Write-Host 'Release readiness source checks passed.' -ForegroundColor Green
