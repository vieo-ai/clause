# scripts/cli/nu/mod.nu
# Universal Command Router for ClauseOS

export use commands/banner.nu

def resolve-command-script [commands_dir: string, cmd: string, ext: string] {
    let nested_rel = ($cmd | split row ":" | path join)
    let nested_script = ($commands_dir | path join $"($nested_rel).($ext)")
    if ($nested_script | path exists) {
        return $nested_script
    }

    let default_script = ($commands_dir | path join $nested_rel $"_default.($ext)")
    if ($default_script | path exists) {
        return $default_script
    }

    # DEF-11: Backward compatibility redirect for flat package manager commands
    if ($cmd in ["scoop", "brew", "mise", "add"]) {
        let pkg_script = ($commands_dir | path join "pkg" $"($cmd).($ext)")
        if ($pkg_script | path exists) {
            return $pkg_script
        }
    }

    let flat_rel = ($cmd | str replace -a ":" "_")
    ($commands_dir | path join $"($flat_rel).($ext)")
}

def show-version [root: string, ...args: string] {
    let manifest = ($env.CLAUSE_MANIFEST? | default ($root | path join ".clause.toml"))
    if not ($manifest | path exists) {
        error make { msg: $"[ClauseOS] Manifest not found at ($manifest)" }
    }

    let doc = (open $manifest)
    let proj = ($doc | get -o project | default {})
    let name = ($proj | get -o name | default "ClauseOS")
    let ver = ($proj | get -o version | default "")

    if ($ver | is-empty) {
        error make { msg: $"[ClauseOS] Missing [project].version in ($manifest)" }
    }

    if ($args | any {|a| $a in ["--short", "-s"] }) {
        print $ver
        return
    }

    let edition = ($proj | get -o edition | default "")
    let channel = ($proj | get -o channel | default "")
    let meta = ([$edition $channel] | where {|x| ($x | is-not-empty) } | str join "/")

    if ($meta | is-not-empty) {
        print $"($name) v($ver) \(($meta)\)"
    } else {
        print $"($name) v($ver)"
    }
}

def --wrapped main [cmd?: string, ...args: string] {
    let root = ($env.CLAUSE_PROJECT_ROOT? | default ($env.PWD))

    if ($cmd | is-empty) or ($cmd == "list") or ($cmd == "--help") or ($cmd == "-h") {
        show-help $root
        return
    }

    if ($cmd in ["--version", "-V", "-v", "version"]) {
        show-version $root ...$args
        return
    }

    let bin_dir = ($env.CLAUSE_BIN_DIR? | default ($root | path join ".home" ".local" "bin"))
    let nu_bin = $nu.current-exe

    # 1. Search Nushell Engine: scripts/cli/nu/commands/<command>.nu
    let nu_script = (resolve-command-script ($root | path join "scripts" "cli" "nu" "commands") $cmd "nu")
    if ($nu_script | path exists) {
        ^$nu_bin $nu_script ...$args
        return
    }

    # 2. Search TypeScript Engine (Bun): scripts/cli/ts/commands/<command>.ts
    let ts_script = (resolve-command-script ($root | path join "scripts" "cli" "ts" "commands") $cmd "ts")
    if ($ts_script | path exists) {
        ^bun run $ts_script ...$args
        return
    }

    # 3. Search Python Engine: scripts/cli/py/commands/<command>.py
    let py_script = (resolve-command-script ($root | path join "scripts" "cli" "py" "commands") $cmd "py")
    if ($py_script | path exists) {
        ^python $py_script ...$args
        return
    }

    # 4. Search PowerShell Engine: scripts/cli/ps1/commands/<command>.ps1
    let ps_script = (resolve-command-script ($root | path join "scripts" "cli" "ps1" "commands") $cmd "ps1")
    if ($ps_script | path exists) {
        let is_win = (($nu.os-info.name | str lowercase) == "windows")
        let pwsh_name = if $is_win { "pwsh.exe" } else { "pwsh" }
        let pwsh_bin = ($bin_dir | path join $pwsh_name)

        let pwsh_cmd = if ($pwsh_bin | path exists) { $pwsh_bin } else { "powershell" }
        ^$pwsh_cmd -NoProfile -ExecutionPolicy Bypass -File $ps_script ...$args
        return
    }

    # 5. Search POSIX/Bash Engine: scripts/cli/sh/commands/<command>.sh
    let sh_script = (resolve-command-script ($root | path join "scripts" "cli" "sh" "commands") $cmd "sh")
    if ($sh_script | path exists) {
        ^bash $sh_script ...$args
        return
    }

    # 6. Search Gleam Control Plane Engine
    let gleam_dir = ($root | path join "packages" "clause_cli")
    if ($gleam_dir | path exists) {
        try {
            gleam run --project $gleam_dir -- $cmd ...$args
            return
        } catch {}
    }

    # 7. Fallback: Execute hermetic binary on PATH (e.g. `cx jq --version`)
    if (which $cmd | is-not-empty) {
        ^$cmd ...$args
        return
    }

    # 8. Fallback: Execute Mise-managed tool via `mise exec` (e.g. `cx rg --version`)
    let is_win = (($nu.os-info.name | str lowercase) == "windows")
    let mise_bin = ($bin_dir | path join (if $is_win { "mise.exe" } else { "mise" }))
    if ($mise_bin | path exists) {
        let has_tool = ((^$mise_bin which $cmd | complete).exit_code == 0)
        if $has_tool {
            ^$mise_bin exec -- $cmd ...$args
            return
        }
    }

    print $"(ansi red)FAIL(ansi reset) Command [($cmd)] not found in .nu, .ts, .py, .ps1, .sh, .gleam, or PATH."
    exit 1
}

def discover-nu-commands [root: string] {
    let commands_dir = ($root | path join "scripts" "cli" "nu" "commands")
    if not ($commands_dir | path exists) {
        return []
    }

    let norm_dir = ($commands_dir | path expand | str replace -a "\\" "/")
    glob $"($norm_dir)/**/*.nu"
    | each {|f|
        let rel = ($f | str replace -a "\\" "/" | str replace $"($norm_dir)/" "" | str replace -r '\.nu$' "")
        let parts = ($rel | split row "/")
        let last = ($parts | last)
        if $last == "_default" {
            $parts | drop 1 | str join ":"
        } else {
            $parts | str join ":"
        }
    }
    | where {|c| ($c | is-not-empty) }
    | uniq
    | sort
}

def show-help [root: string] {
    print $"(ansi cyan_bold)ClauseOS Workbench — Universal Console Engine(ansi reset)"
    print "Usage: cx <command> [...args]"
    print "       cx [--version | -V | -v] [--short]\n"

    let cmds = (discover-nu-commands $root)
    if ($cmds | is-not-empty) {
        print $"(ansi yellow_bold)Available Commands:(ansi reset)"
        for c in $cmds {
            print $"  • (ansi green)cx ($c)(ansi reset)"
        }
        print ""
    }

    print $"(ansi yellow_bold)Engine Search Routes:(ansi reset)"
    print "  • scripts/cli/nu/commands/*.nu"
    print "  • scripts/cli/ts/commands/*.ts"
    print "  • scripts/cli/py/commands/*.py"
    print "  • scripts/cli/ps1/commands/*.ps1"
    print "  • scripts/cli/sh/commands/*.sh"
    print "  • packages/clause_cli/ (.gleam)"
    print "  • Hermetic PATH binaries (e.g. `cx jq --version`)"
}
