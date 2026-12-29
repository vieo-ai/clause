# scripts/cli/nu/commands/svc/_default.nu
# Service Supervisor Namespace Help (`cx svc`)

def main [...args: string] {
    print $"(ansi cyan_bold)ClauseOS Workbench — Service Supervisor \(cx svc\)(ansi reset)"
    print "Usage: cx svc:<command> [...args]\n"

    print $"(ansi yellow_bold)Commands:(ansi reset)"
    print $"  • (ansi green)cx svc:status(ansi reset)"
    print "      Show running status and health of Pitchfork-backed daemons"
    print $"  • (ansi green)cx svc:up(ansi reset) [service]"
    print "      Start a specific daemon or all declared [daemons.*] in active overlays"
    print $"  • (ansi green)cx svc:down(ansi reset) [service]"
    print "      Stop a specific daemon or all running daemons"
    print $"  • (ansi green)cx svc:logs(ansi reset) [service] [--lines (-n) <n>] [--since <dur>] [--grep <pat>]"
    print "      Inspect daemon stdout/stderr logs\n"

    print $"(ansi yellow_bold)Examples:(ansi reset)"
    print "  cx svc:status"
    print "  cx svc:up"
    print "  cx svc:logs -n 100 --since 5min"
    print "  cx svc:down"
}
