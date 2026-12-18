# scripts/cli/nu/commands/svc/logs.nu
# Show output of ClauseOS project daemons (`cx svc:logs [service]`)

def main [
    service?: string         # Optional daemon name (omit to show all project daemons)
    --lines (-n): int = 50   # Number of lines to show
    --since: string = ""     # Show logs since duration (e.g. 5min)
    --grep: string = ""      # Filter log lines by pattern
] {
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

    ^mise daemons logs ...$args
}