# `scripts` — System Command Routers & Nushell Modules

> **Subsystem Role:** OS Command Processing & Automation Subsystem

The `scripts` directory contains the executable command routers and Nushell modules that power the `cx` / `clause` CLI interface.

---

## Directory Function

* **Command Routing:** Defines structured Nushell commands (e.g., `cx drv`, `cx svc:*`, `cx pkg:add`, `cx plugin pull`, `cx bundle`, `cx doctor`, `cx test`) as clean, typed function modules.
* **Bootstrap Installers:** Provisions `nu`, `mise`, sterilized `scoop`, and confined `brew` strictly inside `.home/`.

---

## Structure

```text
scripts/
└── cli/
    ├── nu/
    │   ├── commands/       # Subcommands (pkg/, svc/, banner.nu, bundle.nu, doctor.nu, drv.nu, plugin.nu, test.nu)
    │   ├── config/         # Nushell config.nu & env.nu
    │   ├── core/           # boot.nu & toml_pin.nu
    │   └── mod.nu          # Root command router
    ├── posix/installers/   # POSIX Stage 0/1 installers (installer_*.sh)
    └── pwsh/installers/    # Windows Stage 0/1 installers (installer_*.ps1)
```
