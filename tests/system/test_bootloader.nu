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

def run_cx_windows [root: string, extra_env: record, args: list<string>] {
    let unset_keys = ($extra_env | transpose k v | where { |r| $r.v == null } | get k)
    let has_path_override = ($extra_env | transpose k v | any { |r| ($r.k | str lowercase) == "path" and $r.v != null })
    let set_env = ($extra_env | transpose k v | where { |r| $r.v != null } | reduce -f {} { |r, acc|
        let is_path_key = (($r.k | str lowercase) == "path")
        let key = if $is_path_key { "Path" } else { $r.k }
        let val = if $is_path_key and (($r.v | describe) | str starts-with "list") {
            $r.v | str join (char esep)
        } else {
            $r.v
        }
        $acc | upsert $key $val
    })

    let cx_ps1 = ($root | path join "cx.ps1")
    let pwsh_bin = ($env.CLAUSE_BIN_DIR | path join "pwsh.exe")
    let pwsh_cmd = if ($pwsh_bin | path exists) { $pwsh_bin } else if (which pwsh | is-not-empty) { "pwsh" } else { "powershell" }
    do {
        if $has_path_override {
            hide-env -i Path
            hide-env -i PATH
        }
        for k in $unset_keys {
            hide-env -i $k
        }
        with-env $set_env {
            ^$pwsh_cmd -NoProfile -ExecutionPolicy Bypass -File $cx_ps1 ...$args | complete
        }
    }
}

def run_cx_posix [root: string, extra_env: record, args: list<string>] {
    let unset_keys = ($extra_env | transpose k v | where { |r| $r.v == null } | get k)
    let set_env = ($extra_env | transpose k v | where { |r| $r.v != null } | reduce -f {} { |r, acc|
        $acc | upsert $r.k $r.v
    })

    let cx_sh = ($root | path join "cx.sh")
    do {
        for k in $unset_keys {
            hide-env -i $k
        }
        with-env $set_env {
            ^sh $cx_sh ...$args | complete
        }
    }
}

def run_cx [root: string, is_win: bool, extra_env: record, args: list<string>] {
    if $is_win {
        run_cx_windows $root $extra_env $args
    } else {
        run_cx_posix $root $extra_env $args
    }
}

def extract_json_obj [raw: string] {
    let parsed = ($raw | parse -r '(?s)(\{.*\})\s*$')
    assert_true ($parsed | is-not-empty) "Expected JSON object in cx drv env --json stdout"
    $parsed | get 0.capture0 | from json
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

    # 4. CLAUSE_BIN_DIR is in PATH and only hermetic (.home/) paths may precede it
    #    (Mise hooks legitimately prepend Scoop/Brew/Mise tool paths inside CLAUSE_HOME)
    let clause_home = ($env.CLAUSE_HOME | path expand)
    let bin_dir = ($env.CLAUSE_BIN_DIR | path expand)
    let norm_paths = ($env.PATH | where { |p| ($p | str trim) != "" } | each { |p| if ($p | path exists) { $p | path expand } else { $p } })
    let bin_cmp = if $is_win { $bin_dir | str lowercase | str replace -a '/' '\' } else { $bin_dir }
    let bin_idx = ($norm_paths | enumerate | where { |row|
        let item_cmp = if $is_win { $row.item | str lowercase | str replace -a '/' '\' } else { $row.item }
        $item_cmp == $bin_cmp
    } | get -o 0.index)
    assert_true ($bin_idx != null) $"CLAUSE_BIN_DIR ($bin_dir) is present in PATH"
    let preceding = if $bin_idx > 0 { $norm_paths | first $bin_idx } else { [] }
    let h_cmp = if $is_win { $clause_home | str lowercase | str replace -a '/' '\' } else { $clause_home }
    let home_prefix = if $is_win { $"($h_cmp)\\" } else { $"($h_cmp)/" }
    let host_leaks = ($preceding | where { |p|
        let p_cmp = if $is_win { $p | str lowercase | str replace -a '/' '\' } else { $p }
        ($p_cmp != $h_cmp) and (not ($p_cmp | str starts-with $home_prefix))
    })
    let leaks_str = ($host_leaks | str join ', ')
    assert_eq ($host_leaks | length) 0 $"No host paths precede CLAUSE_BIN_DIR in PATH [leaks: ($leaks_str)]"

    # 5. CLI Router (mod.nu) help, version & doctor dispatch + exit code propagation
    let mod_nu = ($root | path join "scripts" "cli" "nu" "mod.nu")
    assert_true ($mod_nu | path exists) "scripts/cli/nu/mod.nu exists"

    let help_res = (^$nu.current-exe $mod_nu --help | complete)
    assert_eq $help_res.exit_code 0 "mod.nu --help exits 0"
    assert_true ($help_res.stdout | str contains "ClauseOS Workbench") "mod.nu --help prints banner"

    let doctor_res = (^$nu.current-exe $mod_nu doctor | complete)
    assert_eq $doctor_res.exit_code 0 "mod.nu doctor exits 0"
    assert_true ($doctor_res.stdout | str contains "Welcome to the ClauseOS Workbench") "mod.nu doctor prints welcome"

    let manifest_path = ($env.CLAUSE_MANIFEST? | default ($root | path join ".clause.toml"))
    assert_true ($manifest_path | path exists) ".clause.toml manifest exists"
    let expected_ver = (open $manifest_path | get -o project.version | default "")
    assert_true ($expected_ver | is-not-empty) ".clause.toml defines [project].version"

    let ver_res = (^$nu.current-exe $mod_nu --version | complete)
    assert_eq $ver_res.exit_code 0 "mod.nu --version exits 0"
    assert_true ($ver_res.stdout | str contains $"v($expected_ver)") $"mod.nu --version prints v($expected_ver)"

    let ver_short_res = (^$nu.current-exe $mod_nu --version --short | complete)
    assert_eq $ver_short_res.exit_code 0 "mod.nu --version --short exits 0"
    assert_eq ($ver_short_res.stdout | str trim) $expected_ver "mod.nu --version --short prints exact version"

    let ver_flag_res = (^$nu.current-exe $mod_nu -V | complete)
    assert_eq $ver_flag_res.exit_code 0 "mod.nu -V exits 0"

    # 6. boot.nu cleanliness & raw `nu` non-REPL script execution
    let boot_nu = ($root | path join "scripts" "cli" "nu" "core" "boot.nu")
    assert_true ($boot_nu | path exists) "scripts/cli/nu/core/boot.nu exists"
    let boot_raw = (open --raw $boot_nu)
    assert_true (not ($boot_raw | str contains "carrier_jet")) "boot.nu has no stale carrier_jet reference"
    assert_true (not ($boot_raw | str contains "get-jet-entrypoint")) "boot.nu has no stale get-jet-entrypoint"

    let raw_nu_res = (^$nu.current-exe -c "print 'raw-nu-ok'" | complete)
    assert_eq $raw_nu_res.exit_code 0 "Raw nu -c executes cleanly inside ClauseOS"
    assert_eq ($raw_nu_res.stdout | str trim) "raw-nu-ok" "Raw nu -c returns expected stdout"

    # 7. Negative Host-Hygiene Redline: cx must abort if active host MISE_SHELL leaks in outside CLAUSE_STATUS=online
    let neg_res = (run_cx $root $is_win { CLAUSE_STATUS: null, MISE_SHELL: "pwsh", MISE_DATA_DIR: null } ["doctor"])
    assert_true ($neg_res.exit_code != 0) "Stage 0 aborts non-zero when external MISE_SHELL leaks in"

    # 8. Nested Session Guard: cx doctor succeeds when CLAUSE_STATUS=online from inside .home
    let nested_res = (run_cx $root $is_win { CI: "true", CLAUSE_STATUS: "online" } ["doctor"])
    assert_eq $nested_res.exit_code 0 "Nested cx doctor succeeds when CLAUSE_STATUS=online"

    # 9. Runtime MISE_ENV & CLAUSE_REQUIRED_ENGINES Auto-Discovery (12b A:1)
    let probe_toml   = ($root | path join ".mise.ci_probe.toml")
    let skipped_toml = ($root | path join ".mise.ci_skipped.local.toml")
    let local_toml   = ($root | path join ".mise.local.toml")
    let created_local = (not ($local_toml | path exists))

    try {
        "[env]\nCLAUSE_CI_PROBE_ENV = \"discovered\"\n" | save -f $probe_toml
        "[env]\nCLAUSE_CI_LOCAL_PROBE = \"should_not_auto_discover\"\n" | save -f $skipped_toml
        if $created_local {
            "# transient ci local probe\n" | save -f $local_toml
        }

        # 9a. Unset MISE_ENV auto-discovers ci_probe while skipping *.local overlays
        let disc_res = (run_cx $root $is_win { CI: "true", CLAUSE_STATUS: "online", MISE_ENV: null, CLAUSE_REQUIRED_ENGINES: null } ["drv" "env" "--json"])
        if $disc_res.exit_code != 0 {
            print $disc_res.stdout
            print $disc_res.stderr
        }
        assert_eq $disc_res.exit_code 0 "cx drv env --json exits 0 with unset MISE_ENV"
        let disc_env = (extract_json_obj $disc_res.stdout)
        assert_eq ($disc_env | get -o CLAUSE_CI_PROBE_ENV | default "") "discovered" "Stage 0 auto-discovers .mise.ci_probe.toml when MISE_ENV is unset"
        assert_true (not ("CLAUSE_CI_LOCAL_PROBE" in $disc_env)) "Stage 0 skips *.local overlays during MISE_ENV auto-discovery"

        # 9b. Explicit caller MISE_ENV=000-paths override is preserved
        let ovr_res = (run_cx $root $is_win { CI: "true", CLAUSE_STATUS: "online", MISE_ENV: "000-paths" } ["drv" "env" "--json"])
        assert_eq $ovr_res.exit_code 0 "cx drv env --json exits 0 with explicit MISE_ENV=000-paths"
        let ovr_env = (extract_json_obj $ovr_res.stdout)
        assert_true (not ("CLAUSE_CI_PROBE_ENV" in $ovr_env)) "Explicit caller MISE_ENV=000-paths override is preserved"

        # 9c. Explicit caller CLAUSE_REQUIRED_ENGINES override is preserved through Stage 2 probe
        let eng_res = (run_cx $root $is_win { CI: "true", CLAUSE_STATUS: "online", CLAUSE_REQUIRED_ENGINES: "ci_probe_engine" } ["doctor"])
        assert_eq $eng_res.exit_code 0 "cx doctor succeeds with explicit CLAUSE_REQUIRED_ENGINES override"
        assert_true (($eng_res.stdout | str contains "ci_probe_engine") or ($eng_res.stderr | str contains "ci_probe_engine")) "Explicit CLAUSE_REQUIRED_ENGINES override is preserved in Stage 2 probe"
    } catch { |err|
        if ($probe_toml | path exists) { rm -f $probe_toml }
        if ($skipped_toml | path exists) { rm -f $skipped_toml }
        if $created_local and ($local_toml | path exists) { rm -f $local_toml }
        error make { msg: $"[FAIL] Runtime MISE_ENV discovery test threw error: ($err.msg)" }
    }

    if ($probe_toml | path exists) { rm -f $probe_toml }
    if ($skipped_toml | path exists) { rm -f $skipped_toml }
    if $created_local and ($local_toml | path exists) { rm -f $local_toml }

    # 10. Host-Manager Binary Redlines: platform-scoped unmanaged managers outside .home/ on PATH (12b A:2)
    let external_base = if ($env.RUNNER_TEMP? | is-not-empty) and (not (($env.RUNNER_TEMP | path expand) | str starts-with $clause_home)) {
        $env.RUNNER_TEMP | path expand
    } else if (not $is_win) and ("/tmp" | path exists) {
        "/tmp"
    } else {
        $root | path dirname
    }
    let host_only_paths = ($norm_paths | where { |p|
        let p_cmp = if $is_win { $p | str lowercase | str replace -a '/' '\' } else { $p }
        ($p_cmp != $h_cmp) and (not ($p_cmp | str starts-with $home_prefix))
    })
    let boot_log = ($env.CLAUSE_BOOTSTRAP_LOG? | default ($env.CLAUSE_LOGS_DIR | path join "bootstrap.log"))
    let host_mgrs = if $is_win { ["mise", "scoop"] } else { ["mise", "brew"] }

    for mgr in $host_mgrs {
        let fake_host_dir = ($external_base | path join $"clause_host_redline_($mgr)_(random uuid)")
        let polluted_path = ($host_only_paths | prepend $fake_host_dir)

        try {
            mkdir $fake_host_dir

            let fake_bin = if $is_win {
                let p = ($fake_host_dir | path join $"($mgr).cmd")
                "@echo off\necho fake-host-manager\n" | save -f $p
                $p
            } else {
                let p = ($fake_host_dir | path join $mgr)
                "#!/usr/bin/env sh\necho fake-host-manager\n" | save -f $p
                ^chmod +x $p
                $p
            }
            assert_true ($fake_bin | path exists) $"Staged dummy host manager ($fake_bin)"

            let log_lines_before = if ($boot_log | path exists) { (open --raw $boot_log | lines | length) } else { 0 }
            let mgr_res = (run_cx $root $is_win {
                CI: null
                CLAUSE_ALLOW_HOST_MANAGERS: null
                CLAUSE_STATUS: null
                MISE_SHELL: null
                __MISE_SESSION: null
                __MISE_DIFF: null
                MISE_DATA_DIR: null
                PATH: $polluted_path
            } ["doctor"])
            let log_lines_after = if ($boot_log | path exists) { (open --raw $boot_log | lines | length) } else { 0 }

            if $mgr_res.exit_code == 0 {
                print $"[DEBUG] fake_bin=($fake_bin) exists=($fake_bin | path exists) polluted_path_count=($polluted_path | length) head=($polluted_path | first 2 | str join ', ')"
                print $mgr_res.stdout
                print $mgr_res.stderr
            }
            assert_true ($mgr_res.exit_code != 0) $"Stage 0 aborts non-zero when unmanaged host '($mgr)' is on PATH"
            let combined_err = $"($mgr_res.stdout)\n($mgr_res.stderr)"
            assert_true ($combined_err | str contains $"Unmanaged host '($mgr)'") $"Stage 0 reports unmanaged host '($mgr)' redline"
            assert_eq $log_lines_after $log_lines_before $"Stage 0 aborts before writing bootstrap.log on unmanaged '($mgr)'"
        } catch { |err|
            if ($fake_host_dir | path exists) { rm -rf $fake_host_dir }
            error make { msg: $"[FAIL] Host-manager binary redline test threw error: ($err.msg)" }
        }

        if ($fake_host_dir | path exists) { rm -rf $fake_host_dir }
    }

    # 11. CI=true Runner PATH Scrubbing: runner scoop/homebrew dirs are scrubbed while .home/ leads PATH (12b A:3)
    let fake_ci_root = ($external_base | path join $"clause_ci_scrub_(random uuid)")
    let fake_ci_runner_dir = if $is_win {
        $fake_ci_root | path join "scoop" "shims"
    } else {
        $fake_ci_root | path join "homebrew" "bin"
    }
    let ci_polluted_path = ($host_only_paths | prepend $fake_ci_runner_dir)

    try {
        mkdir $fake_ci_runner_dir
        if $is_win {
            "@echo off\necho fake-runner-scoop\n" | save -f ($fake_ci_runner_dir | path join "scoop.cmd")
        } else {
            let fake_brew = ($fake_ci_runner_dir | path join "brew")
            "#!/usr/bin/env sh\necho fake-runner-brew\n" | save -f $fake_brew
            ^chmod +x $fake_brew
        }

        let scrub_res = (run_cx $root $is_win {
            CI: "true"
            CLAUSE_ALLOW_HOST_MANAGERS: null
            CLAUSE_STATUS: null
            MISE_SHELL: null
            __MISE_SESSION: null
            __MISE_DIFF: null
            MISE_DATA_DIR: null
            PATH: $ci_polluted_path
        } ["drv" "env" "--json"])
        if $scrub_res.exit_code != 0 {
            print $scrub_res.stdout
            print $scrub_res.stderr
        }
        assert_eq $scrub_res.exit_code 0 "Stage 0 succeeds with CI=true by scrubbing runner scoop/homebrew dir before redlines"

        let scrub_env = (extract_json_obj $scrub_res.stdout)
        let path_val = (
            $scrub_env
            | transpose k v
            | where { |r| ($r.k | str lowercase) == "path" }
            | get -o 0.v
            | default ""
        )
        assert_true ($path_val | is-not-empty) "Compiled CI environment exports PATH"

        let scrubbed_entries = ($path_val | split row (char esep) | where { |p| ($p | str trim) != "" })
        let scrub_tag = ($fake_ci_root | path basename | str lowercase)
        let has_runner_leak = ($scrubbed_entries | any { |p| ($p | str lowercase | str contains $scrub_tag) })
        assert_true (not $has_runner_leak) "CI=true scrubbed runner scoop/homebrew directory from PATH"

        let first_entry = ($scrubbed_entries | first | path expand)
        let first_cmp = if $is_win { $first_entry | str lowercase | str replace -a '/' '\' } else { $first_entry }
        assert_true (($first_cmp == $h_cmp) or ($first_cmp | str starts-with $home_prefix)) $"CI=true keeps .home/ at PATH index 0 [head: ($first_entry)]"
    } catch { |err|
        if ($fake_ci_root | path exists) { rm -rf $fake_ci_root }
        error make { msg: $"[FAIL] CI=true runner PATH scrubbing test threw error: ($err.msg)" }
    }

    if ($fake_ci_root | path exists) { rm -rf $fake_ci_root }

    # 12. Lexical config/env/*.toml Discovery & 8-Pass ${VAR} Expansion (12b A:4)
    let probe_env_toml = ($root | path join "config" "env" "99-ci-probe.toml")
    let probe_mise_toml = ($root | path join ".mise.ci_probe.toml")
    try {
        "[env]\nCLAUSE_CI_CHAIN_A = \"${CLAUSE_CACHE_DIR}/ci_probe_a\"\nCLAUSE_CI_CHAIN_B = \"${CLAUSE_CI_CHAIN_A}/ci_probe_b\"\n" | save -f $probe_env_toml
        "[env]\nCLAUSE_CI_ECHO = \"{{ env.CLAUSE_CI_CHAIN_B }}\"\n" | save -f $probe_mise_toml

        let chain_res = (run_cx $root $is_win { CI: "true", CLAUSE_STATUS: "online", MISE_ENV: null } ["drv" "env" "--json"])
        if $chain_res.exit_code != 0 {
            print $chain_res.stdout
            print $chain_res.stderr
        }
        assert_eq $chain_res.exit_code 0 "cx drv env --json exits 0 with config/env/99-ci-probe.toml"
        let chain_env = (extract_json_obj $chain_res.stdout)
        let chain_b = ($chain_env | get -o CLAUSE_CI_ECHO | default "" | str trim)
        assert_true ($chain_b | is-not-empty) "Stage 0 lexically discovers config/env/99-ci-probe.toml"
        assert_true (not ($chain_b =~ '\$\{[A-Za-z0-9_]+\}')) "Chained ${VAR} references in 99-ci-probe.toml are fully expanded"

        let cache_dir_cmp = ($env.CLAUSE_CACHE_DIR | path expand)
        let expected_chain_b = ($cache_dir_cmp | path join "ci_probe_a" "ci_probe_b")
        let chain_b_cmp = if $is_win { $chain_b | str lowercase | str replace -a '/' '\' } else { $chain_b }
        let exp_b_cmp = if $is_win { $expected_chain_b | str lowercase | str replace -a '/' '\' } else { $expected_chain_b }
        assert_eq $chain_b_cmp $exp_b_cmp "8-pass expansion resolves chained CLAUSE_CI_CHAIN_B to CLAUSE_CACHE_DIR/ci_probe_a/ci_probe_b"
    } catch { |err|
        if ($probe_env_toml | path exists) { rm -f $probe_env_toml }
        if ($probe_mise_toml | path exists) { rm -f $probe_mise_toml }
        error make { msg: $"[FAIL] Lexical config/env/*.toml expansion test threw error: ($err.msg)" }
    }

    if ($probe_env_toml | path exists) { rm -f $probe_env_toml }
    if ($probe_mise_toml | path exists) { rm -f $probe_mise_toml }

    # 13. Windows cx.bat Entrypoint Parity (12b A:5)
    if $is_win {
        let cx_bat = ($root | path join "cx.bat")
        assert_true ($cx_bat | path exists) "cx.bat entrypoint exists at project root"

        let bat_ver = (with-env { CI: "true", CLAUSE_STATUS: "online" } { ^cmd /c $cx_bat --version | complete })
        if $bat_ver.exit_code != 0 {
            print $bat_ver.stdout
            print $bat_ver.stderr
        }
        assert_eq $bat_ver.exit_code 0 "cx.bat --version exits 0"
        assert_true ($bat_ver.stdout | str contains $"v($expected_ver)") $"cx.bat --version prints v($expected_ver)"

        let bat_short = (with-env { CI: "true", CLAUSE_STATUS: "online" } { ^cmd /c $cx_bat --version --short | complete })
        assert_eq $bat_short.exit_code 0 "cx.bat --version --short exits 0"
        assert_true ($bat_short.stdout | str contains $expected_ver) $"cx.bat --version --short prints ($expected_ver)"

        let bat_doc = (with-env { CI: "true", CLAUSE_STATUS: "online" } { ^cmd /c $cx_bat doctor | complete })
        assert_eq $bat_doc.exit_code 0 "cx.bat doctor exits 0"
        assert_true ($bat_doc.stdout | str contains "Welcome to the ClauseOS Workbench") "cx.bat doctor prints welcome"

        let bat_fail = (with-env { CI: "true", CLAUSE_STATUS: "online" } { ^cmd /c $cx_bat drv install -g jq | complete })
        assert_true ($bat_fail.exit_code != 0) "cx.bat propagates non-zero exit codes from cx.ps1"
    }
}
