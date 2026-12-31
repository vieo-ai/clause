# scripts/cli/nu/commands/pkg/add.nu
# Unified package installer: `cx pkg:add <mise|scoop|brew>:<pkg[@ver]> [--target (-e) <overlay>]`

use ../../core/toml_pin.nu [pin-mise-tool]

def main [
    spec: string,
    --target (-e): string = ""
] {
    let parsed = if ($spec | str contains ":") {
        let parts = ($spec | split row ":" -n 2)
        { backend: ($parts | get 0 | str lowercase), target: ($parts | get 1) }
    } else {
        { backend: "mise", target: $spec }
    }

    let is_win = (($nu.os-info.name | str lowercase) == "windows")
    let mise_bin = ($env.CLAUSE_BIN_DIR | path join (if $is_win { "mise.exe" } else { "mise" }))
    let mod_nu = ($env.CLAUSE_PROJECT_ROOT | path join "scripts" "cli" "nu" "mod.nu")
    let nu_bin = $nu.current-exe

    match $parsed.backend {
        "mise" => {
            ^$mise_bin install --yes $parsed.target
            let pkg_name = ($parsed.target | split row "@" | get 0)
            let raw_ver = if ($parsed.target | str contains "@") {
                ($parsed.target | split row "@" | get 1)
            } else {
                ""
            }
            let ver = if ($raw_ver | is-not-empty) {
                $raw_ver
            } else {
                let ls_out = (^$mise_bin ls --installed $pkg_name --json | from json | get -o $pkg_name | default [])
                if ($ls_out | is-not-empty) {
                    ($ls_out | last | get -o version | default "")
                } else {
                    (^$mise_bin current $pkg_name | str trim)
                }
            }
            if ($ver | is-not-empty) {
                pin-mise-tool $pkg_name $ver $target
            }
            ^$mise_bin reshim
        }
        "scoop" => {
            if ($target | is-not-empty) {
                ^$nu_bin $mod_nu pkg:scoop install $parsed.target --env $target
            } else {
                ^$nu_bin $mod_nu pkg:scoop install $parsed.target
            }
        }
        "brew" => {
            if ($target | is-not-empty) {
                ^$nu_bin $mod_nu pkg:brew install $parsed.target --env $target
            } else {
                ^$nu_bin $mod_nu pkg:brew install $parsed.target
            }
        }
        _ => {
            error make { msg: $"[ClauseOS] Unsupported package backend '($parsed.backend)'. Use mise:, scoop:, or brew:." }
        }
    }
}
