# tests/system/test_pkg.nu
# ClauseOS Package Substrate & TOML Pinning Verification Suite

use ../../scripts/cli/nu/core/toml_pin.nu [resolve-target-manifest, pin-bootstrap-pkg]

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
    print $"\n(ansi cyan)--- Running Package Substrate & TOML Pinning Verification ---(ansi reset)"

    let root = ($env.CLAUSE_PROJECT_ROOT? | default $env.PWD | path expand)
    let is_win = (($nu.os-info.name | str lowercase) == "windows")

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

    # 2. Isolated TOML Pinning & Idempotency Test (in temp directory, OS-native Tier-1 manager)
    let tier1_mgr = if $is_win { "scoop" } else { "brew" }
    let tier1_key = $"($tier1_mgr):jq"
    let tier1_path = if $is_win { ".home/.cache/toolchain/scoop/apps/jq" } else { ".home/.cache/toolchain/brew/bin" }

    let tmp_root = (mktemp -d)
    try {
        with-env { CLAUSE_PROJECT_ROOT: $tmp_root, MISE_ENV: "alpha" } {
            let resolved = (resolve-target-manifest "dev")
            assert_eq ($resolved | path expand) (($tmp_root | path join ".mise.dev.toml") | path expand) "resolve-target-manifest respects explicit target_env"

            let default_resolved = (resolve-target-manifest)
            assert_eq ($default_resolved | path expand) (($tmp_root | path join ".mise.alpha.toml") | path expand) "resolve-target-manifest falls back to last MISE_ENV entry"

            # First pin
            pin-bootstrap-pkg $tier1_mgr "jq" "1.7.1" { JQ_TEST: "enabled" } [$tier1_path] "dev"
            let doc1 = (open $resolved)
            assert_eq ($doc1 | get bootstrap.packages | get $tier1_key) "1.7.1" $"pin-bootstrap-pkg writes [bootstrap.packages] ($tier1_key) entry"
            assert_eq ($doc1 | get env.JQ_TEST) "enabled" "pin-bootstrap-pkg writes [env] extra_env"
            assert_eq ($doc1 | get env._.path) [$tier1_path] "pin-bootstrap-pkg writes [env._].path"

            # Second identical pin must be idempotent (no duplicate path entries)
            pin-bootstrap-pkg $tier1_mgr "jq" "1.7.1" { JQ_TEST: "enabled" } [$tier1_path] "dev"
            let doc2 = (open $resolved)
            assert_eq ($doc2 | get bootstrap.packages | get $tier1_key) "1.7.1" $"Repeated pin-bootstrap-pkg preserves ($tier1_key) version"
            assert_eq ($doc2 | get env._.path | length) 1 "Repeated pin-bootstrap-pkg does not duplicate env._.path entries"
        }
    } catch { |err|
        rm -rf $tmp_root
        error make { msg: $"[FAIL] TOML pin test threw error: ($err.msg)" }
    }
    rm -rf $tmp_root

    # 3. Fail-Closed Backend Validation on cx pkg:add
    let mod_nu = ($root | path join "scripts" "cli" "nu" "mod.nu")
    let bad_res = (^$nu.current-exe $mod_nu pkg:add "invalidbackend:foo" | complete)
    assert_true ($bad_res.exit_code != 0) "cx pkg:add rejects unsupported backend with non-zero exit"
    assert_true (($bad_res.stderr | str contains "Unsupported package backend") or ($bad_res.stdout | str contains "Unsupported package backend")) "cx pkg:add reports unsupported backend error"
}
