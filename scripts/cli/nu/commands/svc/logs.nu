# ==============================================================================
# ClauseOS Daemon Log Tail (`cx svc:logs`)
# ==============================================================================

export def main [
    service: string
    --tail (-n): int = 50
] {
    ^mise daemons logs $service --tail ($tail | into string)
}