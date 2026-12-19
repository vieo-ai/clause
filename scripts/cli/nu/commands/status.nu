# ==============================================================================
# ClauseOS Unified System & Supply Chain Health Matrix (`cx status`)
# ==============================================================================

def check_port [port: int] {
    try {
        http get --max-time 500ms $"http://127.0.0.1:($port)" | ignore
        "ONLINE"
    } catch { |err|
        let msg = ($err.msg? | default "")
        if ($msg | str contains "401") or ($msg | str contains "404") or ($msg | str contains "405") {
            "ONLINE"
        } else {
            "OFFLINE"
        }
    }
}

export def main [] {
    let manifest_path = ($env.CLAUSE_PROJECT_ROOT | path join ".clause.toml")
    let manifest = (open $manifest_path)
    let proj = $manifest.project
    let mise_env = ($env.MISE_ENV? | default "unset")

    print $"======================================================================"
    print $"🐾 ($proj.name) v($proj.version) [($proj.edition) / ($proj.channel)]"
    print $"   Root : ($env.CLAUSE_PROJECT_ROOT)"
    print $"   Home : ($env.CLAUSE_HOME) \(MISE_ENV=($mise_env)\)"
    print $"======================================================================"

    let tools = [
        { name: "mise",       bin: "mise" }
        { name: "nu",         bin: "nu" }
        { name: "pitchfork",  bin: "pitchfork" }
        { name: "uv",         bin: "uv" }
        { name: "lemonade",   bin: "lemonade" }
        { name: "fastflowlm", bin: "flm" }
        { name: "inferssd",   bin: "inferssd" }
        { name: "unsloth",    bin: "unsloth" }
        { name: "comfyui",    bin: "comfyui" }
        { name: "open-webui", bin: "open-webui" }
        { name: "n8n",        bin: "n8n" }
        { name: "coder",      bin: "coder" }
        { name: "qdrant",     bin: "qdrant" }
        { name: "kepler",     bin: "kepler" }
        { name: "gitkraken",  bin: "gitkraken" }
        { name: "gk-cli",     bin: "gk" }
        { name: "opencode",   bin: "opencode" }
        { name: "vscode",     bin: "code" }
        { name: "apm",        bin: "apm" }
    ]

    print "\n[1] Hermetic Toolchain Inventory:"
    let tool_rows = ($tools | each { |t|
        let found = (which $t.bin)
        let installed = ($found | is-not-empty)
        let path_str = if $installed { ($found | first | get path) } else { "missing" }
        let confined = if $installed { ($path_str | str starts-with $env.CLAUSE_HOME) } else { false }
        {
            tool: $t.name
            status: (if $installed { "✓ INSTALLED" } else { "✗ MISSING" })
            confined: (if $confined { "✓ .home" } else { "⚠ external" })
            path: $path_str
        }
    })
    print ($tool_rows | table -e)

    print "\n[2] Local Sovereign Service Endpoints:"
    let services = [
        { service: "Lemonade LLM API",   port: 13305, url: "http://127.0.0.1:13305/v1" }
        { service: "InferSSD Engine",    port: 13306, url: "http://127.0.0.1:13306/v1" }
        { service: "n8n Automation",     port: 5678,  url: "http://127.0.0.1:5678" }
        { service: "Open WebUI",         port: 8080,  url: "http://127.0.0.1:8080" }
        { service: "Coder Workspaces",   port: 7080,  url: "http://127.0.0.1:7080" }
        { service: "Qdrant Vector DB",   port: 6333,  url: "http://127.0.0.1:6333" }
    ]
    let svc_rows = ($services | each { |s|
        {
            service: $s.service
            endpoint: $s.url
            state: (check_port $s.port)
        }
    })
    print ($svc_rows | table -e)

    print "\n[3] Mise Daemon Supervisor:"
    try {
        ^mise daemons status
    } catch {
        print "   (mise daemons unavailable — verify mise >= 2026.12.x and experimental = true)"
    }
}