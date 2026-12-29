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

def --wrapped main [cmd?: string, ...args: string] {
    if ($cmd | is-empty) or ($cmd == "list") or ($cmd == "--help") or ($cmd == "-h") {
        show-help
        return
    }

    let root = ($env.CLAUSE_PROJECT_ROOT? | default ($env.PWD))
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
        let bash_cmd = "bash"
        ^$bash_cmd $sh_script ...$args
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

    print $"(ansi red)FAIL(ansi reset) Command [($cmd)] not found in .nu, .ts, .py, .ps1, .sh, .gleam, or PATH."
    exit 1
}

def show-help [] {
    print $"(ansi cyan_bold)ClauseOS Workbench — Universal Console Engine(ansi reset)"
    print "Usage: clause <command> [...args]\n"
    print "Engine Search Routes:"
    print "  • scripts/cli/nu/commands/*.nu"
    print "  • scripts/cli/ts/commands/*.ts"
    print "  • scripts/cli/py/commands/*.py"
    print "  • scripts/cli/ps1/commands/*.ps1"
    print "  • scripts/cli/sh/commands/*.sh"
    print "  • packages/clause_cli/ (.gleam)"
    print "  • Hermetic PATH binaries"
}
