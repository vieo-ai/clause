# ==============================================================================
# ClauseOS Kepler Agentic Development Environment (`cx dev:kepler`)
# ==============================================================================

export def main [
    target_path?: string
] {
    if (which kepler | is-empty) {
        error make { msg: "kepler is not installed. Run `mise install` with MISE_ENV='paths,ai,cloud'." }
    }

    let workspace = ($target_path | default $env.CLAUSE_PROJECT_ROOT)
    print $"🛸 [ClauseOS ADE] Launching Kepler in ($workspace) \(CLAUSE_HOME=($env.CLAUSE_HOME)\)"
    ^kepler $workspace
}