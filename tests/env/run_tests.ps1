#!/usr/bin/env pwsh
# tests/env/run_tests.ps1 - Cross-OS Shell Matrix Environment Test Orchestrator
#   Windows:       powershell + nu (+ pwsh if present; required in CI)
#   Linux / macOS: sh + nu (+ pwsh if present; required in CI)
$ErrorActionPreference = 'Stop'

$IsOSWindows = $IsWindows -or $env:OS -eq "Windows_NT"
$IsCI = ($env:CI -in @("true", "1", "True")) -or ($env:GITHUB_ACTIONS -eq "true")
$TestDir = $PSScriptRoot
$TestPs1 = Join-Path $TestDir "test_env.ps1"
$TestNu  = Join-Path $TestDir "test_env.nu"
$TestSh  = Join-Path $TestDir "test_env.sh"

$PwshExeName = if ($IsOSWindows) { "pwsh.exe" } else { "pwsh" }
$HermeticPwsh = if ($env:CLAUSE_BIN_DIR) { Join-Path $env:CLAUSE_BIN_DIR $PwshExeName } else { "" }
$PwshCmd = if ($HermeticPwsh -and (Test-Path -LiteralPath $HermeticPwsh)) {
    $HermeticPwsh
} elseif (Get-Command pwsh -ErrorAction SilentlyContinue) {
    (Get-Command pwsh).Source
} else {
    $null
}

$NuExeName = if ($IsOSWindows) { "nu.exe" } else { "nu" }
$HermeticNu = if ($env:CLAUSE_BIN_DIR) { Join-Path $env:CLAUSE_BIN_DIR $NuExeName } else { "" }
$NuCmd = if ($HermeticNu -and (Test-Path -LiteralPath $HermeticNu)) {
    $HermeticNu
} elseif (Get-Command nu -ErrorAction SilentlyContinue) {
    (Get-Command nu).Source
} else {
    $null
}

Write-Host "=== Running ClauseOS Environment Invariant Matrix ===" -ForegroundColor Cyan

if ($IsOSWindows) {
    # 1. Windows PowerShell 5.1 (always required on Windows)
    Write-Host "`n[TEST] Windows PowerShell (powershell -> test_env.ps1)..." -ForegroundColor Yellow
    $WinPs = Get-Command powershell -ErrorAction SilentlyContinue
    if (-not $WinPs) { throw "[ClauseOS] Windows PowerShell (powershell) not found on PATH." }
    & $WinPs.Source -NoProfile -ExecutionPolicy Bypass -File $TestPs1
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    # 2. PowerShell 7 (required in CI; optional on local bare-metal host)
    if ($PwshCmd) {
        Write-Host "`n[TEST] PowerShell 7 (pwsh -> test_env.ps1)..." -ForegroundColor Yellow
        & $PwshCmd -NoProfile -ExecutionPolicy Bypass -File $TestPs1
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    } elseif ($IsCI) {
        throw "[ClauseOS] PowerShell 7 (pwsh) not found in CLAUSE_BIN_DIR or PATH (required in CI)."
    } else {
        Write-Host "`n [SKIP] pwsh not installed on host; skipping pwsh contract test." -ForegroundColor DarkYellow
    }

    # 3. Nushell (always required)
    Write-Host "`n[TEST] Nushell (nu -> test_env.nu)..." -ForegroundColor Yellow
    if (-not $NuCmd) { throw "[ClauseOS] Nushell (nu) not found in CLAUSE_BIN_DIR or PATH." }
    & $NuCmd $TestNu
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
} else {
    # 1. POSIX Shell (always required on Linux/macOS)
    Write-Host "`n[TEST] POSIX Shell (sh -> test_env.sh)..." -ForegroundColor Yellow
    & sh $TestSh
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    # 2. PowerShell 7 (required in CI; optional on local bare-metal host)
    if ($PwshCmd) {
        Write-Host "`n[TEST] PowerShell 7 (pwsh -> test_env.ps1)..." -ForegroundColor Yellow
        & $PwshCmd -NoProfile -File $TestPs1
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    } elseif ($IsCI) {
        throw "[ClauseOS] PowerShell 7 (pwsh) not found in CLAUSE_BIN_DIR or PATH (required in CI)."
    } else {
        Write-Host "`n [SKIP] pwsh not installed on host; skipping pwsh contract test." -ForegroundColor DarkYellow
    }

    # 3. Nushell (always required)
    Write-Host "`n[TEST] Nushell (nu -> test_env.nu)..." -ForegroundColor Yellow
    if (-not $NuCmd) { throw "[ClauseOS] Nushell (nu) not found in CLAUSE_BIN_DIR or PATH." }
    & $NuCmd $TestNu
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}

Write-Host "`nAll platform environment tests completed successfully!" -ForegroundColor Green
