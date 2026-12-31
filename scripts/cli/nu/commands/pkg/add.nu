# scripts/cli/nu/commands/pkg/add.nu
# Unified package installer: `cx pkg:add <mise|scoop|brew>:<pkg[@ver]> [--target (-e) <overlay>]`

use ../../core/toml_pin.nu [pin-mise-tool]

def resolve-mise-version [mise_bin: string, pkg_name: string] {
    let ls_res = (^$mise_bin ls --installed $pkg_name --json | complete)
    if $ls_res.exit_code == 0 and ($ls_res.stdout | str trim | is-not-empty) {
        let parsed = ($ls_res.stdout | from json)
        let desc = ($parsed | describe)
        let entries = if ($desc | str starts-with "record") {
            ($parsed | get -o $pkg_name | default [])
        } else if ($desc | str starts-with "list") or ($desc | str starts-with "table") {
            $parsed
        } else {
            []
        }
        if ($entries | is-not-empty) {
            let v = ($entries | last | get -o version | default "")
            if ($v | is-not-empty) { return $v }
        }
    }

    let cur_res = (^$mise_bin current $pkg_name | complete)
    if $cur_res.exit_code == 0 {
        let v = ($cur_res.stdout | str trim)
        if ($v | is-not-empty) { return $v }
    }

    ""
}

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
                resolve-mise-version $mise_bin $pkg_name
            }
            if ($ver | is-empty) {
                error make { msg: $"[ClauseOS] Installed '($pkg_name)' but could not resolve its version for TOML pinning." }
            }
            pin-mise-tool $pkg_name $ver $target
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
