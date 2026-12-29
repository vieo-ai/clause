# scripts/cli/nu/commands/svc/logs.nu
# Show output of ClauseOS project daemons (`cx svc:logs [service]`)

def main [
    service?: string         # Optional daemon name (omit to show all project daemons)
    --lines (-n): int = 50   # Number of lines to show
    --since: string = ""     # Show logs since duration (e.g. 5min)
    --grep: string = ""      # Filter log lines by pattern
] {
    let is_win = (($nu.os-info.name | str lowercase) == "windows")
    let mise_name = if $is_win { "mise.exe" } else { "mise" }
    let mise_bin = ($env.CLAUSE_BIN_DIR | path join $mise_name)

    if not ($mise_bin | path exists) {
        error make { msg: $"[ClauseOS] Hermetic Mise driver not found at ($mise_bin)." }
    }

    mut args = []

    if ($service | is-not-empty) {
        $args = ($args | append $service)
    }

    $args = ($args | append ["-n" ($lines | into string)])

    if ($since | is-not-empty) {
        $args = ($args | append ["--since" $since])
    }

    if ($grep | is-not-empty) {
        $args = ($args | append ["--grep" $grep])
    }

    ^$mise_bin daemons logs ...$args
}
