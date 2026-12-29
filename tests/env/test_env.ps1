#!/usr/bin/env pwsh
# tests/env/test_env.ps1 - PowerShell Environment Contract Verification
$ErrorActionPreference = "Stop"

function Assert-Equal {
    param($Actual, $Expected, [string]$Message)
    if ($Actual -ne $Expected) {
        Write-Host " [FAIL] $Message" -ForegroundColor Red
        Write-Host "        Expected: $Expected"
        Write-Host "        Actual:   $Actual"
        exit 1
    }
    Write-Host " [PASS] $Message" -ForegroundColor Green
}

function Assert-True {
    param([bool]$Condition, [string]$Message)
    if (-not $Condition) {
        Write-Host " [FAIL] $Message" -ForegroundColor Red
        exit 1
    }
    Write-Host " [PASS] $Message" -ForegroundColor Green
}

$TestDir = $PSScriptRoot
$ProjectRoot = (Resolve-Path (Join-Path $TestDir "..\..")).Path
$ExpectedHome = Join-Path $ProjectRoot ".home"

# Verify modular TOML environment SSOT exists
foreach ($Mod in @("00-core.toml", "10-identity.toml", "20-toolchains.toml", "30-shell.toml")) {
    $ModPath = Join-Path $ProjectRoot "config\env\$Mod"
    Assert-True (Test-Path -LiteralPath $ModPath) "TOML module exists: config/env/$Mod"
}

if ($env:CLAUSE_STATUS -ne "online") {
    $env:CI = "true"
    & (Join-Path $ProjectRoot "cx.ps1") doctor | Out-Null
    Assert-True ($LASTEXITCODE -eq 0) "cx.ps1 TOML environment compilation & doctor passed"
    exit 0
}

Assert-Equal $env:CLAUSE_PROJECT_ROOT $ProjectRoot "Project root matches"
Assert-Equal $env:HOME $ExpectedHome "HOME confined to .home"
Assert-Equal $env:USERPROFILE $ExpectedHome "USERPROFILE confined to .home"

if ($IsWindows -or $env:OS -eq "Windows_NT") {
    Assert-Equal $env:LOCALAPPDATA (Join-Path $ExpectedHome "AppData\Local") "Windows LOCALAPPDATA location"
    Assert-Equal $env:APPDATA (Join-Path $ExpectedHome "AppData\Roaming") "Windows APPDATA location"
    Assert-True (-not $env:XDG_CONFIG_HOME) "Windows omits global XDG_CONFIG_HOME"
} else {
    Assert-Equal $env:XDG_CONFIG_HOME (Join-Path $ExpectedHome ".config") "POSIX XDG_CONFIG_HOME set"
    Assert-Equal $env:XDG_DATA_HOME (Join-Path $ExpectedHome ".local\share") "POSIX XDG_DATA_HOME set"
}

$PathSep = if ($IsWindows -or $env:OS -eq "Windows_NT") { ";" } else { ":" }
$PathEntries = @($env:PATH -split [regex]::Escape($PathSep) | Where-Object { $_ } | ForEach-Object { $_.TrimEnd('\', '/') })
$PsHomeNorm = $PSHOME.TrimEnd('\', '/')
$BinDirNorm = $env:CLAUSE_BIN_DIR.TrimEnd('\', '/')
$HomeNorm = $env:CLAUSE_HOME.TrimEnd('\', '/')
$StrCmp = if ($IsWindows -or $env:OS -eq "Windows_NT") { [System.StringComparison]::OrdinalIgnoreCase } else { [System.StringComparison]::Ordinal }

# pwsh prepends $PSHOME to PATH on startup; hermetic .home/ paths (Scoop/Brew/Mise) may also precede CLAUSE_BIN_DIR
$EffectiveEntries = @($PathEntries | Where-Object { -not [string]::Equals($_, $PsHomeNorm, $StrCmp) })
$BinIndex = -1
for ($i = 0; $i -lt $EffectiveEntries.Count; $i++) {
    if ([string]::Equals($EffectiveEntries[$i], $BinDirNorm, $StrCmp)) {
        $BinIndex = $i
        break
    }
}
Assert-True ($BinIndex -ge 0) "CLAUSE_BIN_DIR is present in PATH"

$Preceding = if ($BinIndex -gt 0) { $EffectiveEntries[0..($BinIndex - 1)] } else { @() }
$HostLeaks = @($Preceding | Where-Object {
    -not [string]::Equals($_, $HomeNorm, $StrCmp) -and
    -not $_.StartsWith($HomeNorm + [System.IO.Path]::DirectorySeparatorChar, $StrCmp) -and
    -not $_.StartsWith($HomeNorm + '/', $StrCmp)
})
Assert-Equal $HostLeaks.Count 0 "No host paths precede CLAUSE_BIN_DIR in PATH"
