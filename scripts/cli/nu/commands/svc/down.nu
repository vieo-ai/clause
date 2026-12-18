# ==============================================================================
# ClauseOS Daemon Supervisor Stop (`cx svc:down`)
# ==============================================================================

export def main [
    service?: string   # Optional daemon name (omit to stop all running daemons)
] {
    if ($service != null) {
        print $"■ Stopping daemon '($service)'..."
        ^mise daemons stop $service
    } else {
        print "■ Stopping all ClauseOS daemons..."
        ^mise daemons stop --all
    }
}