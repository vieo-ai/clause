# scripts/cli/nu/commands/doctor.nu
# Startup & Substrate Diagnostics Engine for ClauseOS (`cx doctor`)

def main [] {
    let root = ($env.CLAUSE_PROJECT_ROOT? | default ($env.PWD))
    let cache_dir = ($env.CLAUSE_CACHE_DIR? | default ($env.CLAUSE_HOME? | default ($root | path join ".home") | path join ".cache"))

    print $"(ansi green)  DONE(ansi reset)  Welcome to the ClauseOS Workbench."
    print $"(ansi dark_gray)        Hermetic Root: ($root)(ansi reset)"
    print ""

    # Verify Tier 1 System Package Manager
    if (($nu.os-info.name | str lowercase) == "windows") {
        let scoop_shims = ($env.SCOOP_SHIMS? | default ($cache_dir | path join "toolchain" "scoop" "shims"))
        let scoop_ps1 = ($scoop_shims | path join "scoop.ps1")
        let scoop_cmd = ($scoop_shims | path join "scoop.cmd")
        if (($scoop_ps1 | path exists) or ($scoop_cmd | path exists) or (which scoop | is-not-empty)) {
            print $"(ansi cyan)  INFO(ansi reset)  Tier 1 Engine: Scoop is online."
        }
    } else {
        let brew_prefix = ($env.HOMEBREW_PREFIX? | default ($cache_dir | path join "toolchain" "brew"))
        let brew_bin = ($brew_prefix | path join "bin" "brew")
        if (($brew_bin | path exists) or (which brew | is-not-empty)) {
            print $"(ansi cyan)  INFO(ansi reset)  Tier 1 Engine: Homebrew is online."
        }
    }

    # Verify Tier 2 Workspace SDK Manager
    if (which mise | is-not-empty) {
        print $"(ansi cyan)  INFO(ansi reset)  Tier 2 Engine: Mise is online."
    }
}
