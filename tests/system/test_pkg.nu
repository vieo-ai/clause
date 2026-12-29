# tests/system/test_pkg.nu
# ClauseOS Package Substrate End-to-End Verification Suite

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
    print $"\n(ansi cyan)--- Running Package Substrate End-to-End Verification ---(ansi reset)"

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

    # 2. End-to-end `cx pkg:add` -> Tier-1 backend -> `toml_pin.nu` verification in isolated temp root
    let tmp_root = (mktemp -d)
    try {
        let tmp_nu_dir = ($tmp_root | path join "scripts" "cli" "nu")
        mkdir ($tmp_root | path join "scripts" "cli")
        cp -r ($root | path join "scripts" "cli" "nu") $tmp_nu_dir
        let tmp_mod = ($tmp_nu_dir | path join "mod.nu")
        let dev_toml = ($tmp_root | path join ".mise.dev.toml")

        if $is_win {
            # Stub hermetic Scoop tree inside temp root
            let tmp_scoop = ($tmp_root | path join ".home" ".cache" "toolchain" "scoop")
            let scoop_bin = ($tmp_scoop | path join "apps" "scoop" "current" "bin")
            let scoop_lib = ($tmp_scoop | path join "apps" "scoop" "current" "lib")
            let jq_cur    = ($tmp_scoop | path join "apps" "jq" "current")
            mkdir $scoop_bin $scoop_lib $jq_cur
            "exit 0\n" | save -f ($scoop_bin | path join "scoop.ps1")
            "# clause-scoop-patches: 1\n" | save -f ($scoop_lib | path join "system.ps1")
            ({ version: "1.8.2", bin: "jq.exe" } | to json) | save -f ($jq_cur | path join "manifest.json")

            let res = (with-env {
                CLAUSE_PROJECT_ROOT: $tmp_root
                SCOOP: $tmp_scoop
                CLAUSE_CONFIG_DIR: ($tmp_root | path join ".home" ".config")
                CLAUSE_TEMP_DIR: $tmp_root
            } {
                ^$nu.current-exe $tmp_mod pkg:add "scoop:jq" -e dev | complete
            })
            assert_eq $res.exit_code 0 "cx pkg:add scoop:jq -e dev exits 0"
            assert_true ($dev_toml | path exists) "cx pkg:add scoop:jq creates .mise.dev.toml"
            let doc = (open $dev_toml)
            assert_eq ($doc | get bootstrap.packages."scoop:jq") "1.8.2" "cx pkg:add pins scoop:jq = 1.8.2"
            assert_true ("{{ env.SCOOP }}/apps/jq/current" in ($doc | get -o env._.path | default [])) "cx pkg:add pins Scoop bin path into [env._].path"
        } else {
            # Stub hermetic Homebrew inside temp root
            let tmp_brew = ($tmp_root | path join ".home" ".cache" "toolchain" "brew")
            let brew_bin_dir = ($tmp_brew | path join "bin")
            mkdir $brew_bin_dir
            let brew_bin = ($brew_bin_dir | path join "brew")
            [
                "#!/usr/bin/env sh"
                "if [ \"$1\" = \"info\" ]; then"
                "  printf '%s\\n' '{\"formulae\":[{\"name\":\"jq\",\"versions\":{\"stable\":\"1.8.2\"},\"keg_only\":false}]}'"
                "fi"
                "exit 0"
            ] | str join "\n" | save -f $brew_bin
            ^chmod +x $brew_bin

            let res = (with-env {
                CLAUSE_PROJECT_ROOT: $tmp_root
                HOMEBREW_PREFIX: $tmp_brew
            } {
                ^$nu.current-exe $tmp_mod pkg:add "brew:jq" -e dev | complete
            })
            assert_eq $res.exit_code 0 "cx pkg:add brew:jq -e dev exits 0"
            assert_true ($dev_toml | path exists) "cx pkg:add brew:jq creates .mise.dev.toml"
            let doc = (open $dev_toml)
            assert_eq ($doc | get bootstrap.packages."brew:jq") "1.8.2" "cx pkg:add pins brew:jq = 1.8.2"
            assert_true ("{{ env.HOMEBREW_PREFIX }}/bin" in ($doc | get -o env._.path | default [])) "cx pkg:add pins Homebrew bin path into [env._].path"

            # Verify --cask redline fails closed
            let cask_res = (with-env {
                CLAUSE_PROJECT_ROOT: $tmp_root
                HOMEBREW_PREFIX: $tmp_brew
            } {
                ^$nu.current-exe $tmp_mod pkg:brew install --cask jq | complete
            })
            assert_true ($cask_res.exit_code != 0) "cx pkg:brew install --cask aborts non-zero"
        }

        # 3. Fail-closed global flag & unsupported backend checks
        let mod_nu = ($root | path join "scripts" "cli" "nu" "mod.nu")
        let bad_res = (^$nu.current-exe $mod_nu pkg:add "invalidbackend:foo" | complete)
        assert_true ($bad_res.exit_code != 0) "cx pkg:add rejects unsupported backend with non-zero exit"
        assert_true (($bad_res.stderr | str contains "Unsupported package backend") or ($bad_res.stdout | str contains "Unsupported package backend")) "cx pkg:add reports unsupported backend error"

        let global_mise_res = (^$nu.current-exe $mod_nu pkg:mise install -g jq | complete)
        assert_true ($global_mise_res.exit_code != 0) "cx pkg:mise install -g aborts non-zero"
    } catch { |err|
        rm -rf $tmp_root
        error make { msg: $"[FAIL] Package E2E test threw error: ($err.msg)" }
    }
    rm -rf $tmp_root
}
