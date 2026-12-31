<p align="center">
  <img src="../resources/images/clause-workflow.jpg" alt="Clause OS Workflow" width="100%">
</p>
<div align="center">

# 🐾 Clause (`clause` / `cx`)

**Hermetic, Drop-In Bare-Metal Operating Substrate & Declarative Toolchain Kernel**

</div>

> **Starter Kernel (`v0.9.0-dev.7`)**
> This repository is the minimal **Clause Starter** substrate (`000-paths,990-env`). It provides the zero-leak `.home/` sandbox, modular `config/env/*.toml` environment compiler, Stage 0/1 cross-platform bootloaders, and `cx` driver/service/package/plugin control plane—without forcing any language runtime, AI stack, cloud orchestrator, or project layout on your workspace.

---

## 🧭 Overview

**Clause** (`cx`) is a bare-metal, self-contained userland environment kernel that runs directly on Windows NT, Linux, and macOS while confining all runtime state, binaries, caches, and identity files inside `CLAUSE_PROJECT_ROOT/.home/`.

By redirecting `$HOME`, `$USERPROFILE`, Windows `APPDATA`/`LOCALAPPDATA`, POSIX `XDG_*` directories, `.ssh/`, and `.gitconfig` into `.home/`, Clause eliminates host package pollution, global PATH drift, and configuration leaks. Deleting `.home/` returns the host machine to its exact prior state.

Unlike containers or virtual machines, Clause introduces **zero hypervisor overhead** and gives every tool you layer on top direct bare-metal access to host CPU, GPU, and filesystem performance.

---

## 🏛️ Core Architectural Pillars

### 1. 🛡️ Zero-Leak Bare-Metal Confinement (`.home/`)

- **Single Immutable State Root:** All binaries, shims, caches, package databases, and logs live inside `.home/`.
- **Preflight Host Hygiene Redlines:** `cx.ps1` and `cx.sh` refuse to boot if an unmanaged global `mise`, `scoop`, or `brew` installation—or an active parent Mise shell session—is detected on `PATH`.
- **Nested Session Guard:** Tracks `CLAUSE_STATUS="online"` across nested subshell invocations so child `cx` calls skip redundant host preflight checks.

### 2. ⚙️ Declarative TOML Environment Engine (`config/env/*.toml`)

- **Single Source of Truth:** Environment variables, platform anchors (`[anchors.windows]`, `[anchors.posix]`), and provisioned directories (`[provision]`) are declared in lexically ordered TOML modules (`00-core.toml` through `30-shell.toml`).
- **8-Pass Symbol Expansion:** Both `cx.ps1` and `cx.sh` compile `${VAR}` references iteratively before Mise or Nushell starts, normalizing path separators across Windows and POSIX hosts.

### 3. 🔌 Driver, Overlay & Service Supervisor (`cx drv` + `cx svc:*` + `pitchfork`)

- **Minimal Default Kernel:** Boots with `MISE_ENV="000-paths,990-env"` (`experimental = false`), providing path confinement and environment anchoring with zero heavy toolchains baked in.
- **Full Substrate Control (`cx drv`):** Exposes the hermetic Mise driver (`cx drv doctor`, `cx drv env`, `cx drv ls`, `cx drv plugins ls`, `cx drv tasks`, `cx drv daemons`, `cx drv bootstrap`, `cx drv exec -- <cmd>`) while blocking `-g` / `--global` leaks and `self-update`.
- **Daemon Lifecycle Control (`cx svc:*`):** Wraps Pitchfork-backed `mise daemons` with first-class supervisor subcommands: `cx svc:status`, `cx svc:up [service]`, `cx svc:down [service]`, and `cx svc:logs [service] [-n <lines>] [--since <dur>] [--grep <pat>]`.
- **Manifest-Driven Package Bootstrap:** POSIX `brew:*` and Windows `scoop:*` bootstrap hooks only execute when an active `.mise*.toml` overlay explicitly declares `[bootstrap.packages]` entries.

### 4. 📦 Unified Polyglot Package & Plugin Control Plane (`cx pkg:*`, `cx plugin`, `cx bundle`)

- **Pre-Seeded Stage 1 Primitives (`.clause.toml`):** Bootstraps `mise`, `nu` (Nushell), sterilized `scoop` (Windows—in-place patched to block `HKCU:\Environment` writes and Start Menu `.lnk` shortcuts), and confined `brew` (POSIX).
- **Auto-Pinning Package Router:** `cx pkg:add`, `cx pkg:mise`, `cx pkg:scoop`, and `cx pkg:brew` install tools inside `.home/` and pin resolved versions into `.mise.<env>.toml` (`[tools]` for `mise:` packages, `[bootstrap.packages]` and `[env._].path` for `scoop:`/`brew:` packages) via `toml_pin.nu`, with non-interactive `cx <tool>` `mise exec` fallback in `mod.nu`.
- **Supply-Chain Tooling:** `cx plugin add|pull|push` manages external Mise Lua plugins as clean Git subtrees; `cx bundle [--out <path>] [--pdf] [--include-docs]` exports reproducible source snapshots and Git history CSVs.

### 5. 🐚 Why Nushell (`nu`)?

ClauseOS uses **Nushell (`nu`)** as both its interactive shell (PID 1) and primary scripting engine across Windows NT, Linux, and macOS:

- **One Control Plane Across Every OS:** Stage 0 (`cx.bat`, `cx.ps1`, `cx.sh`) exists solely to enforce host hygiene redlines, compile `config/env/*.toml`, and seed `.home/` before handing off to `nu`. Once booted, contributors and CI runners share the exact same shell, prompt, and scripting engine across Windows, Linux, and macOS.
- **Structured Data Over Text Scraping:** Control-plane modules (`toml_pin.nu`, `pkg/brew.nu`, `bundle.nu`, `tests/`) parse and mutate `.mise.*.toml` manifests, `brew info --json=v2` payloads, and `$env.PATH` tables as native structured data rather than brittle `sed`/`awk` pipelines.
- **Stock `nu` + `cx` Polyglot Router:** Raw `nu` stays untouched inside `CLAUSE_BIN_DIR` (`.home/.local/bin/nu` on POSIX; `.home\AppData\Local\Programs\bin\nu.exe` on Windows) for direct `nu script.nu` execution, while `boot.nu` binds `cx` / `clause` to `mod.nu` (`scripts/cli/nu/mod.nu`) for `.nu`, `.ts`, `.py`, `.ps1`, `.sh`, and `.gleam` command routing.
- **Shell-Level Confinement Without Hypervisor Overhead:** `env.nu` and `config.nu` lock `$HOME`, `$USERPROFILE`, Windows Known Folders, POSIX `XDG_*` paths, SSH/Git config, and `cd ~` navigation strictly inside `.home/` at bare-metal speed.

---

## 🧩 OS Primitives Mapping

| # | OS Primitive | Kernel Component | Location | Responsibility |
| :--- | :--- | :--- | :--- | :--- |
| **1** | **Stage 0 Bootloader** | `cx.bat` / `cx.ps1` / `cx.sh` + `installers/*` | `cx.*`, `scripts/cli/{pwsh,posix}/installers/` | Host hygiene redlines, 8-pass `${VAR}` compilation, `.home/` provisioning, Stage 0/1 seeding |
| **2** | **Kernel Manifest & Env SSOT** | `.clause.toml` + `config/env/*.toml` | `.clause.toml`, `config/env/{00..30}-*.toml` | Pinned bootstrap versions + lexically ordered platform anchors (`[anchors.*]`, `[env.*]`, `[provision.*]`) |
| **3** | **Identity & Containment** | `10-identity.toml` + `ssh`/Git hooks | `config/env/10-identity.toml`, `cx.ps1`, `env.nu` | Confines `HOME`, `USERPROFILE`, `GIT_CONFIG_GLOBAL`, `GIT_SSH_COMMAND`, `ssh` wrapper (`.home/.ssh/config`), and `cd ~` inside `.home/` |
| **4** | **Shell & Router (PID 1)** | Nushell (`nu`) + `boot.nu` + `mod.nu` | `.home/.../bin/nu`, `scripts/cli/nu/` | Interactive shell, polyglot command router (`cx --version`, `mise exec` fallback), fail-closed `cx` / `clause` dispatch, `cx doctor` |
| **5** | **Driver & Overlay Engine** | `cx drv` (`mise`) + `.mise*.toml` | `.home/.../bin/mise`, `.mise.{000-paths,990-env}.toml` | `MISE_ENV` overlay composition, shims, plugins, tasks, `mise.nu` activation |
| **6** | **Service Supervisor** | `cx svc:*` + `pitchfork` + `mise daemons` | `scripts/cli/nu/commands/svc/`, `20-toolchains.toml` | Background daemon lifecycle (`up`/`down`/`status`/`logs`) & health DAGs (`PITCHFORK_*_DIR` in `.home/`) |
| **7** | **Package & Supply-Chain Plane** | `cx pkg:*` + `cx plugin` + `cx bundle` | `scripts/cli/nu/commands/{pkg/,plugin.nu,bundle.nu}` | Sterilized `scoop`/`brew`/`mise` + `toml_pin.nu`, Git subtree plugin sync, source bundling |
| **8** | **Verification Harness** | `cx test` | `tests/{env,system}/` | End-to-end hermeticity, bootloader, cross-shell matrix, and live package install assertions |

---

## 📂 Canonical Directory Layout

```text
CLAUSE_PROJECT_ROOT/
├── .home/                            # Hermetic Root ($HOME / $USERPROFILE — gitignored)
│   ├── AppData/Local/Programs/       # [Windows] Binaries, apps, caches, and logs
│   ├── .local/                       # [POSIX] Linux / macOS bin, share, and apps
│   ├── .config/                      # [POSIX] XDG config home
│   ├── .cache/                       # Unified cache root (Mise, Scoop/Brew)
│   ├── .ssh/                         # Confined SSH client configuration
│   └── .gitconfig                    # Isolated Git identity configuration
├── config/
│   └── env/                          # Modular SSOT TOML environment manifests
│       ├── 00-core.toml              # .home/ anchors, temp, cache, and XDG/KnownFolder roots
│       ├── 10-identity.toml          # Confined Git & SSH identity paths
│       ├── 20-toolchains.toml        # MISE_ENV, Scoop/Brew/Mise isolation variables
│       └── 30-shell.toml             # Nushell config/boot paths & prompt anchors
├── docs/                             # Blank documentation root (ready for downstream docs)
│   └── .gitkeep
├── scripts/
│   └── cli/
│       ├── nu/
│       │   ├── commands/             # Subcommands (pkg/, svc/, drv.nu, doctor.nu, banner.nu, bundle.nu, plugin.nu, test.nu)
│       │   ├── config/               # Nushell config.nu, env.nu & generated mise.nu
│       │   ├── core/                 # boot.nu & toml_pin.nu
│       │   └── mod.nu                # Universal polyglot command router
│       ├── posix/installers/         # POSIX Stage 0/1 installers (installer_*.sh)
│       └── pwsh/installers/          # Windows Stage 0/1 installers (installer_*.ps1)
├── tests/
│   ├── env/                          # Cross-shell environment invariant matrix (run_tests.nu, run_tests.ps1, test_env.*)
│   └── system/                       # Stage 0, hermeticity, bootloader & package suites (run_all.nu, test_*.nu)
├── .clause.toml                      # Project metadata & Stage 0 pinned bootstrap versions
├── .mise.toml                        # Base Mise configuration (settings.experimental = false)
├── .mise.000-paths.toml              # Hermetic PATH & shim overlay
├── .mise.990-env.toml                # Environment finalization overlay
├── cx.bat                            # Windows CMD entrypoint trampoline
├── cx.ps1                            # PowerShell Stage 0 bootloader
└── cx.sh                             # POSIX (Linux / macOS) Stage 0 bootloader
```

---

## 🚀 Quick Start

### 1. Boot the Hermetic Workbench

Run the entrypoint for your platform from a clean host shell (without a global `mise`, `scoop`, or `brew` active on `PATH`):

**Windows (CMD / PowerShell):**

```cmd
cx
```

**Linux / macOS (POSIX Shell):**

```bash
./cx.sh
```

Stage 0 compiles `config/env/*.toml`, seeds `mise`, `nu`, and your OS package adapter into `.home/`, generates the Nushell Mise activation overlay, and drops you into the isolated `[ClauseOS]` shell.

### 2. Inspect, Supervise, Package & Bundle

Inside the active shell (or directly from the host via `cx <command>`):

```nushell
# Print kernel version metadata from .clause.toml & verify substrate health
cx --version
cx doctor

# Inspect the Driver & Overlay Engine (overlays, env, shims, plugins, daemons)
cx drv doctor
cx drv env
cx drv plugins ls

# Supervise Pitchfork-backed background daemons declared in [daemons.*]
cx svc:status
cx svc:up
cx svc:logs -n 100 --since 5min
cx svc:down

# Install and pin tools via Mise, sterilized Scoop (Windows), or confined Brew (POSIX)
cx pkg:add mise:ripgrep
cx rg --version
cx pkg:scoop install jq
cx pkg:brew install htop

# Manage Mise Lua plugins via Git subtree & export source bundles
cx plugin add <name> <git-url>
cx plugin pull <name> <git-url>
cx bundle --include-docs
```

---

## 🛠️ Extending the Starter Kit

Clause is designed as a drop-in base layer that you adapt to your own stack without modifying the kernel:

1. **Add Mise Overlays (`.mise.<name>.toml`):**
   Create modular overlays for your own runtimes (e.g., `.mise.010-bootstrap.toml`, `.mise.020-sdk.toml`, `.mise.050-cloud.toml`) and activate them in `config/env/20-toolchains.toml`:

   ```toml
   MISE_ENV = "000-paths,010-bootstrap,020-sdk,990-env"
   ```

   Use `.mise.local.toml` (gitignored) for machine-specific overrides.
2. **Add Environment Modules (`config/env/*.toml`):**
   Drop any numbered `.toml` file (e.g., `40-custom.toml`) into `config/env/`. Stage 0 discovers it automatically in lexical order and expands `${VAR}` references.
3. **Add CLI Commands (`scripts/cli/nu/commands/`):**
   Drop `.nu` modules (or `<namespace>/_default.nu` + subcommands) into `scripts/cli/nu/commands/` and invoke them directly through `cx <command>` or `cx <namespace>:<subcommand>`.
4. **Build Distributions via Git Worktrees:**
   Keep `main` as your clean starter kernel and branch specialized distributions (`community`, `studio`, `cloud`, or private product distros) as additive worktrees—pulling kernel fixes upward with `git merge main`.

---

## 🧪 Verification & Testing

Run the systems and cross-shell environment verification suites from inside the shell or directly from the host entrypoint:

```nushell
# Inside the Clause Nushell workbench (runs tests/system/run_all.nu + tests/env/run_tests.nu)
cx test
```

```powershell
# Non-interactive host invocation
.\cx.bat test          # Windows
./cx.sh test           # Linux / macOS

# Cross-shell environment invariant matrix directly
nu tests/env/run_tests.nu
pwsh tests/env/run_tests.ps1
```

`cx test` (verified across GitHub Actions and CircleCI `.circleci/config.yml` on Windows, Linux, and macOS) validates Stage 0 binary seeding, `.home/` confinement (`GIT_CONFIG_GLOBAL`, `ssh -G`, `cd ~`, and zero host paths preceding `CLAUSE_BIN_DIR` in `PATH`), dynamic `MISE_ENV` / `CLAUSE_REQUIRED_ENGINES` auto-discovery, host-manager binary redlines (`mise`, `scoop`, `brew`), `CI=true` `PATH` scrubbing, `99-ci-probe.toml` 8-pass `${VAR}` expansion, `cx.bat` parity, `cx --version`, `cx drv`/`cx svc:*`/`cx plugin`/`cx bundle` control-plane contracts, cross-shell environment parity (`powershell`/`pwsh`/`nu` on Windows; `sh`/`pwsh`/`nu` on POSIX), and live `cx pkg:add` pinning (`mise:ripgrep` + `cx rg --version`, `scoop`/`brew:jq`, and Windows `HKCU:\Environment\Path` / Start Menu invariance).

---

## 📄 License

Released under **Apache-2.0 OR MIT**. See [LICENSE](LICENSE) for details.

<div align="center">

Built With ❤️ By Vieo

</div>