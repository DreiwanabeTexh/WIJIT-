# One command for the same checks CI runs. From the repository root:
#   tool\check.ps1               analyze + Flutter tests + Kotlin tests
#   tool\check.ps1 -SkipKotlin   skip the slower Kotlin tests
# Exit code 0 = everything passed. Run it before you open a pull request.
param([switch]$SkipKotlin)

$ErrorActionPreference = 'Continue'
$failed = @()

function Step($name, [scriptblock]$run) {
    Write-Host "`n=== $name ===" -ForegroundColor Cyan
    & $run
    if ($LASTEXITCODE -ne 0) {
        Write-Host "FAILED: $name" -ForegroundColor Red
        $script:failed += $name
    } else {
        Write-Host "ok: $name" -ForegroundColor Green
    }
}

Step 'flutter pub get' { flutter pub get }
Step 'dart analyze' { dart analyze }
Step 'flutter test' { flutter test }
if (-not $SkipKotlin) {
    Step 'Kotlin unit tests' {
        Push-Location android
        try { & .\gradlew.bat :app:testDebugUnitTest } finally { Pop-Location }
    }
}

Write-Host ''
if ($failed.Count -eq 0) {
    Write-Host 'ALL CHECKS PASSED' -ForegroundColor Green
    exit 0
}
Write-Host ('FAILED: ' + ($failed -join ', ')) -ForegroundColor Red
exit 1
