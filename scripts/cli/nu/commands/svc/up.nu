# ==============================================================================
# ClauseOS Daemon Supervisor Start (`cx svc:up`)
# ==============================================================================

export def main [
    service?: string   # Optional daemon name (omit to start all declared daemons)
] {
    if ($service != null) {
        print $"▶ Starting daemon '($service)' via mise daemons..."
        ^mise daemons start $service
    } else {
        print "▶ Starting all declared ClauseOS daemons via mise daemons..."
        ^mise daemons start --all
    }
}