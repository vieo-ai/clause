# scripts/cli/nu/commands/pkg/mise.nu
# Hijacked Mise CLI (`cx pkg:mise`)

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

def --wrapped main [...args: string] {
    # Parse optional --env / -e flag safely even when $args is empty
    mut target_env = ""
    mut clean_args = []
    mut skip = false
    if ($args | is-not-empty) {
        for i in 0..(($args | length) - 1) {
            if $skip { $skip = false; continue }
            let a = ($args | get $i)
            if (($a == "--env") or ($a == "-e")) and (($i + 1) < ($args | length)) {
                $target_env = ($args | get ($i + 1))
                $skip = true
            } else {
                $clean_args = ($clean_args | append $a)
            }
        }
    }

    let cmd = ($clean_args | first | default "" | str lowercase)
    if ($cmd in ["install", "use", "uninstall", "rm"]) and ($clean_args | any {|a| ($a == "--global") or ($a =~ '^-[^-]*g') }) {
        error make { msg: "[ClauseOS] Global Mise flags (-g / --global) are forbidden." }
    }

    let is_win = (($nu.os-info.name | str lowercase) == "windows")
    let mise_name = if $is_win { "mise.exe" } else { "mise" }
    let mise_bin = ($env.CLAUSE_BIN_DIR | path join $mise_name)

    if not ($mise_bin | path exists) {
        error make { msg: $"[ClauseOS] Hermetic Mise not found at ($mise_bin)." }
    }

    ^$mise_bin ...$clean_args

    # On `install` or `use`, pin resolved tool version into .mise.<env>.toml [tools]
    if ($cmd in ["install", "use"]) {
        let pkg_args = ($clean_args | skip 1 | where {|a| not ($a | str starts-with "-") })
        for raw_pkg in $pkg_args {
            let tool_spec = ($raw_pkg | split row "@" | get 0)
            let resolved_ver = (resolve-mise-version $mise_bin $tool_spec)
            if ($resolved_ver | is-not-empty) {
                pin-mise-tool $tool_spec $resolved_ver $target_env
            }
        }
        ^$mise_bin reshim
    }
}
