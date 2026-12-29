# scripts/cli/nu/commands/svc/status.nu
# ClauseOS Daemon Supervisor Status (`cx svc:status`)

def main [] {
    let is_win = (($nu.os-info.name | str lowercase) == "windows")
    let mise_name = if $is_win { "mise.exe" } else { "mise" }
    let mise_bin = ($env.CLAUSE_BIN_DIR | path join $mise_name)

    if not ($mise_bin | path exists) {
        error make { msg: $"[ClauseOS] Hermetic Mise driver not found at ($mise_bin)." }
    }

    ^$mise_bin daemons status
}
