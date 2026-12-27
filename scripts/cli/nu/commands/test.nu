# scripts/cli/nu/commands/test.nu
# ClauseOS Dynamic Command: 'cx test' / 'clause test'
# Executes both:
#   1. Systems Verification Suite (tests/system/run_all.nu)
#   2. Cross-Shell Environment Invariant Suite (tests/env/run_tests.ps1 or run_test.sh + run_tests.nu)

def main [] {
    let project_root = ($env.CLAUSE_PROJECT_ROOT? | default $env.PWD)
    let is_windows = (($nu.os-info.name | str lowercase) == "windows")

    # 1. Systems Verification Suite (Stage 0 + Hermeticity)
    let system_runner = ($project_root | path join "tests" "system" "run_all.nu")
    if not ($system_runner | path exists) {
        error make { msg: $"[ClauseOS] System test runner missing at ($system_runner)" }
    }
    ^$nu.current-exe $system_runner

    # 2. Cross-Shell Environment Invariant Suite (tests/env/*)
    let env_dir = ($project_root | path join "tests" "env")
    let ps1_runner = ($env_dir | path join "run_tests.ps1")
    let nu_runner  = ($env_dir | path join "run_tests.nu")
    let sh_runner  = ($env_dir | path join "run_test.sh")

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

    if ($pwsh_cmd | is-not-empty) and ($ps1_runner | path exists) {
        ^$pwsh_cmd -NoProfile -ExecutionPolicy Bypass -File $ps1_runner
    } else {
        if (not $is_windows) and ($sh_runner | path exists) {
            ^sh $sh_runner
        }
        if ($nu_runner | path exists) {
            ^$nu.current-exe $nu_runner
        }
    }
}
