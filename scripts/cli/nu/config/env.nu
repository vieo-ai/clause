# scripts/cli/nu/config/env.nu - ClauseOS Canonical Nushell Environment
# Consumes canonical CLAUSE_*, HOME, USERPROFILE, LOCALAPPDATA/APPDATA, and XDG_*
# variables compiled from config/env/*.toml by cx.ps1 / cx.sh, with deterministic
# standalone fallbacks if invoked directly outside Stage 0.

# ==============================================================================
# 1. RESOLVE PROJECT ROOT & HERMETIC BASE ANCHORS
# ==============================================================================
let project_root = if ("CLAUSE_PROJECT_ROOT" in $env) and ($env.CLAUSE_PROJECT_ROOT | is-not-empty) {
    $env.CLAUSE_PROJECT_ROOT
} else {
    $env.FILE_PWD | path join ".." ".." ".." ".." | path expand
}

let is_windows  = (($nu.os-info.name | str lowercase) == "windows")
let clause_home = ($env.CLAUSE_HOME? | default ($project_root | path join ".home"))

$env.CLAUSE_PROJECT_ROOT = $project_root
$env.CLAUSE_HOME         = $clause_home
$env.HOME                = $clause_home
$env.USERPROFILE         = $clause_home

# ==============================================================================
# 2. PLATFORM DIRECTORY ANCHORS (TOML-COMPILED WITH STANDALONE FALLBACKS)
# ==============================================================================
if $is_windows {
    hide-env -i [
        "XDG_CONFIG_HOME"
        "XDG_DATA_HOME"
        "XDG_STATE_HOME"
        "XDG_CACHE_HOME"
    ]

    let data_dir   = ($env.CLAUSE_DATA_DIR?   | default ($env.LOCALAPPDATA? | default ($clause_home | path join "AppData" "Local")))
    let cache_dir  = ($env.CLAUSE_CACHE_DIR?  | default ($data_dir | path join "cache"))
    let state_dir  = ($env.CLAUSE_STATE_DIR?  | default ($data_dir | path join "state"))
    let config_dir = ($env.CLAUSE_CONFIG_DIR? | default ($data_dir | path join "config"))
    let temp_dir   = ($env.CLAUSE_TEMP_DIR?   | default ($data_dir | path join "Temp"))
    let roaming    = ($env.APPDATA?           | default ($clause_home | path join "AppData" "Roaming"))

    $env.LOCALAPPDATA      = $data_dir
    $env.APPDATA           = $roaming
    $env.CLAUSE_DATA_DIR   = $data_dir
    $env.CLAUSE_CACHE_DIR  = $cache_dir
    $env.CLAUSE_STATE_DIR  = $state_dir
    $env.CLAUSE_CONFIG_DIR = $config_dir
    $env.CLAUSE_TEMP_DIR   = $temp_dir

    $env.CLAUSE_BIN_DIR  = ($env.CLAUSE_BIN_DIR?  | default ($data_dir | path join "Programs" "bin"))
    $env.CLAUSE_APPS_DIR = ($env.CLAUSE_APPS_DIR? | default ($data_dir | path join "Programs" "apps"))
    $env.CLAUSE_LOGS_DIR = ($env.CLAUSE_LOGS_DIR? | default ($data_dir | path join "Programs" "logs"))

    $env.TEMP = ($env.TEMP? | default $temp_dir)
    $env.TMP  = ($env.TMP?  | default $temp_dir)

    if ($env.HOMEDRIVE? | is-empty) or ($env.HOMEPATH? | is-empty) {
        let home_drive = ($clause_home | parse -r '^(?P<drive>[A-Za-z]:)(?P<path>\\.*)$')
        if ($home_drive | is-not-empty) {
            $env.HOMEDRIVE = $home_drive.0.drive
            $env.HOMEPATH  = $home_drive.0.path
        }
    }
} else {
    let data_dir   = ($env.CLAUSE_DATA_DIR?   | default ($env.XDG_DATA_HOME?   | default ($clause_home | path join ".local" "share")))
    let cache_dir  = ($env.CLAUSE_CACHE_DIR?  | default ($env.XDG_CACHE_HOME?  | default ($clause_home | path join ".cache")))
    let state_dir  = ($env.CLAUSE_STATE_DIR?  | default ($env.XDG_STATE_HOME?  | default ($clause_home | path join ".local" "state")))
    let config_dir = ($env.CLAUSE_CONFIG_DIR? | default ($env.XDG_CONFIG_HOME? | default ($clause_home | path join ".config")))
    let temp_dir   = ($env.CLAUSE_TEMP_DIR?   | default ($cache_dir | path join "tmp_bootstrap"))

    $env.XDG_DATA_HOME     = $data_dir
    $env.XDG_CACHE_HOME    = $cache_dir
    $env.XDG_STATE_HOME    = $state_dir
    $env.XDG_CONFIG_HOME   = $config_dir
    $env.CLAUSE_DATA_DIR   = $data_dir
    $env.CLAUSE_CACHE_DIR  = $cache_dir
    $env.CLAUSE_STATE_DIR  = $state_dir
    $env.CLAUSE_CONFIG_DIR = $config_dir
    $env.CLAUSE_TEMP_DIR   = $temp_dir

    $env.CLAUSE_BIN_DIR  = ($env.CLAUSE_BIN_DIR?  | default ($clause_home | path join ".local" "bin"))
    $env.CLAUSE_APPS_DIR = ($env.CLAUSE_APPS_DIR? | default ($clause_home | path join ".local" "apps"))
    $env.CLAUSE_LOGS_DIR = ($env.CLAUSE_LOGS_DIR? | default ($clause_home | path join ".local" "logs"))
}

# ==============================================================================
# 3. TOOLCHAIN & IDENTITY ANCHORS
# ==============================================================================
let mise_data = ($env.MISE_DATA_DIR? | default ($env.CLAUSE_DATA_DIR | path join "mise"))
$env.MISE_DATA_DIR     = $mise_data
$env.MISE_CACHE_DIR    = ($env.MISE_CACHE_DIR?    | default ($env.CLAUSE_CACHE_DIR | path join "mise"))
$env.MISE_STATE_DIR    = ($env.MISE_STATE_DIR?    | default ($env.CLAUSE_STATE_DIR | path join "mise"))
$env.MISE_CONFIG_DIR   = ($env.MISE_CONFIG_DIR?   | default ($env.CLAUSE_CONFIG_DIR | path join "mise"))
$env.MISE_LOG_FILE     = ($env.MISE_LOG_FILE?     | default ($env.CLAUSE_LOGS_DIR | path join "mise.log"))
$env.MISE_SHIMS_DIR    = ($env.MISE_SHIMS_DIR?    | default ($mise_data | path join "shims"))
$env.MISE_INSTALLS_DIR = ($env.MISE_INSTALLS_DIR? | default ($mise_data | path join "installs"))

$env.GIT_CONFIG_GLOBAL = ($env.GIT_CONFIG_GLOBAL? | default ($clause_home | path join ".gitconfig"))
$env.NU_CONFIG_DIR     = ($env.NU_CONFIG_DIR?     | default ($project_root | path join "scripts" "cli" "nu" "config"))
$env.PULUMI_HOME       = ($env.PULUMI_HOME?       | default ($clause_home | path join ".pulumi"))
$env.GH_CONFIG_DIR     = ($env.GH_CONFIG_DIR?     | default ($env.CLAUSE_CONFIG_DIR | path join "gh"))

# ==============================================================================
# 4. DIRECTORY INVARIANTS & HERMETIC SSH CONTAINMENT
# ==============================================================================
let ssh_dir = ($env.CLAUSE_SSH_DIR? | default ($clause_home | path join ".ssh"))
$env.CLAUSE_SSH_DIR = $ssh_dir

for dir in [$env.CLAUSE_CACHE_DIR $env.CLAUSE_BIN_DIR $ssh_dir] {
    if not ($dir | path exists) { mkdir $dir }
}

let ssh_config  = ($env.CLAUSE_SSH_CONFIG?      | default ($ssh_dir | path join "config"))
let known_hosts = ($env.CLAUSE_SSH_KNOWN_HOSTS? | default ($ssh_dir | path join "known_hosts"))
let id_ed25519  = ($env.CLAUSE_SSH_KEY_ED25519? | default ($ssh_dir | path join "id_ed25519"))
let id_rsa      = ($env.CLAUSE_SSH_KEY_RSA?     | default ($ssh_dir | path join "id_rsa"))

# Format paths with forward slashes for cross-platform OpenSSH compatibility
let ssh_config_str  = ($ssh_config | str replace -a '\' '/')
let known_hosts_str = ($known_hosts | str replace -a '\' '/')
let id_ed_str       = ($id_ed25519 | str replace -a '\' '/')
let id_rsa_str      = ($id_rsa | str replace -a '\' '/')

if ($ssh_config | path exists) {
    $env.GIT_SSH_COMMAND = $"ssh -F '($ssh_config_str)' -o UserKnownHostsFile='($known_hosts_str)'"
} else {
    $env.GIT_SSH_COMMAND = $"ssh -i '($id_ed_str)' -i '($id_rsa_str)' -o UserKnownHostsFile='($known_hosts_str)'"
}

# Standalone SSH routing proxy for interactive commands in Nushell
def --env --wrapped ssh [...args: string] {
    let cfg = ($env.CLAUSE_SSH_CONFIG? | default ($env.CLAUSE_HOME | path join ".ssh" "config") | str replace -a '\' '/')
    if ($cfg | path exists) {
        ^ssh -F $cfg ...$args
    } else {
        ^ssh ...$args
    }
}

# ==============================================================================
# 5. PATH INJECTION (STAGE 0 BINARIES ALWAYS FIRST)
# ==============================================================================
let bin_dir = ($env.CLAUSE_BIN_DIR | path expand)

let raw_paths = if ($env.PATH | describe | str starts-with "list") {
    $env.PATH
} else {
    $env.PATH | split row (char esep)
}

# Split only on the host OS path separator (splitting on ':' on Windows corrupts C:\... drive paths)
let current_paths = ($raw_paths
    | each { |p|
        if $is_windows {
            $p | split row ";"
        } else {
            $p | split row ":"
        }
    }
    | flatten
    | where { |p| ($p | str trim) != "" }
)

$env.PATH = (
    $current_paths
    | where { |p|
        if ($p | path exists) { ($p | path expand) != $bin_dir } else { $p != $bin_dir }
    }
    | prepend $bin_dir
)

# ==============================================================================
# 6. DYNAMIC MISE ACTIVATION OVERLAY GENERATION (STANDALONE FALLBACK)
# ==============================================================================
let mise_path = ($env.CLAUSE_MISE_NU? | default ($env.NU_CONFIG_DIR | path join "mise.nu"))
if (which mise | is-not-empty) and ((($env.CLAUSE_STATUS? | default "") != "online") or (not ($mise_path | path exists))) {
    with-env { MISE_DISABLE_TOOLS: "1" } { ^mise activate nu | save $mise_path --force }
}
