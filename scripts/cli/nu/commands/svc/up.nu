# scripts/cli/nu/commands/svc/up.nu
# ClauseOS Daemon Supervisor Start (`cx svc:up [service]`)

export def main [
    service?: string   # Optional daemon name (omit to start all declared daemons)
] {
    let is_win = (($nu.os-info.name | str lowercase) == "windows")
    let mise_name = if $is_win { "mise.exe" } else { "mise" }
    let mise_bin = ($env.CLAUSE_BIN_DIR | path join $mise_name)

    if not ($mise_bin | path exists) {
        error make { msg: $"[ClauseOS] Hermetic Mise driver not found at ($mise_bin)." }
    }

    if ($service != null) {
        print $"▶ Starting daemon '($service)' via mise daemons..."
        ^$mise_bin daemons start $service
    } else {
        print "▶ Starting all declared ClauseOS daemons via mise daemons..."
        ^$mise_bin daemons start --all
    }
}
