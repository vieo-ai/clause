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

def run_cx_cmd [root: string, is_win: bool, mise_env: string, ...args: string] {
    if $is_win {
        let cx_ps1 = ($root | path join "cx.ps1")
        let pwsh_bin = ($env.CLAUSE_BIN_DIR | path join "pwsh.exe")
        let pwsh_cmd = if ($pwsh_bin | path exists) { $pwsh_bin } else if (which pwsh | is-not-empty) { "pwsh" } else { "powershell" }
        with-env { CI: "true", CLAUSE_STATUS: "online", MISE_ENV: $mise_env } {
            ^$pwsh_cmd -NoProfile -ExecutionPolicy Bypass -File $cx_ps1 ...$args | complete
        }
    } else {
        let cx_sh = ($root | path join "cx.sh")
        with-env { CI: "true", CLAUSE_STATUS: "online", MISE_ENV: $mise_env } {
            ^sh $cx_sh ...$args | complete
        }
    }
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
        "scripts/cli/nu/commands/pkg/_default.nu"
        "scripts/cli/nu/commands/pkg/add.nu"
        "scripts/cli/nu/commands/pkg/scoop.nu"
        "scripts/cli/nu/commands/pkg/brew.nu"
        "scripts/cli/nu/commands/pkg/mise.nu"
    ] {
        let full = ($root | path join $rel)
        assert_true ($full | path exists) $"Package script exists: ($rel)"
    }

    # 2. Real end-to-end `cx pkg:add <scoop|brew>:jq -e ci_test` + Windows Scoop Host-Hygiene Invariants
    let tier1_mgr = if $is_win { "scoop" } else { "brew" }
    let tier1_spec = $"($tier1_mgr):jq"
    let test_overlay = "ci_test"
    let overlay_toml = ($root | path join $".mise.($test_overlay).toml")
    let expected_path_entry = if $is_win {
        "{{ env.SCOOP }}/apps/jq/current"
    } else {
        "{{ env.HOMEBREW_PREFIX }}/bin"
    }

    # Ensure Tier-1 engine is bootstrapped on fresh CI runners
    if $is_win {
        let scoop_ps1 = ($env.SCOOP | path join "apps" "scoop" "current" "bin" "scoop.ps1")
        if not ($scoop_ps1 | path exists) {
            ^$mise_bin bootstrap packages apply --manager scoop
        }
        # Verify Scoop sterilization patch marker
        let sys_ps1 = ($env.SCOOP | path join "apps" "scoop" "current" "lib" "system.ps1")
        assert_true ($sys_ps1 | path exists) "Scoop lib/system.ps1 exists"
        assert_true ((open --raw $sys_ps1) | str contains "# clause-scoop-patches: 1") "Scoop retains # clause-scoop-patches: 1 marker"
    } else {
        let brew_bin = ($env.HOMEBREW_PREFIX | path join "bin" "brew")
        if not ($brew_bin | path exists) {
            ^$mise_bin bootstrap packages apply --manager brew
        }
    }

    # Snapshot Windows HKCU:\Environment\Path & real host Start Menu shortcuts before Scoop install
    let win_hygiene_before = if $is_win {
        let ps_cmd = '$k = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey("Environment"); $p = if ($k -and ($k.GetValueNames() -contains "Path")) { $k.GetValue("Path", "", "DoNotExpandEnvironmentNames") } else { "__NONE__" }; $sm = [Environment]::GetFolderPath("StartMenu"); $lnks = if (Test-Path $sm) { (Get-ChildItem -Path $sm -Filter "*.lnk" -Recurse -ErrorAction SilentlyContinue).Count } else { 0 }; [PSCustomObject]@{ path = $p; lnks = $lnks } | ConvertTo-Json -Compress'
        let res = (^powershell -NoProfile -Command $ps_cmd | complete)
        assert_eq $res.exit_code 0 "Snapshot Windows HKCU:\\Environment\\Path and Start Menu before Scoop"
        $res.stdout | from json
    } else {
        { path: "", lnks: 0 }
    }

    try {
        if ($overlay_toml | path exists) { rm -f $overlay_toml }

        let add_res = (^$nu.current-exe $mod_nu pkg:add $tier1_spec -e $test_overlay | complete)
        if $add_res.exit_code != 0 {
            print $add_res.stdout
            print $add_res.stderr
        }
        assert_eq $add_res.exit_code 0 $"cx pkg:add ($tier1_spec) -e ($test_overlay) exits 0"
        assert_true ($overlay_toml | path exists) $"cx pkg:add creates .mise.($test_overlay).toml"

        let doc = (open $overlay_toml)
        let pinned_ver = ($doc | get -o bootstrap.packages | get -o $tier1_spec | default "")
        assert_true ($pinned_ver | is-not-empty) $"($tier1_spec) version pinned in .mise.($test_overlay).toml: ($pinned_ver)"

        let pinned_paths = ($doc | get -o env._.path | default [])
        assert_true ($expected_path_entry in $pinned_paths) $"($expected_path_entry) pinned into [env._].path"

        let jq_res = (run_cx_cmd $root $is_win $test_overlay "jq" "--version")
        if $jq_res.exit_code != 0 {
            print $jq_res.stdout
            print $jq_res.stderr
        }
        assert_eq $jq_res.exit_code 0 "cx jq --version succeeds with pinned overlay"
        assert_true ($jq_res.stdout | str contains "jq-") $"cx jq --version outputs valid version: ($jq_res.stdout | str trim)"

        if $is_win {
            let ps_cmd = '$k = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey("Environment"); $p = if ($k -and ($k.GetValueNames() -contains "Path")) { $k.GetValue("Path", "", "DoNotExpandEnvironmentNames") } else { "__NONE__" }; $sm = [Environment]::GetFolderPath("StartMenu"); $lnks = if (Test-Path $sm) { (Get-ChildItem -Path $sm -Filter "*.lnk" -Recurse -ErrorAction SilentlyContinue).Count } else { 0 }; [PSCustomObject]@{ path = $p; lnks = $lnks } | ConvertTo-Json -Compress'
            let after_res = (^powershell -NoProfile -Command $ps_cmd | complete)
            assert_eq $after_res.exit_code 0 "Snapshot Windows HKCU:\\Environment\\Path and Start Menu after Scoop"
            let win_hygiene_after = ($after_res.stdout | from json)
            assert_eq $win_hygiene_after.path $win_hygiene_before.path "Scoop install caused zero HKCU:\\Environment\\Path mutations"
            assert_eq $win_hygiene_after.lnks $win_hygiene_before.lnks "Scoop install created zero host Start Menu .lnk shortcuts"
        }
    } catch { |err|
        if ($overlay_toml | path exists) { rm -f $overlay_toml }
        error make { msg: $"[FAIL] Tier-1 Package E2E test threw error: ($err.msg)" }
    }
    if ($overlay_toml | path exists) { rm -f $overlay_toml }

    # 3. Real `cx pkg:add mise:ripgrep` & `cx pkg:mise` E2E (12b D:1)
    let base_mise_toml = ($root | path join ".mise.toml")
    let base_mise_existed = ($base_mise_toml | path exists)
    let base_mise_backup = if $base_mise_existed { open --raw $base_mise_toml } else { "" }

    try {
        if ($overlay_toml | path exists) { rm -f $overlay_toml }

        let mise_add = (^$nu.current-exe $mod_nu pkg:add "mise:ripgrep" -e $test_overlay | complete)
        if $mise_add.exit_code != 0 {
            print $mise_add.stdout
            print $mise_add.stderr
        }
        assert_eq $mise_add.exit_code 0 $"cx pkg:add mise:ripgrep -e ($test_overlay) exits 0"
        assert_true ($overlay_toml | path exists) $"cx pkg:add mise:ripgrep creates .mise.($test_overlay).toml"

        let mise_doc = (open $overlay_toml)
        let rg_ver = ($mise_doc | get -o tools | get -o ripgrep | default "")
        assert_true ($rg_ver | is-not-empty) $"ripgrep pinned under [tools] in .mise.($test_overlay).toml: ($rg_ver)"
        let bad_boot_mise = ($mise_doc | get -o bootstrap.packages | get -o "mise:ripgrep" | default "")
        assert_true ($bad_boot_mise | is-empty) "mise:ripgrep is NOT written to [bootstrap.packages]"

        let rg_res = (run_cx_cmd $root $is_win $test_overlay "rg" "--version")
        if $rg_res.exit_code != 0 {
            print $rg_res.stdout
            print $rg_res.stderr
        }
        assert_eq $rg_res.exit_code 0 "cx rg --version succeeds with mise:ripgrep installed"
        assert_true ($rg_res.stdout | str contains "ripgrep") $"cx rg --version outputs valid version: ($rg_res.stdout | lines | first | str trim)"

        let mise_ls = (^$nu.current-exe $mod_nu pkg:mise ls | complete)
        assert_eq $mise_ls.exit_code 0 "cx pkg:mise ls exits 0"
        assert_true ($mise_ls.stdout | str contains "ripgrep") "cx pkg:mise ls lists ripgrep"
    } catch { |err|
        if $base_mise_existed { $base_mise_backup | save -f $base_mise_toml }
        if ($overlay_toml | path exists) { rm -f $overlay_toml }
        error make { msg: $"[FAIL] Mise Package E2E test threw error: ($err.msg)" }
    }
    if $base_mise_existed { $base_mise_backup | save -f $base_mise_toml }
    if ($overlay_toml | path exists) { rm -f $overlay_toml }

    # 4. Brew keg_only & Scoop env_set / env_add_path / multi-bin pinning contract (12b D:2)
    let toml_pin_nu = ($root | path join "scripts" "cli" "nu" "core" "toml_pin.nu")
    try {
        if ($overlay_toml | path exists) { rm -f $overlay_toml }
        let pin_script = $"use '($toml_pin_nu)' [pin-bootstrap-pkg]; pin-bootstrap-pkg 'scoop' 'probeapp' '1.2.3' { PROBE_HOME: '{{ env.SCOOP }}/apps/probeapp/current' } [ '{{ env.SCOOP }}/apps/probeapp/current/bin', '{{ env.SCOOP }}/apps/probeapp/current/libexec' ] '($test_overlay)'"
        let pin_res = (^$nu.current-exe -c $pin_script | complete)
        assert_eq $pin_res.exit_code 0 "toml_pin.nu pins env_set and multi-bin paths cleanly"

        let pin_doc = (open $overlay_toml)
        assert_eq ($pin_doc | get -o env.PROBE_HOME | default "") "{{ env.SCOOP }}/apps/probeapp/current" "env_set variable pinned under [env]"
        let pin_paths = ($pin_doc | get -o env._.path | default [])
        assert_true ("{{ env.SCOOP }}/apps/probeapp/current/bin" in $pin_paths) "multi-bin path 1 pinned under [env._].path"
        assert_true ("{{ env.SCOOP }}/apps/probeapp/current/libexec" in $pin_paths) "multi-bin path 2 pinned under [env._].path"

        if not $is_win {
            let brew_bin = ($env.HOMEBREW_PREFIX | path join "bin" "brew")
            let zlib_info = (^$brew_bin info --json=v2 zlib | complete)
            if $zlib_info.exit_code == 0 {
                let is_keg = ($zlib_info.stdout | from json | get -o formulae.0.keg_only | default false)
                if $is_keg {
                    let keg_res = (^$nu.current-exe $mod_nu pkg:brew install zlib -e $test_overlay | complete)
                    assert_eq $keg_res.exit_code 0 "cx pkg:brew install zlib (keg_only) exits 0"
                    let keg_doc = (open $overlay_toml)
                    let keg_paths = ($keg_doc | get -o env._.path | default [])
                    assert_true ("{{ env.HOMEBREW_PREFIX }}/opt/zlib/bin" in $keg_paths) "keg_only formula pins {{ env.HOMEBREW_PREFIX }}/opt/zlib/bin"
                } else {
                    print "  [SKIP] zlib is not keg_only on this POSIX target; skipping live keg_only install."
                }
            }
        }
    } catch { |err|
        if ($overlay_toml | path exists) { rm -f $overlay_toml }
        error make { msg: $"[FAIL] Manifest pinning contract test threw error: ($err.msg)" }
    }
    if ($overlay_toml | path exists) { rm -f $overlay_toml }

    # 5. Flat Alias & Namespace Help Routing (12b D:4 — guards DEF-09 & DEF-11)
    let pkg_help = (^$nu.current-exe $mod_nu pkg | complete)
    assert_eq $pkg_help.exit_code 0 "cx pkg (_default.nu) exits 0"
    assert_true ($pkg_help.stdout | str contains "cx pkg:add") "cx pkg help lists cx pkg:add"

    let alias_add = (^$nu.current-exe $mod_nu add "invalidbackend:foo" | complete)
    assert_true ($alias_add.exit_code != 0) "cx add routes to pkg/add.nu and rejects invalid backend"
    assert_true (($alias_add.stderr | str contains "Unsupported package backend") or ($alias_add.stdout | str contains "Unsupported package backend")) "cx add reports Unsupported package backend"

    let alias_mise = (^$nu.current-exe $mod_nu mise --version | complete)
    assert_eq $alias_mise.exit_code 0 "cx mise --version routes to pkg/mise.nu"

    let alias_scoop = (^$nu.current-exe $mod_nu scoop --version | complete)
    if $is_win {
        assert_eq $alias_scoop.exit_code 0 "cx scoop --version routes to pkg/scoop.nu on Windows"
    } else {
        assert_true ($alias_scoop.exit_code != 0) "cx scoop aborts non-zero on POSIX"
        assert_true (($alias_scoop.stderr | str contains "only supported on Windows") or ($alias_scoop.stdout | str contains "only supported on Windows")) "cx scoop routes to pkg/scoop.nu on POSIX"
    }

    let alias_brew = (^$nu.current-exe $mod_nu brew --version | complete)
    if $is_win {
        assert_true ($alias_brew.exit_code != 0) "cx brew aborts non-zero on Windows"
        assert_true (($alias_brew.stderr | str contains "only supported on POSIX") or ($alias_brew.stdout | str contains "only supported on POSIX")) "cx brew routes to pkg/brew.nu on Windows"
    } else {
        assert_eq $alias_brew.exit_code 0 "cx brew --version routes to pkg/brew.nu on POSIX"
    }

    # 6. Fail-closed guardrails
    let bad_res = (^$nu.current-exe $mod_nu pkg:add "invalidbackend:foo" | complete)
    assert_true ($bad_res.exit_code != 0) "cx pkg:add rejects unsupported backend with non-zero exit"
    assert_true (($bad_res.stderr | str contains "Unsupported package backend") or ($bad_res.stdout | str contains "Unsupported package backend")) "cx pkg:add reports unsupported backend error"

    let global_mise_res = (^$nu.current-exe $mod_nu pkg:mise install -g jq | complete)
    assert_true ($global_mise_res.exit_code != 0) "cx pkg:mise install -g aborts non-zero"

    if $is_win {
        let global_scoop_res = (^$nu.current-exe $mod_nu pkg:scoop install -g jq | complete)
        assert_true ($global_scoop_res.exit_code != 0) "cx pkg:scoop install -g aborts non-zero"
    } else {
        let cask_brew_res = (^$nu.current-exe $mod_nu pkg:brew install --cask jq | complete)
        assert_true ($cask_brew_res.exit_code != 0) "cx pkg:brew install --cask aborts non-zero"
    }
}
