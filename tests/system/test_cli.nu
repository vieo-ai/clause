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

    # 3. Plugin Subtree Manager (`cx plugin`) help & real local bare-remote E2E (12b E:1)
    let plugin_help = (^$nu.current-exe $mod_nu plugin | complete)
    assert_eq $plugin_help.exit_code 0 "cx plugin exits 0"
    assert_true ($plugin_help.stdout | str contains "ClauseOS Plugin Subtree Manager") "cx plugin prints usage"

    let plugin_tmp = ($temp_dir | path join $"ci_plugin_(random uuid)")
    let upstream_src = ($plugin_tmp | path join "upstream")
    let bare_remote  = ($plugin_tmp | path join "upstream.git")
    let work_repo    = ($plugin_tmp | path join "work")

    try {
        mkdir $upstream_src
        mkdir $work_repo

        # Initialize upstream plugin repo + bare remote
        do {
            cd $upstream_src
            ^git init -b main | complete
            ^git config user.name "Clause CI"
            ^git config user.email "ci@clause.local"
            "return { name = 'testplugin', version = '1.0.0' }" | save -f ($upstream_src | path join "plugin.lua")
            ^git add plugin.lua | complete
            ^git commit -m "init plugin v1" | complete
        }
        ^git clone --bare $upstream_src $bare_remote | complete

        # Initialize throwaway consumer repo
        do {
            cd $work_repo
            ^git init -b main | complete
            ^git config user.name "Clause CI"
            ^git config user.email "ci@clause.local"
            "# throwaway repo" | save -f ($work_repo | path join "README.md")
            ^git add README.md | complete
            ^git commit -m "init work repo" | complete

            # Negative check: pull before add must abort non-zero
            let pull_untracked = (^$nu.current-exe $mod_nu plugin pull testplugin $bare_remote main | complete)
            assert_true ($pull_untracked.exit_code != 0) "cx plugin pull on untracked prefix aborts non-zero"

            # Add subtree from local bare remote
            let add_res = (^$nu.current-exe $mod_nu plugin add testplugin $bare_remote main | complete)
            if $add_res.exit_code != 0 {
                print $add_res.stdout
                print $add_res.stderr
            }
            assert_eq $add_res.exit_code 0 "cx plugin add testplugin from local bare remote exits 0"

            let mounted_lua = ($work_repo | path join "plugins" "cx-testplugin" "plugin.lua")
            assert_true ($mounted_lua | path exists) "plugins/cx-testplugin/plugin.lua mounted"
            let tracked = (^git ls-files -- "plugins/cx-testplugin" | complete)
            assert_true ($tracked.stdout | str contains "plugins/cx-testplugin/plugin.lua") "plugins/cx-testplugin is committed and tracked in git"

            # Negative check: duplicate add must abort non-zero
            let dup_add = (^$nu.current-exe $mod_nu plugin add testplugin $bare_remote main | complete)
            assert_true ($dup_add.exit_code != 0) "cx plugin add on existing prefix aborts non-zero"
        }

        # Push v2 to bare remote and test `cx plugin pull`
        do {
            cd $upstream_src
            "return { name = 'testplugin', version = '2.0.0' }" | save -f ($upstream_src | path join "plugin.lua")
            ^git add plugin.lua | complete
            ^git commit -m "bump plugin v2" | complete
            ^git push $bare_remote main | complete
        }

        do {
            cd $work_repo
            let pull_res = (^$nu.current-exe $mod_nu plugin pull testplugin $bare_remote main | complete)
            if $pull_res.exit_code != 0 {
                print $pull_res.stdout
                print $pull_res.stderr
            }
            assert_eq $pull_res.exit_code 0 "cx plugin pull testplugin exits 0"
            let updated_lua = (open --raw ($work_repo | path join "plugins" "cx-testplugin" "plugin.lua"))
            assert_true ($updated_lua | str contains "2.0.0") "cx plugin pull updates plugins/cx-testplugin to v2.0.0"
        }
    } catch { |err|
        if ($plugin_tmp | path exists) { rm -rf $plugin_tmp }
        error make { msg: $"[FAIL] CLI plugin subtree test threw error: ($err.msg)" }
    }
    if ($plugin_tmp | path exists) { rm -rf $plugin_tmp }

    # 4. Source Bundle Exporter (`cx bundle`) E2E, Exclusion & `--include-docs` Contract (12b E:2)
    let bundle_dir = ($temp_dir | path join $"ci_bundle_(random uuid)")
    let bundle_md  = ($bundle_dir | path join "06-test-bundle.md")
    let bundle_csv = ($bundle_dir | path join "11-test-history.csv")
    let bundle_repo = ($bundle_dir | path join "repo")

    try {
        mkdir $bundle_dir

        # 4a. Real repository bundle export
        let bundle_res = (^$nu.current-exe $mod_nu bundle --out $bundle_md --git-out $bundle_csv | complete)
        if $bundle_res.exit_code != 0 {
            print $bundle_res.stdout
            print $bundle_res.stderr
        }
        assert_eq $bundle_res.exit_code 0 "cx bundle --out --git-out exits 0"
        assert_true ($bundle_md | path exists) "cx bundle creates Markdown output"
        let bundle_raw = (open --raw $bundle_md)
        let bundle_lines = ($bundle_raw | lines)
        assert_true (($bundle_raw | str length) > 0) "cx bundle Markdown output is non-empty"
        assert_true (not ($bundle_lines | any {|l| ($l | str starts-with "## `.home/") or ($l | str starts-with "- [`.home/") })) "cx bundle excludes .home/ files"
        assert_true (not ($bundle_lines | any {|l| ($l | str starts-with "## `") and ($l | str ends-with ".png`") })) "cx bundle excludes binary .png files"

        if (($root | path join ".git") | path exists) {
            assert_true ($bundle_csv | path exists) "cx bundle creates Git history CSV"
            assert_true ((open --raw $bundle_csv | str length) > 0) "cx bundle Git history CSV is non-empty"
        }

        # 4b. Isolated contract test for `.home/`, binary exclusions, and `--include-docs`
        mkdir ($bundle_repo | path join "src")
        mkdir ($bundle_repo | path join "docs")
        mkdir ($bundle_repo | path join "assets")
        mkdir ($bundle_repo | path join ".home")

        do {
            cd $bundle_repo
            ^git init -b main | complete
            ^git config user.name "Clause CI"
            ^git config user.email "ci@clause.local"

            "print 'hello'" | save -f ($bundle_repo | path join "src" "app.nu")
            "# Probe Doc" | save -f ($bundle_repo | path join "docs" "ci-doc-probe.md")
            "PNG_STUB" | save -f ($bundle_repo | path join "assets" "logo.png")
            "SECRET_HOME" | save -f ($bundle_repo | path join ".home" "leak.txt")

            ^git add src/app.nu docs/ci-doc-probe.md assets/logo.png | complete
            ^git add -f .home/leak.txt | complete
            ^git commit -m "seed bundle contract repo" | complete
        }

        let bundle_nu = ($root | path join "scripts" "cli" "nu" "commands" "bundle.nu")
        let b_no_docs = ($bundle_dir | path join "no-docs.md")
        let b_no_csv  = ($bundle_dir | path join "no-docs.csv")
        let res_no_docs = (with-env { CLAUSE_PROJECT_ROOT: $bundle_repo } {
            ^$nu.current-exe $bundle_nu --out $b_no_docs --git-out $b_no_csv | complete
        })
        if $res_no_docs.exit_code != 0 {
            print $res_no_docs.stdout
            print $res_no_docs.stderr
        }
        assert_eq $res_no_docs.exit_code 0 "cx bundle (default, no --include-docs) exits 0"
        let raw_no_docs = (open --raw $b_no_docs)
        assert_true ($raw_no_docs | str contains "src/app.nu") "cx bundle includes tracked source files"
        assert_true (not ($raw_no_docs | str contains ".home/leak.txt")) "cx bundle excludes tracked .home/ files"
        assert_true (not ($raw_no_docs | str contains "assets/logo.png")) "cx bundle excludes binary .png assets"
        assert_true (not ($raw_no_docs | str contains "docs/ci-doc-probe.md")) "cx bundle excludes docs/ when --include-docs is omitted"

        let b_with_docs = ($bundle_dir | path join "with-docs.md")
        let b_with_csv  = ($bundle_dir | path join "with-docs.csv")
        let res_with_docs = (with-env { CLAUSE_PROJECT_ROOT: $bundle_repo } {
            ^$nu.current-exe $bundle_nu --out $b_with_docs --git-out $b_with_csv --include-docs | complete
        })
        if $res_with_docs.exit_code != 0 {
            print $res_with_docs.stdout
            print $res_with_docs.stderr
        }
        assert_eq $res_with_docs.exit_code 0 "cx bundle --include-docs exits 0"
        let raw_with_docs = (open --raw $b_with_docs)
        assert_true ($raw_with_docs | str contains "docs/ci-doc-probe.md") "cx bundle --include-docs includes docs/ markdown"
        assert_true (not ($raw_with_docs | str contains ".home/leak.txt")) "cx bundle --include-docs still excludes .home/"
        assert_true (not ($raw_with_docs | str contains "assets/logo.png")) "cx bundle --include-docs still excludes binary assets"
    } catch { |err|
        if ($bundle_dir | path exists) { rm -rf $bundle_dir }
        error make { msg: $"[FAIL] CLI bundle test threw error: ($err.msg)" }
    }
    if ($bundle_dir | path exists) { rm -rf $bundle_dir }
}
