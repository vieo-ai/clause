# tests/system/test_pkg.nu
# ClauseOS Package Substrate Real End-to-End Verification Suite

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
    print $"\n(ansi cyan)--- Running Package Substrate Real E2E Verification ---(ansi reset)"

    let root = ($env.CLAUSE_PROJECT_ROOT? | default $env.PWD | path expand)
    let is_win = (($nu.os-info.name | str lowercase) == "windows")
    let mod_nu = ($root | path join "scripts" "cli" "nu" "mod.nu")
    let mise_bin = ($env.CLAUSE_BIN_DIR | path join (if $is_win { "mise.exe" } else { "mise" }))

    # 1. Verify package command scripts exist
    for rel in [
        "scripts/cli/nu/core/toml_pin.nu"
        "scripts/cli/nu/commands/pkg/add.nu"
        "scripts/cli/nu/commands/pkg/scoop.nu"
        "scripts/cli/nu/commands/pkg/brew.nu"
        "scripts/cli/nu/commands/pkg/mise.nu"
    ] {
        let full = ($root | path join $rel)
        assert_true ($full | path exists) $"Package script exists: ($rel)"
    }

    # 2. Real end-to-end `cx pkg:add` -> Tier-1 install -> .mise.ci_test.toml pin -> `cx jq --version`
    let tier1_mgr = if $is_win { "scoop" } else { "brew" }
    let tier1_spec = $"($tier1_mgr):jq"
    let test_overlay = "ci_test"
    let overlay_toml = ($root | path join $".mise.($test_overlay).toml")
    let expected_path_entry = if $is_win {
        "{{ env.SCOOP }}/apps/jq/current"
    } else {
        "{{ env.HOMEBREW_PREFIX }}/bin"
    }

    # Ensure Tier-1 engine is bootstrapped on fresh CI runners (where blank starter has no brew:/scoop: entries)
    if $is_win {
        let scoop_ps1 = ($env.SCOOP | path join "apps" "scoop" "current" "bin" "scoop.ps1")
        if not ($scoop_ps1 | path exists) {
            ^$mise_bin bootstrap packages apply --manager scoop
        }
    } else {
        let brew_bin = ($env.HOMEBREW_PREFIX | path join "bin" "brew")
        if not ($brew_bin | path exists) {
            ^$mise_bin bootstrap packages apply --manager brew
        }
    }

    try {
        if ($overlay_toml | path exists) { rm -f $overlay_toml }

        # Execute real `cx pkg:add <scoop|brew>:jq -e ci_test`
        let add_res = (^$nu.current-exe $mod_nu pkg:add $tier1_spec -e $test_overlay | complete)
        if $add_res.exit_code != 0 {
            print $add_res.stdout
            print $add_res.stderr
        }
        assert_eq $add_res.exit_code 0 $"cx pkg:add ($tier1_spec) -e ($test_overlay) exits 0"
        assert_true ($overlay_toml | path exists) $"cx pkg:add creates .mise.($test_overlay).toml"

        # Verify real TOML pin contents written by ClauseOS
        let doc = (open $overlay_toml)
        let pinned_ver = ($doc | get -o bootstrap.packages | get -o $tier1_spec | default "")
        assert_true ($pinned_ver | is-not-empty) $"($tier1_spec) version pinned in .mise.($test_overlay).toml: ($pinned_ver)"

        let pinned_paths = ($doc | get -o env._.path | default [])
        assert_true ($expected_path_entry in $pinned_paths) $"($expected_path_entry) pinned into [env._].path"

        # Verify `cx jq --version` boots with the pinned overlay and executes the installed binary
        let jq_res = if $is_win {
            let cx_ps1 = ($root | path join "cx.ps1")
            let pwsh_bin = ($env.CLAUSE_BIN_DIR | path join "pwsh.exe")
            let pwsh_cmd = if ($pwsh_bin | path exists) { $pwsh_bin } else if (which pwsh | is-not-empty) { "pwsh" } else { "powershell" }
            with-env { CI: "true", CLAUSE_STATUS: "online", MISE_ENV: $test_overlay } {
                ^$pwsh_cmd -NoProfile -ExecutionPolicy Bypass -File $cx_ps1 jq --version | complete
            }
        } else {
            let cx_sh = ($root | path join "cx.sh")
            with-env { CI: "true", CLAUSE_STATUS: "online", MISE_ENV: $test_overlay } {
                ^sh $cx_sh jq --version | complete
            }
        }
        if $jq_res.exit_code != 0 {
            print $jq_res.stdout
            print $jq_res.stderr
        }
        assert_eq $jq_res.exit_code 0 "cx jq --version succeeds with pinned overlay"
        assert_true ($jq_res.stdout | str contains "jq-") $"cx jq --version outputs valid version: ($jq_res.stdout | str trim)"
    } catch { |err|
        if ($overlay_toml | path exists) { rm -f $overlay_toml }
        error make { msg: $"[FAIL] Package E2E test threw error: ($err.msg)" }
    }
    if ($overlay_toml | path exists) { rm -f $overlay_toml }

    # 3. Fail-closed guardrails
    let bad_res = (^$nu.current-exe $mod_nu pkg:add "invalidbackend:foo" | complete)
    assert_true ($bad_res.exit_code != 0) "cx pkg:add rejects unsupported backend with non-zero exit"
    assert_true (($bad_res.stderr | str contains "Unsupported package backend") or ($bad_res.stdout | str contains "Unsupported package backend")) "cx pkg:add reports unsupported backend error"

    let global_mise_res = (^$nu.current-exe $mod_nu pkg:mise install -g jq | complete)
    assert_true ($global_mise_res.exit_code != 0) "cx pkg:mise install -g aborts non-zero"
}
