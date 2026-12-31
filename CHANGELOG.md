# ClauseOS Changelog

All notable changes to the **ClauseOS** (`clause` / `cx`) substrate, toolchain supply chain, compiler blueprints, and governance specifications are documented in this ledger.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and tracks chronological development from initial commit `559d454` (`2026-10-19`) through `8449b07` (`2026-12-31`).

---

## [v0.9.0-dev.8.alpha] — Mise `[tools]` Pinning, Non-Interactive Fallback, Registry/Bundle/Plugin E2E (`2026-12-30` – `2026-12-31`)

### ✨ New Features

* **Non-Interactive Mise Tool Fallback (`cx <tool>`)**: Added `mise exec` fallback in `scripts/cli/nu/mod.nu` (`d344a88`) so Mise-managed `[tools]` binaries (e.g., `cx rg --version`) execute cleanly in non-interactive `cx` subshells.
* **Mise `[tools]` Pinning & Version Resolution (`toml_pin.nu`, `pkg/add.nu`, `pkg/mise.nu`)**: Added `[tools]` section pinning (`pin-mise-tool`) in `scripts/cli/nu/core/toml_pin.nu` (`d828687`) and `resolve-mise-version` across `scripts/cli/nu/commands/pkg/add.nu` (`fef9752`, `e661905`) and `scripts/cli/nu/commands/pkg/mise.nu` (`7a73d57`, `531ffea`) to resolve and pin `mise:` packages into `.mise.<env>.toml`.
* **Source Bundle `--include-docs` Contract (`bundle.nu`)**: Updated `scripts/cli/nu/commands/bundle.nu` (`06a`) so `docs/` markdown files are excluded by default and included when `--include-docs` is passed.

### 🔧 Improvements

* **Package E2E & Windows Registry Invariance (`tests/system/test_pkg.nu`)**: Added `run_cx_cmd`, `cx pkg:add mise:ripgrep -e ci_test` + `cx rg --version` E2E verification, and Windows `HKCU:\Environment\Path` / Start Menu `.lnk` invariance assertions (`7e35f36`).
* **Plugin Subtree & Bundle Exclusion E2E (`tests/system/test_cli.nu`)**: Expanded `test_cli.nu` with local bare-remote `cx plugin add`/`pull` tests and isolated `cx bundle` exclusion / `--include-docs` assertions (`6bb900e`), line-anchored `.home/` and `.png` exclusion checks (`449e880`), and direct `bundle.nu` invocation under `CLAUSE_PROJECT_ROOT` override (`9181f1a`).
* **Changelog Synchronization (`CHANGELOG.md`)**: Recorded `v0.9.0-dev.8.alpha` release notes (`8449b07`).

---

## [v0.9.0-dev.7] — Control-Plane CLI, CircleCI Matrix, Stage 0 Hygiene & Identity Confinement (`2026-12-29` – `2026-12-30`)

### ✨ New Features

* **CLI Version Reporting (`cx --version` / `-V` / `-v` / `--short`)**: Added `show-version` to `scripts/cli/nu/mod.nu` (`40abfa8`) reading `[project]` metadata (`name`, `version`, `edition`, `channel`) directly from `.clause.toml`.
* **CircleCI Multi-Platform Workflow (`.circleci/config.yml`)**: Added CircleCI pipeline (`306a30e` – `d49f2b0`) covering `test-linux`, `test-macos` (Xcode `16.4.0`, `HOMEBREW_NO_AUTO_UPDATE=1`), and `test-windows` (`.\cx.bat --version`, `.\cx.ps1`, `.\cx.ps1 test`).
* **Control-Plane CLI Test Suite (`tests/system/test_cli.nu`)**: Added `test_cli.nu` (`5ea188b`) and wired it into `tests/system/run_all.nu` (`90ae313`), verifying `cx drv` fail-closed guardrails (`install -g`, `use --global`, `self-update`), `cx svc:*` script presence and `--help` dispatch, `cx plugin` usage, and real `cx bundle --out --git-out` export.
* **Hermetic SSH Wrapper (`ssh`)**: Added an `ssh` command wrapper (`8f314ec`, `657e78c`) using `--wrapped` and cross-platform path splitting to confine interactive SSH invocations to `.home/.ssh/config`.

### 🔧 Improvements

* **Stage 0 Bootloader & Host-Hygiene Tests (`tests/system/test_bootloader.nu`)**: Expanded `test_bootloader.nu` (`4035b70`, `d2afc06` – `2446291`) with cross-platform `run_cx` execution, `cx --version` / `-V` / `--short` assertions, `boot.nu` cleanliness checks, runtime `MISE_ENV` & `CLAUSE_REQUIRED_ENGINES` auto-discovery, host-manager binary redlines (`mise`, `scoop`, `brew` on `PATH`), `CI=true` runner `PATH` scrubbing, `99-ci-probe.toml` chained `${VAR}` expansion, and Windows `cx.bat` entrypoint parity.
* **Hermeticity Identity & Containment Tests (`tests/system/test_hermeticity.nu`)**: Added `10-identity.toml` assertions (`GIT_CONFIG_GLOBAL`, `CLAUSE_SSH_DIR`, `GIT_SSH_COMMAND`) (`67cde92`) and runtime containment tests (`ad12bbb`) for `git config --global` isolation, `ssh -G` confinement, and Nushell `cd ~` resolution.
* **Edition & Version Metadata (`.clause.toml`)**: Set `edition = "starter"` (`e6917b5`), bumped `.clause.toml` to `0.9.0-dev.6` (`1216a77`), and cut `0.9.0-dev.7` (`8d20e8f`).
* **Cross-Shell Test Orchestrator (`tests/env/run_tests.nu`)**: Clarified PowerShell 7 (`pwsh`) requirements on POSIX systems (`8fd8a2d`).

### 🐛 Fixes

* **Windows `Path` Case Sensitivity & `CI=true` `PATH` Scrubbing**: Cleared mixed-case `Path` when overriding `PATH` on Windows (`11b3d14`, `ead97d5`, `f8027d0`) and normalized `homebrew` / `linuxbrew` directory scrubbing across `cx.ps1` and `cx.sh` (`0adbdd1`, `7d360e8`, `f7c6d8c`).

---

## [v0.9.0-dev.6] — `cx drv` / `cx svc` / `cx doctor`, Dynamic `MISE_ENV` Discovery & Verification Hardening (`2026-12-26` – `2026-12-29`)

### ✨ New Features

* **Driver & Overlay Engine CLI (`cx drv`)**: Added `scripts/cli/nu/commands/drv.nu` (`e1afead`) exposing hermetic Mise driver subcommands (`doctor`, `env`, `ls`, `plugins ls`, `tasks`, `daemons`, `bootstrap`, `exec`) while blocking `-g` / `--global` leaks and `self-update`.
* **Service Supervisor (`cx svc:*`)**: Added `scripts/cli/nu/commands/svc/` (`163adb4` – `71230fa`) wrapping Pitchfork-backed `mise daemons` with `cx svc:status`, `cx svc:up [service]`, `cx svc:down [service]`, and `cx svc:logs [service] [-n <lines>] [--since <dur>] [--grep <pat>]`.
* **Startup & Substrate Diagnostics (`cx doctor`)**: Replaced `boot:check` with `scripts/cli/nu/commands/doctor.nu` (`3c89aff`, `59f66fc`, `23287fd` – `9de7e1f`) verifying Tier 1 (`Scoop` / `Homebrew`) and Tier 2 (`Mise`) engines.
* **Bootloader & Package Verification Suites (`cx test`)**: Added `tests/system/test_bootloader.nu` (`089794c`) and `tests/system/test_pkg.nu` (`a8c50b5`) to `tests/system/run_all.nu` (`f4ee6b6`), validating `.mise.toml` `settings.experimental = false`, unexpanded `${VAR}` checks, `CLAUSE_BIN_DIR` PATH precedence, negative host-hygiene redlines, and live end-to-end `cx pkg:add` + `jq --version` execution (`814ecc6` – `e84784e`).
* **Dynamic `MISE_ENV` & Engine Auto-Discovery**: Updated `cx.ps1` and `cx.sh` (`7744683`, `57099ec`, `0c0d516`) to auto-discover root `.mise.*.toml` overlays (skipping `local` and `.local`) when `MISE_ENV` is not explicitly set, and to auto-discover `CLAUSE_REQUIRED_ENGINES` from active `[plugins]` sections (`dce2c64` – `ed2d3da`).

### 🔧 Improvements

* **Universal Router Discovery & Fallback (`mod.nu`)**: Added dynamic `.nu` command discovery in `cx --help` (`608e212`), hermetic PATH binary fallback (`d71d661`), backward-compatible flat package aliases (`scoop`, `brew`, `mise`, `add`) (`a6091c3`), and removed unused `get-jet-entrypoint` (`63fd2ed`).
* **Cross-Shell Environment Matrix (`tests/env/`)**: Added `tests/env/run_tests.nu` (`04d9ae3`) and `tests/env/run_test.sh` (`0bf65ee`), refactored `test_env.{ps1,nu,sh}` (`bad181f` – `1a6872e`), and excluded `PSHOME` and hermetic `.home/` subpaths from `CLAUSE_BIN_DIR` precedence checks (`56852ce`, `af02210` – `ea1f36b`).
* **Brew Keg-Only Support & Scoop Bootstrap**: Updated `pkg/brew.nu` for keg-only formula handling (`98ad6b5`), updated `brew` bootstrap checks to require active `[bootstrap.packages]` entries (`10734fd`, `38770f3`), and added `scoop` bootstrap support (`f5511d1`).
* **Installer Argument Validation**: Hardened Stage 0/1 installer argument capture and `--version` / `--project-root` validation (`ac5a5de`, `776c89f` – `ccca8c6`).
* **Documentation & README**: Updated `README.md` (`fb0bdc2`, `3f6ff1a`, `bc01fa0`, `a4c5abb`, `c611e01`) covering `cx drv`, `cx svc:*`, `cx doctor`, `cx test`, and Pillar 5 (*Why Nushell (`nu`)?*), and updated `bundle.nu` (`adf825c`).

### 🐛 Fixes

* **CI Verification Gate Re-Enabled (`DEF-03`)**: Uncommented `./cx.sh test` and `.\cx.ps1 test` in `.github/workflows/ci.yml` (`553f7fd`), improved macOS runner detection (`986e23e`), and removed stale `test_stage1.nu` (`1485e2d`).
* **Batch 3 Substrate & Package Fixes**:
  * Fixed `pkg:scoop` and `pkg:brew` delegation in `scripts/cli/nu/commands/pkg/add.nu` (`65c393d`, `DEF-09`).
  * Added `SCOOP_SHIMS` PATH injection in `cx.ps1` (`2a5a271`, `DEF-08`).
  * Added `_CALLER_CLAUSE_STATUS="online"` nested subshell guard in `cx.sh` (`e3da7b7`, `DEF-06`).
  * Enforced `CLAUSE_BIN_DIR` at `PATH` index 0 (`37c3861`) and fixed Rebar3 Windows `.cmd` launcher generation (`12ca837`).

### 💥 Breaking Changes & Cleanup

* **Starter Kit Pruning**: Removed `TASK.md` (`b4ef408`), unused `installer_wsl.ps1` (`d1e23a7`), temporary refactoring reports (`9bc13fc`), and obsolete subdirectory READMEs (`697c284`, `3564a37`) from the minimal starter repository.

---

## [v0.9.0-dev.5] — Minimal Starter Kernel Extraction (`2026-12-26`)

### 💥 Breaking Changes & Extraction

* **Minimal Starter Kernel Extraction (`000-paths,990-env`)**: Stripped heavy community overlays (`.mise.010-bootstrap.toml`..`.mise.050-cloud.toml`) and extra CLI layers into the minimal **Clause Starter** substrate (`49bc4d9`), keeping only the zero-leak `.home/` sandbox, `config/env/*.toml` compiler, Stage 0/1 bootloaders, and core `cx` control plane, and bumped `.clause.toml` to `v0.9.0-dev.5`.

---

## [v0.9.0-dev.2 – v0.9.0-dev.4] — Modular Overlays, Pitchfork Daemons & Bundle History (`2026-12-11` – `2026-12-26`)

### ✨ New Features

* **Versioned `MISE_ENV` Overlay Architecture**: Reorganized overlays into `.mise.000-paths.toml`, `.mise.010-bootstrap.toml`, `.mise.020-sdk.toml`, `.mise.030-agents.toml`, `.mise.040-ade.toml`, and `.mise.050-cloud.toml` (`137c0ed` – `c94abd7`), retiring `.mise.ai.toml` (`e0e132b`).
* **Pitchfork Daemon Supervisor**: Added `pitchfork = "2.39.0"` (`33b5483`), `PITCHFORK_*_DIR` configuration (`65b8100`), and daemon definitions for AI/cloud/BEAM services (`93be165`, `b0e799d`, `eb512f0`) alongside initial `svc` commands (`25bb2a3` – `286eee1`).
* **Git History CSV Export**: Extended `cx bundle` (`b63d231`) to export full repository commit history to `11-git-history.csv`.
* **Toolchain & Edition Updates**: Bumped `.clause.toml` to `v0.9.0-dev.2` (`ebb0e19`), `v0.9.0-dev.3` (`cce8e2e`), and `v0.9.0-dev.4` (`a0e169e`); bumped `mise` to `2026.12.12` (`462befd`) and `nu` to `0.117.0` (`47d2fe9`); set `edition = "community"` (`3dec477`).

---

## [v0.9.0-dev.1] — Platform Integration, Compiler Pivot & Research Governance (`2026-11-16` – `2026-12-10`)

### ✨ New Features

* **First-Party `cx-*` Toolchain Plugin Standardization**: Renamed and standardized all local AI and runtime Mise plugins from `mise-*` to `cx-*` (`plugins/cx-comfyui`, `plugins/cx-fastflowlm`, `plugins/cx-inferssd`, `plugins/cx-lemonade`, `plugins/cx-unsloth`, `plugins/cx-vscode`) to prevent upstream Mise registry collisions and align with the `cx` CLI namespace (`6435a07`, `048d39e`, `cdfd244`, `4579825`, `1b60551`).
* **Cross-Platform Micro-Virtualization (`cx-multipass`)**: Mounted `plugins/cx-multipass` (`vieo-ai/cx-multipass` @ `fdf3db8`) as a Git subtree to orchestrate isolated Linux micro-VMs across Windows, macOS, and Linux (`7028e06`, `61970fb`).
* **Clause (`.cx`) & `cxc` Gleam Fork Blueprint**: Published `docs/ccefs/06-clause-cxc-gleam-refactoring-multi-target-blueprint.md` (`4ba1a51`) and `docs/ccefs/07-clauseos-document-tree-synchronization-plan.md` (`1698aef`), codifying the fork of `gleam-lang/gleam` inside `packages/clause/` (`cxc`) with Monkey-X multi-target emitters (`--target rust`, `--target beam`, `--target client`), `clause_jet` OTP mission control, `TIGAH` domain SLMs, and the Nine Canonical Operational Pillars.
* **CCEFS 30-Module Master Curriculum Suite (`v4.3`)**: Authored and structured the sequential specification suite in `docs/ccefs/` (`00-PROJECT-SPECIFICATION-v3.0.md`, `01-ccefs-30-modules-v4.3.md`, `02-stage0-foundation-modules-v4.3.md`, `03-stage1-2-compiler-orchestrator-v4.3.md`, and `04-vieo-ai-curriculum-portal.md`) (`f288705` – `ff20149`).
* **Seven-Stage Research & Verification Governance Architecture**: Added `docs/ccefs/08-frame-stage` through `14-cite-stage` (`4b20313` – `3693926`, refined in `83130c3` – `d120f06`) to enforce claim-to-citation fit, physical path verification, and release gate checkpoints.
* **Forensic Audits & Totality Evaluation**: Published `05-source-bundle-audit-report.md` (`7fa82f1`), `15-investigation-report-cx-pkg-refactor-clauseos.md` (`47a42ca`), `16-documentation-audit-and-alignment-clauseos.md` (`3ec4542`), and `17-totality-project-evaluation-clauseos.md` (`941fc14`).
* **GitHub Organization & Issue Form Governance**: Added `.github/` community health files (`CODEOWNERS`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `SECURITY.md`, `SUPPORT.md`), `settings.yml`, `PULL_REQUEST_TEMPLATE.md`, and 12 structured issue forms (`01`–`12`) (`ea2af92` – `71d3a80`).
* **Batch 1 & Batch 2 Synchronization**: Restored canonical `ADR 006` (`e43ceb5`), amended `ADR 011` for Clause/`cxc` (`bd9a392`, `9f31cf3`), synchronized curriculum specs `00`–`04` (`53a56f3` – `ba15cf9`), and documented Batch 3 remediation (`ede2743` – `0d455aa`).
* **Source Bundle & PDF Exporter**: Implemented automated Markdown and PDF repository bundle generation (`18c318e`).

### 🔧 Improvements

* **ADR Implementation Addenda**: Amended `ADR 002` (`181da03`, `9c1a0e2`), `ADR 004` (`86cf83b`), `ADR 008` (`d07d27a`), and `ADR 011` (`1c32679`) to reflect the three-tier orchestration model, `.apm/` Virtual Enterprise hierarchy, and modular TOML environment engine.
* **Root Ledger & Documentation Streamlining**: Updated `TASK.md` (`5d2d9bd`, `4e70571`) and `README.md` (`aae107e`, `1caf402`) for `v0.9.0-dev.1`, renamed `CARRIER OS` to `CLAUSE OS` (`c95622d`), and removed unused `material` directory and legacy MkDocs configuration (`c4f101b`).

### 🛡️ Security & Hermeticity

* **Git Identity & `.home` Hygiene**: Scrubbed personal Git identity details in `.gitconfig` (`8ba0681`), removed tracked `.home/.gitconfig` (`4bbc10b`, `06c2481`), and added `.ground` to `.gitignore` (`ce34294`).

---

## [v0.8.0-dev.1 – v0.8.0-dev.10] — Declarative TOML Engine, Polyglot Package Plane & AI Supply Chain (`2026-10-29` – `2026-11-15`)

### ✨ New Features

* **Declarative Modular TOML Environment Compiler (`config/env/*.toml`)**: Introduced five lexical environment modules (`00-core.toml`, `10-identity.toml`, `20-toolchains.toml`, `30-shell.toml`, `40-ml-hub.toml`) (`803b5b4` – `4e34401`, `9e1673d` – `3726286`) compiled via 8-pass iterative `${VAR}` symbol expansion inside `cx.ps1` and `cx.sh` (`6b3e6f7`, `a0994de`).
* **Unified Polyglot Package Control Plane (`cx pkg:*`)**: Implemented `cx pkg`, `cx pkg:add`, `cx pkg:mise`, `cx pkg:scoop`, and `cx pkg:brew` (`4134fc8`, `c924e05`, `9e28c93`, `eec1a34`, `b36ea14`, `5eef32e`, `9db925e`) backed by `scripts/cli/nu/core/toml_pin.nu` (`6a33fe5`) to automatically pin resolved package versions into `.mise.<env>.toml`.
* **Layered `MISE_ENV` Overlays**: Partitioned toolchains across `.mise.paths.toml` (`ebf50f4`), `.mise.ai.toml` (`4423b86`), and `.mise.cloud.toml` (`808f2e8`) with default `MISE_ENV="paths,ai,cloud"` (`d82553e`), hydrating HashiStack (`nomad`, `consul`, `vault`, `boundary`, `pulumi`, `packer`) and BEAM/Gleam (`erlang`, `elixir`, `gleam`, `rebar`) runtimes (`627be10`, `c3a7c96`).
* **First-Party Lua AI & Dev Toolchain Plugins**: Mounted and verified six Git subtree plugins across Windows, Linux, and macOS CI:
  * `lemonade` (`06f59fe`, `0dc2eec` – `38a8921`, `fa3af85`)
  * `fastflowlm` (`2e41ea9`, `c745559` – `395ba68`, `d69b898`)
  * `vscode` / `code` (`f35794d`, `b4a5c92` – `bc06eb1`)
  * `unsloth` (`b9b32f0`, `d17df50` – `efebceb`)
  * `comfyui` (`0fd9557`, `5c3ef1a` – `ad4b43f`)
  * `inferssd@v0.1.4` (`ad11635`, `c29d666` – `2a8cc8b`)
* **Git Subtree Plugin Synchronizer (`cx plugin`)**: Added `scripts/cli/nu/commands/plugin.nu` (`add`, `pull`, `push`) with upstream `git ls-remote` commit provenance (`87d49f5` – `eb6c74f`).
* **Hermetic Drop-In Installers & Virtualization Bootstraps**: Created modular installers for `mise` (`4bc72c2`), `nu` (`63c1ea6`), confined Homebrew (`d553c44`), sterilized Scoop (`750ca19`), WSL2 (`dbd1af4`), and Lima (`c8434b9`, `41c0f15`).

### 🔧 Improvements

* **Windows Rebar3 Launcher & Engine Health Probes**: Added automated `rebar3.cmd` launcher generation (`aebb793`) and direct filesystem probes verifying required engines in `MISE_INSTALLS_DIR` (`874c5aa` – `7e45ac3`).
* **Cross-Platform Environment Scrubbing**: Added scrubbing of Windows NT keys in POSIX/Nushell (`8d63469`, `8c81493`) and POSIX XDG keys in Windows runtimes (`b4b5d40`).

### 🛡️ Security & Hermeticity

* **In-Place Scoop Sterilization**: Patched Scoop core scripts (`lib/core.ps1`, `lib/shortcuts.ps1`, `lib/system.ps1`, `libexec/scoop-import.ps1` marked `# clause-scoop-patches: 1`) during installation (`14c1073`, `87346e0`) to prevent host registry (`HKCU:\Environment`) mutations and Start Menu shortcuts.
* **Host Hygiene Redlines & Subshell Guards**: Enforced Stage 0 preflight checks blocking unmanaged host `mise`, `scoop`, and `brew` installations (`fdfcdac`, `83962fd`, `7a3789f`) and implemented `CLAUSE_STATUS="online"` caller status preservation in `cx.ps1` (`134373e`).
* **Hermetic Git & SSH Confinement**: Locked `GIT_CONFIG_GLOBAL`, `GH_CONFIG_DIR`, and `GIT_SSH_COMMAND` inside `.home/` (`c2d1dd4`, `3b8f64a`, `d319d0b`, `57382b2`).

### 💥 Breaking Changes & Cleanup

* **Consolidated Stage 0 Entrypoints**: Merged microkernel boot logic directly into `cx.ps1` and `cx.sh` (`0f74e6e`, `f55f81b`) and deleted standalone `boot.ps1` (`dafcd96`).
* **Retired `justfile` and Legacy Env Scripts**: Removed `justfile` (`d41253b`) in favor of the `cx` Nushell router, and deleted deprecated `env.ps1`, `env.sh` (`900356c`), and `.env.example` (`5247456`).

---

## [v0.1.0-milestone.1 – v0.1.0-milestone.7] — Bare-Metal Substrate Inception (`2026-10-19` – `2026-10-28`)

### ✨ New Features

* **Workspace Inception & Zero-Leak `.home/` Sandbox**: Initialized repository (`559d454`), core manifests (`fb3ac8b` – `adfc872`), Apache 2.0 License (`202cbb1`), and strict `.home/` redirection for Windows Known Folders (`AppData\Local`, `AppData\Roaming`) and POSIX XDG directories (`.local`, `.config`, `.cache`) (`90843fc`, `d25d29b`, `6ddde49`).
* **Universal `cx` CLI Entrypoints**: Standardized top-level entrypoints to `cx.bat`, `cx.ps1`, and `cx.sh` (`658b125`, `b6d2012`, `1f523da`) with dynamic Nushell Mise activation overlay generation (`87ca9f1`).
* **System Verification & Hermeticity Suite (`cx test`)**: Implemented `tests/system/run_all.nu`, `test_stage0.nu`, `test_stage1.nu`, and `test_hermeticity.nu` (`638eab2` – `849ae19`), alongside cross-shell environment tests (`ba11244` – `55692e5`).
* **Two-Tier `renv` Runtime Split & 5-Way Hardware Acceleration Matrix**: Added standalone `uv` (`6a44100`), Pulumi bootstrap (`876a9f3`), and isolated application recipes (`3880837`) with 5-way GPU/CPU probing (CUDA, ROCm, Intel XPU, Apple Metal, and macOS Intel CPU fallback) for Unsloth (`d42e0b4`) and ComfyUI (`9db433a`, `d452e80`).
* **Architecture Decision Records (`ADR 0001` – `ADR 0013`)**: Authored initial ADRs codifying hermetic confinement, toolchain orchestration, hardware acceleration, cross-shell PATH canonicalization, unified model storage, micro-virtualization, open-core boundaries, virtual enterprise governance, BEAM orchestration, Seax transpilation, RinG FFI, and curated domain SLMs (`853f2c3` – `126bab5`).

### 🐛 Fixes

* **Cross-Shell PATH Delimiters & macOS Symlink Canonicalization**: Resolved `;` vs. `:` PATH delimiter mismatches across `boot.ps1` and Nushell (`a9f80ea` – `c4b2b39`), normalized macOS `/var` vs. `/private/var` temp paths (`0ee8608`, `501bafd`), and switched `config.nu` to static parse-time `./mise.nu` loading (`3f58838`).
* **Cache & Temp Directory Hardening**: Guaranteed deterministic provisioning of `CLAUSE_CACHE_DIR`, `CLAUSE_TEMP_DIR`, and `CLAUSE_BIN_DIR` on boot (`09a4dd3` – `e6e0e0e`).
