#!/usr/bin/env nu
# tests/env/run_tests.nu - Cross-OS Shell Matrix Environment Test Orchestrator
#   Windows:       powershell + nu (+ pwsh if present; required in CI)
#   Linux / macOS: sh + nu (+ pwsh if present; required in CI)

def is-ci [] {
    (($env.CI? | default "" | str lowercase) in ["true" "1"]) or (($env.GITHUB_ACTIONS? | default "" | str lowercase) == "true")
}

def resolve-pwsh [is_windows: bool] {
    let exe = if $is_windows { "pwsh.exe" } else { "pwsh" }
    let hermetic_pwsh = ($env.CLAUSE_BIN_DIR? | default "" | path join $exe)
    if ($hermetic_pwsh | is-not-empty) and ($hermetic_pwsh | path exists) {
        $hermetic_pwsh
    } else if (which pwsh | is-not-empty) {
        "pwsh"
    } else {
        ""
    }
}

def main [] {
    let test_dir = $env.FILE_PWD
    let is_windows = (($nu.os-info.name | str lowercase) == "windows")

    let test_nu  = ($test_dir | path join "test_env.nu")
    let test_ps1 = ($test_dir | path join "test_env.ps1")
    let test_sh  = ($test_dir | path join "test_env.sh")

    print $"(ansi cyan)=== Running ClauseOS Environment Invariant Matrix ===(ansi reset)"

    if $is_windows {
        # 1. Windows PowerShell 5.1 (always required on Windows)
        print $"\n(ansi yellow)[TEST] Windows PowerShell \(powershell -> test_env.ps1\)...(ansi reset)"
        if (which powershell | is-empty) {
            error make { msg: "[ClauseOS] Windows PowerShell (powershell) not found on PATH." }
        }
        ^powershell -NoProfile -ExecutionPolicy Bypass -File $test_ps1

        # 2. PowerShell 7 (required in CI; optional on local bare-metal host)
        let pwsh_cmd = (resolve-pwsh true)
        if ($pwsh_cmd | is-not-empty) {
            print $"\n(ansi yellow)[TEST] PowerShell 7 \(pwsh -> test_env.ps1\)...(ansi reset)"
            ^$pwsh_cmd -NoProfile -ExecutionPolicy Bypass -File $test_ps1
        } else if (is-ci) {
            error make { msg: "[ClauseOS] PowerShell 7 (pwsh) not found in CLAUSE_BIN_DIR or PATH (required in CI)." }
        } else {
            print $"\n(ansi dark_gray) [SKIP] pwsh not installed on host; skipping pwsh contract test.(ansi reset)"
        }

        # 3. Nushell (always required)
        print $"\n(ansi yellow)[TEST] Nushell \(nu -> test_env.nu\)...(ansi reset)"
        ^$nu.current-exe $test_nu
    } else {
        # 1. POSIX Shell (always required on Linux/macOS)
        print $"\n(ansi yellow)[TEST] POSIX Shell \(sh -> test_env.sh\)...(ansi reset)"
        ^sh $test_sh

        # 2. PowerShell 7 (required in CI; optional on local bare-metal host)
        let pwsh_cmd = (resolve-pwsh false)
        if ($pwsh_cmd | is-not-empty) {
            print $"\n(ansi yellow)[TEST] PowerShell 7 \(pwsh -> test_env.ps1\)...(ansi reset)"
            ^$pwsh_cmd -NoProfile -File $test_ps1
        } else if (is-ci) {
            error make { msg: "[ClauseOS] PowerShell 7 (pwsh) not found in CLAUSE_BIN_DIR or PATH (required in CI)." }
        } else {
            print $"\n(ansi dark_gray) [SKIP] pwsh not installed on host; skipping pwsh contract test.(ansi reset)"
        }

        # 3. Nushell (always required)
        print $"\n(ansi yellow)[TEST] Nushell \(nu -> test_env.nu\)...(ansi reset)"
        ^$nu.current-exe $test_nu
    }

    print $"\n(ansi green)All platform environment tests completed successfully!(ansi reset)"
}
