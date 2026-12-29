# tests/system/test_cli.nu
# ClauseOS Control-Plane CLI Verification Suite (`cx drv`, `cx svc`, `cx bundle`, `cx plugin`)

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
    print $"\n(ansi cyan)--- Running Control-Plane CLI Verification ---(ansi reset)"

    let root = ($env.CLAUSE_PROJECT_ROOT? | default $env.PWD | path expand)
    let mod_nu = ($root | path join "scripts" "cli" "nu" "mod.nu")
    let temp_dir = ($env.CLAUSE_TEMP_DIR? | default ($root | path join ".home" ".cache" "tmp_bootstrap"))

    # 1. Driver & Overlay Engine (`cx drv`) help & fail-closed guardrails
    let drv_script = ($root | path join "scripts" "cli" "nu" "commands" "drv.nu")
    assert_true ($drv_script | path exists) "Driver script exists: scripts/cli/nu/commands/drv.nu"

    let drv_help = (^$nu.current-exe $mod_nu drv --help | complete)
    assert_eq $drv_help.exit_code 0 "cx drv --help exits 0"
    assert_true ($drv_help.stdout | str contains "ClauseOS Driver & Overlay Engine") "cx drv --help prints header"

    let drv_global_install = (^$nu.current-exe $mod_nu drv install -g jq | complete)
    assert_true ($drv_global_install.exit_code != 0) "cx drv install -g aborts non-zero"

    let drv_global_use = (^$nu.current-exe $mod_nu drv use --global jq | complete)
    assert_true ($drv_global_use.exit_code != 0) "cx drv use --global aborts non-zero"

    let drv_self_update = (^$nu.current-exe $mod_nu drv self-update | complete)
    assert_true ($drv_self_update.exit_code != 0) "cx drv self-update aborts non-zero"

    # 2. Service Supervisor (`cx svc:*`) script presence, help & flag parsing
    for rel in [
        "scripts/cli/nu/commands/svc/_default.nu"
        "scripts/cli/nu/commands/svc/up.nu"
        "scripts/cli/nu/commands/svc/down.nu"
        "scripts/cli/nu/commands/svc/status.nu"
        "scripts/cli/nu/commands/svc/logs.nu"
    ] {
        assert_true (($root | path join $rel) | path exists) $"Service script exists: ($rel)"
    }

    let svc_help = (^$nu.current-exe $mod_nu svc | complete)
    assert_eq $svc_help.exit_code 0 "cx svc exits 0"
    assert_true ($svc_help.stdout | str contains "Service Supervisor") "cx svc prints supervisor help"

    for sub in ["svc:up", "svc:down", "svc:logs"] {
        let sub_help = (^$nu.current-exe $mod_nu $sub --help | complete)
        assert_eq $sub_help.exit_code 0 $"cx ($sub) --help exits 0"
    }

    # 3. Plugin Subtree Manager (`cx plugin`) help dispatch
    let plugin_help = (^$nu.current-exe $mod_nu plugin | complete)
    assert_eq $plugin_help.exit_code 0 "cx plugin exits 0"
    assert_true ($plugin_help.stdout | str contains "ClauseOS Plugin Subtree Manager") "cx plugin prints usage"

    # 4. Source Bundle Exporter (`cx bundle`) E2E output verification
    let bundle_dir = ($temp_dir | path join $"ci_bundle_(random uuid)")
    let bundle_md  = ($bundle_dir | path join "06-test-bundle.md")
    let bundle_csv = ($bundle_dir | path join "11-test-history.csv")

    try {
        mkdir $bundle_dir
        let bundle_res = (^$nu.current-exe $mod_nu bundle --out $bundle_md --git-out $bundle_csv | complete)
        if $bundle_res.exit_code != 0 {
            print $bundle_res.stdout
            print $bundle_res.stderr
        }
        assert_eq $bundle_res.exit_code 0 "cx bundle --out --git-out exits 0"
        assert_true ($bundle_md | path exists) "cx bundle creates Markdown output"
        assert_true ((open --raw $bundle_md | str length) > 0) "cx bundle Markdown output is non-empty"

        if (($root | path join ".git") | path exists) {
            assert_true ($bundle_csv | path exists) "cx bundle creates Git history CSV"
        }
    } catch { |err|
        if ($bundle_dir | path exists) { rm -rf $bundle_dir }
        error make { msg: $"[FAIL] CLI bundle test threw error: ($err.msg)" }
    }
    if ($bundle_dir | path exists) { rm -rf $bundle_dir }
}
