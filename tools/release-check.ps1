$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$failures = @()
$warnings = @()

function Test-TextContains {
    param(
        [string]$Path,
        [string]$Value,
        [string]$Description
    )
    $resolved = Join-Path $root $Path
    if (-not (Test-Path $resolved)) {
        $failures += "Missing ${Description}: $Path"
        return
    }
    if (-not (Select-String -Path $resolved -Pattern $Value -Quiet)) {
        $failures += "Missing ${Description} in $Path"
    }
}

Test-TextContains 'app/android/app/build.gradle.kts' 'applicationId = "com.riddaro.app"' 'Android application ID'
Test-TextContains 'app/android/app/build.gradle.kts' 'namespace = "com.riddaro.app"' 'Android namespace'
Test-TextContains 'app/android/app/src/main/kotlin/com/riddaro/app/MainActivity.kt' 'FlutterActivity' 'Android launcher activity'
Test-TextContains 'app/ios/Runner/Info.plist' 'CFBundleDisplayName' 'iOS display name'
Test-TextContains '.gitignore' 'google-services.json' 'Android secret ignore rule'
Test-TextContains '.gitignore' 'GoogleService-Info.plist' 'iOS secret ignore rule'
Test-TextContains '.gitignore' 'keystore' 'release secret ignore rule'
Test-TextContains '.github/workflows/ci.yml' 'Analyze, format, test, and build web' 'CI web gate'
Test-TextContains '.github/workflows/ci.yml' 'Analyze, test, and build Windows' 'CI Windows gate'
Test-TextContains 'docs/RELEASE.md' 'Store signing credentials' 'release documentation'

if (-not (Test-Path (Join-Path $root 'app/android/key.properties'))) {
    $warnings += 'app/android/key.properties is not present locally'
}
if (-not (Test-Path (Join-Path $root 'app/android/app/upload-keystore.jks'))) {
    $warnings += 'Android upload keystore is not present locally'
}

Write-Host 'Riddaro release readiness'
if ($warnings.Count -gt 0) {
    Write-Host 'Warnings:' -ForegroundColor Yellow
    $warnings | ForEach-Object { Write-Host "  $_" -ForegroundColor Yellow }
}
if ($failures.Count -gt 0) {
    Write-Host 'Failures:' -ForegroundColor Red
    $failures | ForEach-Object { Write-Host "  $_" -ForegroundColor Red }
    exit 1
}
Write-Host 'Release metadata and repository checks passed.' -ForegroundColor Green
