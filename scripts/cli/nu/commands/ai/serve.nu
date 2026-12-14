# ==============================================================================
# ClauseOS Local Inference Engine Orchestrator (`cx ai:serve`)
# ==============================================================================

export def main [
    --engine (-e): string = "all"   # "lemonade" | "inferssd" | "all"
    --port-llm: int = 13305
    --port-embed: int = 13306
] {
    let hf_hub = ($env.HF_HOME? | default ($env.CLAUSE_CACHE_DIR | path join "huggingface"))
    print $"🧠 [ClauseOS AI] Unified Model Hub: ($hf_hub)"

    if ($engine == "lemonade" or $engine == "all") {
        if (which lemonade-server | is-not-empty) {
            print $"   -> Starting Lemonade Server on http://127.0.0.1:($port_llm)/v1 ..."
            ^lemonade-server serve --port $port_llm --host 127.0.0.1
        } else if (which lemonade | is-not-empty) {
            print $"   -> Starting Lemonade on http://127.0.0.1:($port_llm)/v1 ..."
            ^lemonade serve --port $port_llm
        } else {
            print "   ⚠ lemonade binary not found in active PATH (check MISE_ENV includes 'ai')."
        }
    }

    if ($engine == "inferssd" or $engine == "all") {
        if (which inferssd | is-not-empty) {
            print $"   -> Starting InferSSD on http://127.0.0.1:($port_embed)/v1 ..."
            ^inferssd serve --port $port_embed --host 127.0.0.1
        } else {
            print "   ⚠ inferssd binary not found in active PATH."
        }
    }
}