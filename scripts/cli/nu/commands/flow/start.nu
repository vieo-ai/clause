# ==============================================================================
# ClauseOS Workflow Automation Engine (`cx flow:start`)
# ==============================================================================

export def main [
    --port (-p): int = 5678
    --host: string = "127.0.0.1"
] {
    if (which n8n | is-empty) {
        error make { msg: "n8n is not installed. Run `mise install` with MISE_ENV='paths,ai,cloud'." }
    }

    let data_root = ($env.CLAUSE_DATA_DIR? | default ($env.LOCALAPPDATA? | default ($env.XDG_DATA_HOME? | default ($env.CLAUSE_HOME | path join ".local" "share"))))
    let user_folder = ($env.N8N_USER_FOLDER? | default ($data_root | path join "n8n"))
    mkdir $user_folder

    print $"⚡ [ClauseOS Flow] Launching n8n at http://($host):($port)"
    print $"   N8N_USER_FOLDER: ($user_folder)"

    with-env {
        N8N_USER_FOLDER: $user_folder
        N8N_HOST: $host
        N8N_PORT: ($port | into string)
        N8N_DIAGNOSTICS_ENABLED: "false"
        N8N_VERSION_NOTIFICATIONS_ENABLED: "false"
        N8N_HIRING_BANNER_ENABLED: "false"
    } {
        ^n8n start
    }
}