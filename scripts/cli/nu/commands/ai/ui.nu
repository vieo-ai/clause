# ==============================================================================
# ClauseOS Sovereign WebUI Launcher (`cx ai:ui`)
# ==============================================================================

export def main [
    --port (-p): int = 8080
    --host: string = "127.0.0.1"
] {
    if (which open-webui | is-empty) {
        error make { msg: "open-webui is not installed. Run `mise install` with MISE_ENV='paths,ai,cloud'." }
    }

    let data_root = ($env.CLAUSE_DATA_DIR? | default ($env.LOCALAPPDATA? | default ($env.XDG_DATA_HOME? | default ($env.CLAUSE_HOME | path join ".local" "share"))))
    let data_dir = ($env.DATA_DIR? | default ($data_root | path join "open-webui"))
    mkdir $data_dir

    print $"🌐 [ClauseOS WebUI] Launching Open WebUI at http://($host):($port)"
    print $"   DATA_DIR: ($data_dir)"
    print $"   Backends: ($env.OPENAI_API_BASE_URLS? | default 'http://127.0.0.1:13305/v1;http://127.0.0.1:13306/v1')"

    with-env {
        DATA_DIR: $data_dir
        ENABLE_OLLAMA_API: "false"
        ANONYMIZED_TELEMETRY: "false"
        SCARF_NO_ANALYTICS: "true"
    } {
        ^open-webui serve --host $host --port $port
    }
}