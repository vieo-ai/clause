# scripts/cli/nu/commands/svc/down.nu
# ClauseOS Daemon Supervisor Stop (`cx svc:down [service]`)

export def main [
    service?: string   # Optional daemon name (omit to stop all running daemons)
] {
    let is_win = (($nu.os-info.name | str lowercase) == "windows")
    let mise_name = if $is_win { "mise.exe" } else { "mise" }
    let mise_bin = ($env.CLAUSE_BIN_DIR | path join $mise_name)

    if not ($mise_bin | path exists) {
        error make { msg: $"[ClauseOS] Hermetic Mise driver not found at ($mise_bin)." }
    }

    if ($service != null) {
        print $"■ Stopping daemon '($service)'..."
        ^$mise_bin daemons stop $service
    } else {
        print "■ Stopping all ClauseOS daemons..."
        ^$mise_bin daemons stop --all
    }
}
