# `scripts` — System Command Routers & Nushell Modules

> **Subsystem Role:** OS Command Processing & Automation Subsystem

The `scripts` directory contains the executable command routers and Nushell modules that power the `clause` CLI interface.

---

## Directory Function

* **Command Routing:** Defines structured Nushell commands (e.g., `cx pkg:add`, `cx plugin pull`, `cx test`) as clean, typed function modules.
* **Bootstrap Installers:** Provisions `pwsh`, `nu`, `mise`, sterilized `scoop`, confined `brew`, and `wsl` strictly inside `.home/`.

---

## Structure

```text
scripts/
└── cli/
    ├── nu/
    │   ├── commands/       # Subcommands (pkg/, banner.nu, boot_check.nu, bundle.nu, plugin.nu, test.nu)
    │   ├── config/         # Nushell config.nu & env.nu
    │   ├── core/           # boot.nu & toml_pin.nu
    │   └── mod.nu          # Root command router
    ├── posix/installers/   # POSIX Stage 0/1 installers (installer_*.sh)
    └── pwsh/installers/    # Windows Stage 0/1 installers (installer_*.ps1)
```
