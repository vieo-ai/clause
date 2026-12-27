#!/usr/bin/env nu
# tests/env/run_tests.nu - Nushell Environment Test Orchestrator

def main [] {
    let test_dir = $env.FILE_PWD
    let is_windows = (($nu.os-info.name | str lowercase) == "windows")

    print $"(ansi cyan)=== Running ClauseOS Environment Invariant Tests \(Nushell\) ===(ansi reset)"

    # 1. Nushell Environment Contract
    print $"\n(ansi yellow)[TEST] Nushell Environment \(test_env.nu\)...(ansi reset)"
    ^$nu.current-exe ($test_dir | path join "test_env.nu")

    # 2. PowerShell Environment Contract (if pwsh or powershell is available)
    let pwsh_bin = ($env.CLAUSE_BIN_DIR? | default "" | path join "pwsh.exe")
    let pwsh_cmd = if ($is_windows and ($pwsh_bin | path exists)) {
        $pwsh_bin
    } else if (which pwsh | is-not-empty) {
        "pwsh"
    } else if ($is_windows and (which powershell | is-not-empty)) {
        "powershell"
    } else {
        ""
    }

    if ($pwsh_cmd | is-not-empty) {
        print $"\n(ansi yellow)[TEST] PowerShell Environment \(test_env.ps1\)...(ansi reset)"
        ^$pwsh_cmd -NoProfile -ExecutionPolicy Bypass -File ($test_dir | path join "test_env.ps1")
    } else {
        print $"(ansi dark_gray) [WARN] PowerShell not available; skipping test_env.ps1.(ansi reset)"
    }

    # 3. POSIX Shell Environment Contract (Linux / macOS only)
    if not $is_windows {
        print $"\n(ansi yellow)[TEST] POSIX Shell Environment \(test_env.sh\)...(ansi reset)"
        ^sh ($test_dir | path join "test_env.sh")
    }

    print $"\n(ansi green)All platform environment tests completed successfully!(ansi reset)"
}
