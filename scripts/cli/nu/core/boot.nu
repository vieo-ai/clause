# scripts/cli/nu/core/boot.nu
# Stage 1 Environment Setup & Command Router for ClauseOS

# Global CLI Router Function ('clause' / 'cx' command)
export def --env --wrapped clause [cmd: string = "", ...args: string] {
    let project_root = $env.CLAUSE_PROJECT_ROOT
    let mod_nu = ($project_root | path join "scripts" "cli" "nu" "mod.nu")
    let nu_bin = $nu.current-exe

    if ($cmd | is-empty) {
        ^$nu_bin $mod_nu
    } else {
        ^$nu_bin $mod_nu $cmd ...$args
    }
}

# Interactive Prompt Setup
$env.PROMPT_COMMAND = {||
    let relative_pwd = ($env.PWD | str replace $env.CLAUSE_PROJECT_ROOT ".")
    $"(ansi cyan)[ClauseOS](ansi reset) (ansi yellow)($relative_pwd)(ansi reset) > "
}

export alias cx = clause
