# ==============================================================================
# ClauseOS Unified System & Supply Chain Health Matrix (`cx status`)
# Strict mode: zero false positives — only verified 200 OK reports ONLINE.
# ==============================================================================

def check_url [url: string, --expect-status: int = 200] {
    try {
        let resp = (http get --full --allow-errors --max-time 500ms $url)
        let code = ($resp.status | into int)
        if $code == $expect_status {
            "ONLINE"
        } else {
            $"FAIL \(HTTP ($code)\)"
        }
    } catch { |err|
        let msg = ($err.msg? | default "" | str lowercase)
        if ($msg | str contains "timed out") or ($msg | str contains "timeout") {
            "TIMEOUT"
        } else {
            "OFFLINE"
        }
    }
}

def check_beam_node [node_name: string] {
    if (which epmd | is-empty) {
        return "NO_EPMD"
    }
    try {
        let out = (^epmd -names | complete)
        if $out.exit_code != 0 {
            return "EPMD_ERR"
        }
        let pattern = $"^name\\s+($node_name)\\s+at\\s+port\\s+\\d+$"
        let matched = ($out.stdout | lines | any { |line| ($line | str trim) =~ $pattern })
        if $matched { "ONLINE" } else { "OFFLINE" }
    } catch {
        "OFFLINE"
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
        # --- Core Substrate & Runtimes ---
        { group: "core",   name: "mise",       bin: "mise" }
        { group: "core",   name: "nu",         bin: "nu" }
        { group: "core",   name: "pitchfork",  bin: "pitchfork" }
        { group: "core",   name: "uv",         bin: "uv" }
        { group: "sdk",    name: "erlang",     bin: "erl" }
        { group: "sdk",    name: "elixir",     bin: "elixir" }
        { group: "sdk",    name: "gleam",      bin: "gleam" }
        { group: "sdk",    name: "epmd",       bin: "epmd" }
        # --- AI, Media & Agents ---
        { group: "agents", name: "lemonade",   bin: "lemonade" }
        { group: "agents", name: "fastflowlm", bin: "flm" }
        { group: "agents", name: "inferssd",   bin: "inferssd" }
        { group: "agents", name: "unsloth",    bin: "unsloth" }
        { group: "agents", name: "comfyui",    bin: "comfyui" }
        { group: "agents", name: "open-webui", bin: "open-webui" }
        { group: "agents", name: "n8n",        bin: "n8n" }
        { group: "agents", name: "qdrant",     bin: "qdrant" }
        { group: "agents", name: "opencode",   bin: "opencode" }
        { group: "agents", name: "apm",        bin: "apm" }
        # --- ADE & Dev ---
        { group: "ade",    name: "coder",      bin: "coder" }
        { group: "ade",    name: "kepler",     bin: "kepler" }
        { group: "ade",    name: "gitkraken",  bin: "gitkraken" }
        { group: "ade",    name: "gk-cli",     bin: "gk" }
        { group: "ade",    name: "vscode",     bin: "code" }
        # --- Cloud & Network ---
        { group: "cloud",  name: "consul",     bin: "consul" }
        { group: "cloud",  name: "vault",      bin: "vault" }
        { group: "cloud",  name: "nomad",      bin: "nomad" }
        { group: "cloud",  name: "boundary",   bin: "boundary" }
        { group: "cloud",  name: "pulumi",     bin: "pulumi" }
        { group: "net",    name: "caddy",      bin: "caddy" }
        { group: "net",    name: "coredns",    bin: "coredns" }
        { group: "net",    name: "nats",       bin: "nats-server" }
        { group: "net",    name: "prometheus", bin: "prometheus" }
    ]

    print "\n[1] Hermetic Toolchain Inventory:"
    let tool_rows = ($tools | each { |t|
        let found = (which $t.bin)
        let installed = ($found | is-not-empty)
        let path_str = if $installed { ($found | first | get path) } else { "missing" }
        let confined = if $installed { ($path_str | str starts-with $env.CLAUSE_HOME) } else { false }
        {
            group: $t.group
            tool: $t.name
            status: (if $installed { "✓ INSTALLED" } else { "✗ MISSING" })
            confined: (if $confined { "✓ .home" } else { "⚠ external" })
            path: $path_str
        }
    })
    print ($tool_rows | table -e)

    print "\n[2] Local Sovereign Service Endpoints:"
    let services = [
        # --- AI, Media & Automation ---
        { group: "agents", service: "Lemonade LLM API",   url: "http://127.0.0.1:13305/v1/models" }
        { group: "agents", service: "InferSSD Engine",    url: "http://127.0.0.1:13306/v1/models" }
        { group: "agents", service: "FastFlowLM NPU API", url: "http://127.0.0.1:13307/v1/models" }
        { group: "agents", service: "ComfyUI API",        url: "http://127.0.0.1:8188/system_stats" }
        { group: "agents", service: "Unsloth Studio",     url: "http://127.0.0.1:8888/health" }
        { group: "agents", service: "Open WebUI",         url: "http://127.0.0.1:8080/health" }
        { group: "agents", service: "n8n Automation",     url: "http://127.0.0.1:5678/healthz" }
        { group: "agents", service: "Qdrant Vector DB",   url: "http://127.0.0.1:6333/readyz" }
        # --- ADE ---
        { group: "ade",    service: "Coder Workspaces",   url: "http://127.0.0.1:7080/api/v2/buildinfo" }
        # --- Cloud Control Plane (HashiStack) ---
        { group: "cloud",  service: "Consul Mesh",        url: "http://127.0.0.1:8500/v1/status/leader" }
        { group: "cloud",  service: "Vault Secrets",      url: "http://127.0.0.1:8200/v1/sys/health" }
        { group: "cloud",  service: "Nomad Scheduler",    url: "http://127.0.0.1:4646/v1/status/leader" }
        { group: "cloud",  service: "Boundary Ingress",   url: "http://127.0.0.1:9200/v1/auth-methods" }
        # --- Edge Proxy, Pub/Sub & Observability ---
        { group: "net",    service: "Caddy Admin API",    url: "http://127.0.0.1:2019/config/" }
        { group: "net",    service: "NATS JetStream",     url: "http://127.0.0.1:8222/healthz" }
        { group: "net",    service: "Prometheus TSDB",    url: "http://127.0.0.1:9090/-/ready" }
    ]

    let http_rows = ($services | each { |s|
        {
            group: $s.group
            service: $s.service
            endpoint: $s.url
            state: (check_url $s.url)
        }
    })

    let beam_row = [{
        group: "kernel"
        service: "BEAM (clause_core)"
        endpoint: "epmd://127.0.0.1 (10000-10100)"
        state: (check_beam_node "clause_core")
    }]

    print (($beam_row | append $http_rows) | table -e)

    print "\n[3] Mise Daemon Supervisor:"
    try {
        ^mise daemons status
    } catch {
        print "   (mise daemons unavailable — verify mise >= 2026.12.x and experimental = true)"
    }
}