# scripts/cli/nu/commands/test.nu
# ClauseOS Dynamic Command: 'cx test' / 'clause test'
# Executes:
#   1. Systems Verification Suite (tests/system/run_all.nu)
#   2. Cross-Shell Environment Invariant Matrix (tests/env/run_tests.nu):
#      - Windows: powershell, pwsh, nu (no sh)
#      - POSIX (Linux/macOS): sh, pwsh, nu

def main [] {
    let project_root = ($env.CLAUSE_PROJECT_ROOT? | default $env.PWD)

    # 1. Systems Verification Suite (Stage 0 + Hermeticity)
    let system_runner = ($project_root | path join "tests" "system" "run_all.nu")
    if not ($system_runner | path exists) {
        error make { msg: $"[ClauseOS] System test runner missing at ($system_runner)" }
    }
    ^$nu.current-exe $system_runner

    # 2. Cross-Shell Environment Invariant Matrix (tests/env/run_tests.nu)
    let env_runner = ($project_root | path join "tests" "env" "run_tests.nu")
    if not ($env_runner | path exists) {
        error make { msg: $"[ClauseOS] Environment test runner missing at ($env_runner)" }
    }
    ^$nu.current-exe $env_runner
}
