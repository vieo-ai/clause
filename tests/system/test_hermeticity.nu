# tests/system/test_hermeticity.nu
use std assert

export def main [] {
    print "  [+] Testing Hermeticity & State Isolation..."

    let project_root = ($env.CLAUSE_PROJECT_ROOT? | default $env.PWD)
    let clause_home = ($env.CLAUSE_HOME? | default ($project_root | path join ".home") | path expand)
    let is_windows = (($nu.os-info.name | str lowercase) == "windows")

    # 1. Assert HOME and USERPROFILE confinement
    let current_home = ($env.HOME? | default "" | path expand)
    let current_userprofile = ($env.USERPROFILE? | default "" | path expand)
    assert ($current_home == $clause_home) $"[Hermeticity Failure] HOME not confined! Expected ($clause_home), got ($current_home)"
    assert ($current_userprofile == $clause_home) $"[Hermeticity Failure] USERPROFILE not confined! Expected ($clause_home), got ($current_userprofile)"

    # 2. Assert hermetic binary directory exists in PATH
    let default_bin = if $is_windows {
        $clause_home | path join "AppData" "Local" "Programs" "bin"
    } else {
        $clause_home | path join ".local" "bin"
    }

    # Ensure the directory actually exists so symlinks resolve identically
    let target_bin = ($env.CLAUSE_BIN_DIR? | default $default_bin)
    if not ($target_bin | path exists) {
        mkdir $target_bin
    }
    let local_bin = ($target_bin | path expand)

    # Normalize $env.PATH: defensively handle lists, strings, and cross-shell delimiter bleeding (; vs :)
    let raw_entries = if ($env.PATH | describe | str starts-with "list") {
        $env.PATH
    } else {
        $env.PATH | split row (char esep)
    }

    let expanded_path = ($raw_entries 
        | each { |entry| $entry | split row ";" }
        | flatten
        | each { |entry| $entry | split row ":" }
        | flatten
        | where { |entry| ($entry | str trim) != "" }
        | each { |p| if ($p | path exists) { $p | path expand } else { $p } }
    )
    
    let path_contains_bin = ($expanded_path | any { |p| $p == $local_bin })
    
    assert $path_contains_bin $"[Hermeticity Failure] Hermetic binary directory ($local_bin) not found in PATH:\n($expanded_path | to yaml)"
    

    # 3. Assert platform application data isolation
    if $is_windows {
        let expected_appdata = ($clause_home | path join "AppData" "Roaming" | path expand)
        let expected_localappdata = ($clause_home | path join "AppData" "Local" | path expand)
        let current_appdata = ($env.APPDATA? | default "" | path expand)
        let current_localappdata = ($env.LOCALAPPDATA? | default "" | path expand)

        assert ($current_appdata == $expected_appdata) $"[Hermeticity Failure] APPDATA not confined! Expected ($expected_appdata), got ($current_appdata)"
        assert ($current_localappdata == $expected_localappdata) $"[Hermeticity Failure] LOCALAPPDATA not confined! Expected ($expected_localappdata), got ($current_localappdata)"
    } else {
        let expected_config = ($clause_home | path join ".config" | path expand)
        let expected_data = ($clause_home | path join ".local" "share" | path expand)
        let current_config = ($env.XDG_CONFIG_HOME? | default "" | path expand)
        let current_data = ($env.XDG_DATA_HOME? | default "" | path expand)

        assert ($current_config == $expected_config) $"[Hermeticity Failure] XDG_CONFIG_HOME not confined! Expected ($expected_config), got ($current_config)"
        assert ($current_data == $expected_data) $"[Hermeticity Failure] XDG_DATA_HOME not confined! Expected ($expected_data), got ($current_data)"
    }

    # 4. Assert Mise Nushell Overlay exists
    let nu_config_dir = ($env.NU_CONFIG_DIR? | default ($project_root | path join "scripts" "cli" "nu" "config"))
    let mise_nu = ($nu_config_dir | path join "mise.nu")
    assert ($mise_nu | path exists) $"[Hermeticity Failure] Mise overlay file 'mise.nu' missing in ($nu_config_dir)"

    # 5. Assert Bootstrap Log File exists and is non-empty
    let default_logs = if $is_windows {
        $clause_home | path join "AppData" "Local" "Programs" "logs"
    } else {
        $clause_home | path join ".local" "logs"
    }
    let log_dir = ($env.CLAUSE_LOGS_DIR? | default $default_logs)
    let log_file = ($log_dir | path join "bootstrap.log")
    assert ($log_file | path exists) $"[Hermeticity Failure] Bootstrap log file missing at ($log_file)"
    assert (($log_file | open | str length) > 0) $"[Hermeticity Failure] Bootstrap log file at ($log_file) is empty"

    # 6. Assert Identity, Git & SSH Confinement (10-identity.toml)
    let expected_gitconfig = ($clause_home | path join ".gitconfig" | path expand)
    let current_gitconfig = ($env.GIT_CONFIG_GLOBAL? | default "" | path expand)
    assert ($current_gitconfig == $expected_gitconfig) $"[Hermeticity Failure] GIT_CONFIG_GLOBAL not confined! Expected ($expected_gitconfig), got ($current_gitconfig)"

    let expected_ssh_dir = ($clause_home | path join ".ssh" | path expand)
    let current_ssh_dir = ($env.CLAUSE_SSH_DIR? | default "" | path expand)
    assert ($current_ssh_dir == $expected_ssh_dir) $"[Hermeticity Failure] CLAUSE_SSH_DIR not confined! Expected ($expected_ssh_dir), got ($current_ssh_dir)"
    assert ($expected_ssh_dir | path exists) $"[Hermeticity Failure] Confined SSH directory missing at ($expected_ssh_dir)"

    let git_ssh_cmd = ($env.GIT_SSH_COMMAND? | default "")
    let ssh_dir_fwd = ($expected_ssh_dir | str replace -a '\' '/')
    assert ($git_ssh_cmd | is-not-empty) "[Hermeticity Failure] GIT_SSH_COMMAND is not set"
    assert ($git_ssh_cmd | str contains $ssh_dir_fwd) $"[Hermeticity Failure] GIT_SSH_COMMAND does not reference confined SSH dir ($ssh_dir_fwd): ($git_ssh_cmd)"

    # 7. Real Git Identity Isolation (12b B:1)
    let gitconfig_existed = ($expected_gitconfig | path exists)
    let gitconfig_backup = if $gitconfig_existed { open --raw $expected_gitconfig } else { "" }
    try {
        let probe_val = "clause-hermetic-git-probe"
        let set_res = (^git config --global clause.ciProbe $probe_val | complete)
        assert ($set_res.exit_code == 0) $"[Hermeticity Failure] git config --global write failed: ($set_res.stderr)"

        let origin_res = (^git config --global --show-origin --get clause.ciProbe | complete)
        assert ($origin_res.exit_code == 0) $"[Hermeticity Failure] git config --global --show-origin failed: ($origin_res.stderr)"
        let origin_line = ($origin_res.stdout | str trim)
        assert ($origin_line | str contains $probe_val) $"[Hermeticity Failure] git config --global did not return written value: ($origin_line)"

        let origin_path = ($origin_line | split row "\t" | first | str replace -r '^file:' '' | str trim --char '"')
        let origin_cmp = if $is_windows {
            ($origin_path | path expand | str lowercase | str replace -a '\' '/')
        } else {
            ($origin_path | path expand)
        }
        let expected_gc_cmp = if $is_windows {
            ($expected_gitconfig | str lowercase | str replace -a '\' '/')
        } else {
            $expected_gitconfig
        }
        assert ($origin_cmp == $expected_gc_cmp) $"[Hermeticity Failure] git config --global wrote to ($origin_cmp) instead of ($expected_gc_cmp)"
        assert ($expected_gitconfig | path exists) $"[Hermeticity Failure] Confined .gitconfig was not created at ($expected_gitconfig)"
    } catch { |err|
        if $gitconfig_existed {
            $gitconfig_backup | save -f $expected_gitconfig
        } else if ($expected_gitconfig | path exists) {
            rm -f $expected_gitconfig
        }
        error make { msg: $err.msg }
    }
    if $gitconfig_existed {
        $gitconfig_backup | save -f $expected_gitconfig
    } else if ($expected_gitconfig | path exists) {
        rm -f $expected_gitconfig
    }

    # 8. Real SSH / GIT_SSH_COMMAND Containment (12b B:2)
    let ssh_bin = (which ssh | get -o 0.path | default "")
    if ($ssh_bin | is-not-empty) {
        let ssh_config_path = ($expected_ssh_dir | path join "config")
        let ssh_cfg_existed = ($ssh_config_path | path exists)
        let ssh_cfg_backup = if $ssh_cfg_existed { open --raw $ssh_config_path } else { "" }
        let env_nu = ($nu_config_dir | path join "env.nu")
        let config_nu = ($nu_config_dir | path join "config.nu")
        assert ($env_nu | path exists) $"[Hermeticity Failure] env.nu missing at ($env_nu)"
        assert ($config_nu | path exists) $"[Hermeticity Failure] config.nu missing at ($config_nu)"

        try {
            let probe_cfg = "Host clause-hermetic-probe\n    HostName 127.0.0.1\n    User clause_probe_user\n    Port 2222\n"
            $probe_cfg | save -f $ssh_config_path

            let ssh_cfg_fwd = ($ssh_config_path | str replace -a '\' '/')
            let direct_ssh = (^$ssh_bin -F $ssh_cfg_fwd -G clause-hermetic-probe | complete)
            assert ($direct_ssh.exit_code == 0) $"[Hermeticity Failure] ssh -F -G failed: ($direct_ssh.stderr)"
            assert ($direct_ssh.stdout | str contains "user clause_probe_user") "[Hermeticity Failure] ssh -F did not read confined .home/.ssh/config user"
            assert ($direct_ssh.stdout | str contains "port 2222") "[Hermeticity Failure] ssh -F did not read confined .home/.ssh/config port"

            let nu_ssh = (^$nu.current-exe --env-config $env_nu --config $config_nu -c "ssh -G clause-hermetic-probe" | complete)
            assert ($nu_ssh.exit_code == 0) $"[Hermeticity Failure] Nushell ssh wrapper -G failed: ($nu_ssh.stderr)"
            assert ($nu_ssh.stdout | str contains "user clause_probe_user") $"[Hermeticity Failure] Nushell ssh wrapper did not route through .home/.ssh/config. Output:
($nu_ssh.stdout | lines | first 10 | str join (char nl))"
            assert ($nu_ssh.stdout | str contains "port 2222") "[Hermeticity Failure] Nushell ssh wrapper port mismatch"
        } catch { |err|
            if $ssh_cfg_existed {
                $ssh_cfg_backup | save -f $ssh_config_path
            } else if ($ssh_config_path | path exists) {
                rm -f $ssh_config_path
            }
            error make { msg: $err.msg }
        }
        if $ssh_cfg_existed {
            $ssh_cfg_backup | save -f $ssh_config_path
        } else if ($ssh_config_path | path exists) {
            rm -f $ssh_config_path
        }
    } else {
        print "  [SKIP] OpenSSH client (ssh) not installed on host; skipping ssh -G containment probe."
    }

    # 9. Nushell `cd ~` Confinement (12b B:3)
    let env_nu = ($nu_config_dir | path join "env.nu")
    let config_nu = ($nu_config_dir | path join "config.nu")
    assert ($config_nu | path exists) $"[Hermeticity Failure] config.nu missing at ($config_nu)"

    let cd_tilde = (^$nu.current-exe --env-config $env_nu --config $config_nu -c "cd ~; pwd" | complete)
    assert ($cd_tilde.exit_code == 0) $"[Hermeticity Failure] Nushell cd ~ failed: ($cd_tilde.stderr)"
    let tilde_pwd = ($cd_tilde.stdout | lines | last | str trim | path expand)
    let home_cmp = if $is_windows { $clause_home | str lowercase | str replace -a '\' '/' } else { $clause_home }
    let tilde_cmp = if $is_windows { $tilde_pwd | str lowercase | str replace -a '\' '/' } else { $tilde_pwd }
    assert ($tilde_cmp == $home_cmp) $"[Hermeticity Failure] Nushell `cd ~` resolved to ($tilde_pwd) instead of ($clause_home)"

    let cd_sub = (^$nu.current-exe --env-config $env_nu --config $config_nu -c "cd ~/.ssh; pwd" | complete)
    assert ($cd_sub.exit_code == 0) $"[Hermeticity Failure] Nushell cd ~/.ssh failed: ($cd_sub.stderr)"
    let sub_pwd = ($cd_sub.stdout | lines | last | str trim | path expand)
    let ssh_cmp = if $is_windows { $expected_ssh_dir | str lowercase | str replace -a '\' '/' } else { $expected_ssh_dir }
    let sub_cmp = if $is_windows { $sub_pwd | str lowercase | str replace -a '\' '/' } else { $sub_pwd }
    assert ($sub_cmp == $ssh_cmp) $"[Hermeticity Failure] Nushell `cd ~/.ssh` resolved to ($sub_pwd) instead of ($expected_ssh_dir)"

    print "  [✓] Hermeticity & State Isolation Verified Successfully."
}
