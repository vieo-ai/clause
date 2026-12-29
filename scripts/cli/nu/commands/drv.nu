# scripts/cli/nu/commands/drv.nu
# Driver & Overlay Engine CLI (`cx drv`)
# Exposes the full hermetic Mise substrate (overlays, bootstrap, plugins, shims,
# tasks, daemons, doctor) while enforcing zero-leak confinement inside .home/.
# For declarative .mise.<env>.toml package pinning, use `cx pkg:mise` / `cx pkg:add`.

def --wrapped main [...args: string] {
    if ($args | is-empty) or (($args | first) in ["--help", "-h", "help"]) {
        show-drv-help
        return
    }

    let cmd = ($args | first | default "" | str lowercase)

    # Enforce hermetic confinement: block global Mise mutations (-g / --global)
    if ($cmd in ["install", "i", "use", "u", "uninstall", "rm", "unlink", "set", "unset"]) and (
        $args | any {|a| ($a == "--global") or ($a =~ '^-[^-]*g') }
    ) {
        error make { msg: "[ClauseOS] Global Mise flags (-g / --global) are forbidden in `cx drv`." }
    }

    # Block `mise self-update` so .clause.toml remains the Stage 0/1 SSOT
    if ($cmd in ["self-update", "self_update"]) {
        error make { msg: "[ClauseOS] `mise self-update` is disabled; update the pinned version in `.clause.toml` instead." }
    }

    let is_win = (($nu.os-info.name | str lowercase) == "windows")
    let mise_name = if $is_win { "mise.exe" } else { "mise" }
    let mise_bin = ($env.CLAUSE_BIN_DIR | path join $mise_name)

    if not ($mise_bin | path exists) {
        error make { msg: $"[ClauseOS] Hermetic Mise driver not found at ($mise_bin)." }
    }

    ^$mise_bin ...$args
}

def show-drv-help [] {
    print $"(ansi cyan_bold)ClauseOS Driver & Overlay Engine \(cx drv\)(ansi reset)"
    print "Usage: cx drv <mise-subcommand> [...args]\n"
    print $"(ansi yellow_bold)Common Driver Operations:(ansi reset)"
    print $"  • (ansi green)cx drv doctor(ansi reset)              Diagnose Mise, shims, and active MISE_ENV overlays"
    print $"  • (ansi green)cx drv env(ansi reset)                 Inspect compiled overlay environment variables"
    print $"  • (ansi green)cx drv ls(ansi reset)                  List installed tools and active overlay versions"
    print $"  • (ansi green)cx drv plugins ls(ansi reset)          List installed Mise/Clause Lua plugins"
    print $"  • (ansi green)cx drv tasks(ansi reset)               List available Mise tasks across active overlays"
    print $"  • (ansi green)cx drv daemons <cmd>(ansi reset)       Control Pitchfork-backed background daemons"
    print $"  • (ansi green)cx drv bootstrap <cmd>(ansi reset)     Run Tier-1 package/bootstrap subcommands"
    print $"  • (ansi green)cx drv exec -- <cmd>(ansi reset)       Execute a command inside the compiled overlay\n"
    print $"(ansi dark_gray)Note: Use `cx pkg:add` or `cx pkg:mise` to install and pin versions into `.mise.<env>.toml`.(ansi reset)"
}
