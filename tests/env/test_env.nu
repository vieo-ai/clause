#!/usr/bin/env nu
# tests/env/test_env.nu - Nushell Environment Contract Verification

let root = ($env.FILE_PWD | path join ".." ".." | path expand)
let expected_home = ($root | path join ".home")
let env_script = ($root | path join "scripts" "cli" "nu" "config" "env.nu")

let check_script = r#'
def assert_eq [actual: any, expected: any, msg: string] {
    if $actual != $expected {
        print $"(ansi red) [FAIL] ($msg)(ansi reset)"
        print $"        Expected: ($expected)"
        print $"        Actual:   ($actual)"
        exit 1
    }
    print $"(ansi green) [PASS] ($msg)(ansi reset)"
}

def assert_true [cond: bool, msg: string] {
    if not $cond {
        print $"(ansi red) [FAIL] ($msg)(ansi reset)"
        exit 1
    }
    print $"(ansi green) [PASS] ($msg)(ansi reset)"
}

let expected_root = $env.TEST_EXPECTED_ROOT
let expected_home = $env.TEST_EXPECTED_HOME
let is_windows = (($nu.os-info.name | str lowercase) == "windows")

assert_eq ($env.CLAUSE_PROJECT_ROOT | path expand) $expected_root "Project root matches"
assert_eq ($env.HOME | path expand) $expected_home "HOME confined to .home"
assert_eq ($env.USERPROFILE | path expand) $expected_home "USERPROFILE confined to .home"

if $is_windows {
    assert_eq ($env.LOCALAPPDATA | path expand) ($expected_home | path join "AppData" "Local") "Windows LOCALAPPDATA location"
    assert_eq ($env.APPDATA | path expand) ($expected_home | path join "AppData" "Roaming") "Windows APPDATA location"
    assert_true ($env.XDG_CONFIG_HOME? | is-empty) "Windows omits global XDG_CONFIG_HOME"
} else {
    assert_eq ($env.XDG_CONFIG_HOME | path expand) ($expected_home | path join ".config") "POSIX XDG_CONFIG_HOME set"
    assert_eq ($env.XDG_DATA_HOME | path expand) ($expected_home | path join ".local" "share") "POSIX XDG_DATA_HOME set"
}

let bin_dir = ($env.CLAUSE_BIN_DIR | path expand)
let first_path = ($env.PATH | first | path expand)
assert_eq $first_path $bin_dir "CLAUSE_BIN_DIR is first in PATH"
'#

with-env {
    TEST_EXPECTED_ROOT: $root
    TEST_EXPECTED_HOME: $expected_home
} {
    ^$nu.current-exe -n --env-config $env_script -c $check_script
}
