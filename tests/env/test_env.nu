#!/usr/bin/env nu
# tests/env/test_env.nu - Nushell Environment Contract Verification

let root = ($env.FILE_PWD | path join ".." ".." | path expand)
let expected_home = ($root | path join ".home")
let env_script = ($root | path join "scripts" "cli" "nu" "config" "env.nu")

let check_script = $"
    use std assert
    let expected_home = '($expected_home)'
    let is_windows = \(\($nu.os-info.name | str lowercase\) == 'windows'\)

    assert \(\$env.HOME == $expected_home\) 'Nushell HOME points to .home'
    assert \(\$env.USERPROFILE == $expected_home\) 'Nushell USERPROFILE points to .home'

    if $is_windows {
        assert \(\$env.LOCALAPPDATA == \($expected_home | path join 'AppData' 'Local'\)\) 'Windows LOCALAPPDATA location'
    } else {
        assert \(\$env.XDG_CONFIG_HOME == \($expected_home | path join '.config'\)\) 'POSIX XDG_CONFIG_HOME location'
    }

    let bin_dir = \($env.CLAUSE_BIN_DIR | path expand\)
    let first_path = \($env.PATH | first | path expand\)
    assert \($first_path == $bin_dir\) 'CLAUSE_BIN_DIR is prepended to PATH'
    print $'\(ansi green\) [PASS] All env.nu assertions passed\(ansi reset\)'
"

^$nu.current-exe -n --env-config $env_script -c $check_script
