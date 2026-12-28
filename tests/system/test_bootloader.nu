# tests/system/test_bootloader.nu
# ClauseOS Bootloader, Guardrail & CLI Dispatch Verification Suite

def assert_true [cond: bool, msg: string] {
    if not $cond {
        print $"(ansi red) [FAIL] ($msg)(ansi reset)"
        exit 1
    }
    print $"(ansi green) [PASS] ($msg)(ansi reset)"
}

def assert_eq [actual: any, expected: any, msg: string] {
    if $actual != $expected {
        print $"(ansi red) [FAIL] ($msg)(ansi reset)"
        print $"        Expected: ($expected)"
        print $"        Actual:   ($actual)"
        exit 1
    }
    print $"(ansi green) [PASS] ($msg)(ansi reset)"
}

export def main [] {
    print $"\n(ansi cyan)--- Running Bootloader & Guardrail Verification ---(ansi reset)"

    let root = ($env.CLAUSE_PROJECT_ROOT? | default $env.PWD | path expand)
    let is_win = (($nu.os-info.name | str lowercase) == "windows")

    # 1. Starter Template Hygiene: 20-toolchains.toml must not hardcode dynamic keys
    let toolchains_toml = ($root | path join "config" "env" "20-toolchains.toml")
    assert_true ($toolchains_toml | path exists) "config/env/20-toolchains.toml exists"
    let tc_lines = (open --raw $toolchains_toml | lines | where { |l| not ($l | str trim | str starts-with "#") })
    let has_static_mise_env = ($tc_lines | any { |l| $l =~ '^\s*MISE_ENV\s*=' })
    let has_static_req_eng  = ($tc_lines | any { |l| $l =~ '^\s*CLAUSE_REQUIRED_ENGINES\s*=' })
    let has_static_exp      = ($tc_lines | any { |l| $l =~ '^\s*MISE_EXPERIMENTAL\s*=' })
    assert_true (not $has_static_mise_env) "20-toolchains.toml does not hardcode MISE_ENV"
    assert_true (not $has_static_req_eng) "20-toolchains.toml does not hardcode CLAUSE_REQUIRED_ENGINES"
    assert_true (not $has_static_exp) "20-toolchains.toml does not hardcode MISE_EXPERIMENTAL"

    # 2. .mise.toml experimental flag must be disabled for 1.0.0 stability
    let mise_toml = ($root | path join ".mise.toml")
    if ($mise_toml | path exists) {
        let mise_cfg = (open $mise_toml)
        let exp_val = ($mise_cfg | get -o settings.experimental | default false)
        assert_eq $exp_val false ".mise.toml settings.experimental is false"
    }

    # 3. Zero unexpanded ${VAR} tokens in any exported CLAUSE_* env var
    let unexpanded = (
        $env
        | transpose name value
        | where name =~ '^CLAUSE_'
        | where { |row| ($row.value | describe) == "string" and ($row.value =~ '\$\{[A-Za-z0-9_]+\}') }
    )
    assert_eq ($unexpanded | length) 0 "No unexpanded ${VAR} tokens in CLAUSE_* environment variables"

    # 4. CLAUSE_BIN_DIR is strictly at index 0 of PATH
    let bin_dir = ($env.CLAUSE_BIN_DIR | path expand)
    let first_path = ($env.PATH | first | path expand)
    assert_eq $first_path $bin_dir "CLAUSE_BIN_DIR is strictly at PATH index 0"

    # 5. CLI Router (mod.nu) help & boot:check dispatch + exit code propagation
    let mod_nu = ($root | path join "scripts" "cli" "nu" "mod.nu")
    assert_true ($mod_nu | path exists) "scripts/cli/nu/mod.nu exists"

    let help_res = (^$nu.current-exe $mod_nu --help | complete)
    assert_eq $help_res.exit_code 0 "mod.nu --help exits 0"
    assert_true ($help_res.stdout | str contains "ClauseOS Workbench") "mod.nu --help prints banner"

    let boot_res = (^$nu.current-exe $mod_nu boot:check | complete)
    assert_eq $boot_res.exit_code 0 "mod.nu boot:check exits 0"
    assert_true ($boot_res.stdout | str contains "Welcome to the ClauseOS Workbench") "mod.nu boot:check prints welcome"

    # 6. Negative Host-Hygiene Redline: cx must abort if active host MISE_SHELL leaks in outside CLAUSE_STATUS=online
    let neg_res = if $is_win {
        let cx_ps1 = ($root | path join "cx.ps1")
        let pwsh_bin = ($env.CLAUSE_BIN_DIR | path join "pwsh.exe")
        let pwsh_cmd = if ($pwsh_bin | path exists) { $pwsh_bin } else if (which pwsh | is-not-empty) { "pwsh" } else { "powershell" }
        with-env { CLAUSE_STATUS: "", MISE_SHELL: "pwsh", MISE_DATA_DIR: "" } {
            ^$pwsh_cmd -NoProfile -ExecutionPolicy Bypass -File $cx_ps1 boot:check | complete
        }
    } else {
        let cx_sh = ($root | path join "cx.sh")
        with-env { CLAUSE_STATUS: "", MISE_SHELL: "bash", MISE_DATA_DIR: "" } {
            ^sh $cx_sh boot:check | complete
        }
    }
    assert_true ($neg_res.exit_code != 0) "Stage 0 aborts non-zero when external MISE_SHELL leaks in"

    # 7. Nested Session Guard: cx boot:check succeeds when CLAUSE_STATUS=online from inside .home
    let nested_res = if $is_win {
        let cx_ps1 = ($root | path join "cx.ps1")
        let pwsh_bin = ($env.CLAUSE_BIN_DIR | path join "pwsh.exe")
        let pwsh_cmd = if ($pwsh_bin | path exists) { $pwsh_bin } else if (which pwsh | is-not-empty) { "pwsh" } else { "powershell" }
        with-env { CI: "true", CLAUSE_STATUS: "online" } {
            ^$pwsh_cmd -NoProfile -ExecutionPolicy Bypass -File $cx_ps1 boot:check | complete
        }
    } else {
        let cx_sh = ($root | path join "cx.sh")
        with-env { CI: "true", CLAUSE_STATUS: "online" } {
            ^sh $cx_sh boot:check | complete
        }
    }
    assert_eq $nested_res.exit_code 0 "Nested cx boot:check succeeds when CLAUSE_STATUS=online"
}
