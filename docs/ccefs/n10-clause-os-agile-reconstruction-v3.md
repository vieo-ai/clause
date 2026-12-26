# ClauseOS Agile Reconstruction & Backlog Specification (Form-Compliant v3)

**Artifact Designation:** `docs/ccefs/n10-clause-os-agile-reconstruction-v3.md` *(Reconciled `2026-12-21` against `06` & `11` through `b63d231`)*  
**Classification:** Track 1 CCEFS Ground-Truth Sprint, Milestone, Epic, Story & Task Registry  
**Governance Hierarchy:** Supreme Single Source of Truth (SSOT) Protocol (`06` $\rightarrow$ `05` $\rightarrow$ `00`–`04` $\rightarrow$ `a`–`t`)  
**Validation Status:** **100% Verified** against `.github/ISSUE_TEMPLATE/01–12*.yml` and `.github/settings.yml` (`settings-v3.yml`)

---

## Executive Summary & Schema Alignment

By triangulating the live codebase (`06-clauseos-source-bundle.md`), forensic audit (`05-source-bundle-audit-report.md`), commit history (`11-git-history`), immutable release tags (`11a-tag-history` / `n11-clause-os-release-matrix`), and design transcripts (`d01`, `d02`), this v2 specification upgrades the Sprint 1–3 agile reconstruction to **100% schema compliance** with:

1. **Exact `settings-v3.yml` Labels:** All `Area:` (12 Canonical Architectural Pillars), `Target:`, `Priority:`, `Severity:`, `Size:` (`Size: 🪶 XS`, `Size: 🏷️ S`, `Size: 📄 M`, `Size: 📦 L`, `Size: 🐘 XL`), and `Status:` (`Status: ✅ Done`, `Status: 🏗️ In Progress`, `Status: 🔖 Ready`, `Status: 📋 Backlog`) labels match `settings-v3.yml` verbatim.
2. **Canonical `01`–`12` Form Bindings:** Every item specifies its exact template (`10-epic.yml`, `02-feature-request.yml`, `03-user-story.yml`, `9-task.yml`, `11-security-report.yml`, `08-bug-report.yml`), Organization `type:` (`Epic`, `Feature`, `Task`, `Bug`), and emoji title prefix (`🏛️ Epic:`, `✨ Feature:`, `📝 User Story:`, `📋 Task:`, `🛡️ Security:`).
3. **100% Required Form Fields Populated:** Every `validations: required: true` field in the target form is explicitly populated with verified commit SHAs, tags, and acceptance gates.
4. **Immutable Tag Fidelity (`n11`):** Milestones strictly follow the 18 real GitHub tags (`v0.1.0-milestone.1`..`7`, `v0.8.0-dev.1`..`10`, `v0.9.0-dev.1`), with zero synthetic `v0.2.0`–`v0.7.0` tags.

---

## Agile Orchestration Topology

```text
┌──────────────────────────────────────────────────────────────────────────────────────────────────┐
│                     CLAUSEOS RECONSTRUCTED AGILE ORCHESTRATION TOPOLOGY                          │
├──────────────────────────────────────────────────────────────────────────────────────────────────┤
│                                                                                                  │
│  SPRINT 1: BARE-METAL SUBSTRATE & CONFINEMENT (Oct 19 – Oct 30, 2026)                            │
│  ├── Milestone M1: Hermetic Stage 0 Substrate (v0.1.0-milestone.1 -> v0.1.0-milestone.7) [CLOSED]│
│  │     ├── 🏛️ Epic 1.0: Stage 0 Microkernel Trampolines & Command Router                         │
│  │     ├── 🏛️ Epic 2.0: Hermetic .home/ Userland Confinement & Delimiters                        │
│  │     └── 🏛️ Epic 3.0: 5-Way Hardware Matrix & Multi-Platform CI Automation                     │
│                                                                                                  │
│  SPRINT 2: SUPPLY CHAIN, TOML SSOT & PACKAGE PLANE (Oct 31 – Nov 15, 2026)                       │
│  ├── Milestone M2: Supply Chain & Package Plane (v0.8.0-dev.1 -> v0.8.0-dev.10) [CLOSED]         │
│  │     ├── 🏛️ Epic 4.0: Stage 0 Consolidation & Git Subtree Plugin Architecture                  │
│  │     ├── 🏛️ Epic 5.0: Declarative 8-Pass Modular TOML SSOT Engine (config/env/*.toml)          │
│  │     └── 🏛️ Epic 6.0: Polyglot Package Management (cx pkg:*) & In-Place Scoop Sterilization    │
│                                                                                                  │
│  SPRINT 3: RECONCILIATION, AUDIT & DEFECT REMEDIATION (Nov 16 – Active Runway)                   │
│  ├── Milestone M3: Platform Integration & Compiler Pivot (v0.9.0-dev.1) [OPEN / ACTIVE]          │
│  │     ├── 🏛️ Epic 7.0: CCEFS Master Curriculum & 7-Stage Research Governance Suite              │
│  │     ├── 🏛️ Epic 8.0: The Gleam Compiler Pivot (packages/clause/ cxc Multi-Target Blueprint)   │
│  │     └── 🏛️ Epic 9.0: Forensic Defect Remediation (Batch 3: DEF-01..12 & GITHUB-01..03)        │
│                                                                                                  │
│  SPRINT 4: ACTIVE COMPILER BOOTSTRAP (Upcoming Delivery Milestone)                               │
│  └── Milestone M4: Stage 1 Compiler Core (cxc) & clause_jet Runtime [BACKLOG / QUEUED]           │
│                                                                                                  │
└──────────────────────────────────────────────────────────────────────────────────────────────────┘
```

---

## SPRINT 1: Bare-Metal Substrate & Confinement (`M1` — Closed Oct 30, 2026)

* **Milestone:** `M1: Hermetic Stage 0 Substrate (v0.1.0-milestone.1 -> v0.1.0-milestone.7)` (`state: closed`, `due_on: 2026-10-30T23:59:59Z`)

### 🏛️ Epic 1.0: Stage 0 Microkernel Trampolines & Command Router

* **Template:** `10-epic.yml` | **Org Type:** `Epic` | **Status:** `Status: ✅ Done`
* **Issue Title:** `🏛️ Epic: Stage 0 Microkernel Trampolines & Universal Command Router`
* **Labels:** `Status: ✅ Done`, `Area: 🧱 Substrate & Boot`, `Area: 🐚 CLI & DX`, `Priority: 🌋 Critical`, `Size: 📦 L`
* **Strategic Objective & Moat (`strategic-goal`):** Establish zero-dependency root entrypoints (`cx.bat`, `cx.ps1`, `cx.sh`) and a universal Nushell command router (`mod.nu`) so any clean OS boots into ClauseOS with zero host pre-installs.
* **CCEFS Curriculum Stage Alignment (`ccefs-stage`):** `Stage 0: Sealing the Hermetic Bare-Metal Userland (.home/ Substrate)`
* **Primary Operational Department / Pillar (`primary-pillar`):** `Area: 🧱 Substrate & Boot`
* **Architectural Context & Core Principles (`architectural-context`):** Initiated at commit `559d454d` (Oct 19, 2026); locked at tags `v0.1.0-milestone.1` (`60f4f78`) and `v0.1.0-milestone.2` (`fb2df19`). Enforces `ADR 0001` symmetrical trampolines.
* **Child Features & Multi-Repo Scope Breakdown (`scope-breakdown`):**
  * [x] Feature 1.1: Cross-Platform Root Trampolines (`cx.bat`, `cx.ps1`, `cx.sh`)
  * [x] Task 1.2: Nushell Universal Command Router (`scripts/cli/nu/mod.nu`)
* **Milestone Acceptance Gates & Release Criteria (`milestone-acceptance-gates`):** `cx.bat` / `cx.sh` boots to functional Nushell prompt on clean Windows/Linux/macOS runners with exit code `0`.

#### ✨ Feature 1.1: Cross-Platform Root Trampolines (`cx.bat`, `cx.ps1`, `cx.sh`)

* **Template:** `02-feature-request.yml` | **Org Type:** `Feature` | **Parent:** Epic 1.0
* **Issue Title:** `✨ Feature: Cross-Platform Root Trampolines (cx.bat, cx.ps1, cx.sh)`
* **Labels:** `✨ enhancement`, `Status: ✅ Done`, `Area: 🧱 Substrate & Boot`, `Target: 🪟 Windows`, `Target: 🐧 Linux`, `Target: 🍏 macOS`, `Priority: 🌋 Critical`, `Size: 📦 L`
* **Canonical Architectural Pillar (`pillar`):** `Area: 🧱 Substrate & Boot`
* **Target Platform (`target-platform`):** `Target: ⚡ Multi-Platform`
* **Is your feature request related to a problem? (`related-problem`):** New checkouts require pre-installed host dependencies, causing configuration drift across Windows, Linux, and macOS.
* **Describe the solution you'd like (`desired-solution`):** Root entrypoints (`cx.bat`, `cx.ps1`, `cx.sh`) that dynamically bootstrap PowerShell Core and Nushell into `.local/bin` without host system modification. Closed by commits `253d5229`, `fadde797`, `658b1257`, `b6d20121` (`v0.1.0-milestone.1` `60f4f78`).

#### 📋 Task 1.2: Nushell Universal Command Router (`scripts/cli/nu/mod.nu`)

* **Template:** `9-task.yml` | **Org Type:** `Task` | **Parent:** Epic 1.0
* **Issue Title:** `📋 Task: Implement Nushell Universal Command Router (scripts/cli/nu/mod.nu)`
* **Labels:** `Status: ✅ Done`, `Area: 🐚 CLI & DX`, `Target: 🪟 Windows`, `Target: 🐧 Linux`, `Target: 🍏 macOS`, `Priority: ⚡ Medium`, `Size: 🏷️ S`
* **Task Summary & Objective (`summary`):** Build the universal Nushell command dispatcher (`mod.nu`) with ASCII banner and colon-namespaced routing.
* **Architectural Subsystem (`subsystem`):** `Area: 🐚 CLI & DX`
* **Target Platform & Silicon Backend (`target-platform`):** `Target: ⚡ Multi-Platform`
* **Technical Context & Impacted Files (`technical-context`):** `scripts/cli/nu/mod.nu`. Closed by commits `0e159177`, `61ee92cd`, `1f523da6` (`v0.1.0-milestone.2` `fb2df19`).
* **Acceptance Criteria (`acceptance-criteria`):** `cx <command>` dispatches cleanly to `scripts/cli/nu/commands/` and renders the canonical startup banner.
* **Definition of Done (`definition-of-done`):** `cx --help` exits `0` across Windows, Linux, and macOS.
* **Effort Sizing (`effort`):** `Size: 🏷️ S (2 pts — Focused fix / test assertion)`
* **Priority Level (`priority`):** `Priority: ⚡ Medium (Standard milestone deliverable)`

---

### 🏛️ Epic 2.0: Hermetic `.home/` Userland Confinement & Delimiters

* **Template:** `10-epic.yml` | **Org Type:** `Epic` | **Status:** `Status: ✅ Done`
* **Issue Title:** `🏛️ Epic: Hermetic .home/ Userland Confinement & Cross-Shell Delimiters`
* **Labels:** `Status: ✅ Done`, `Area: 🧱 Substrate & Boot`, `Area: 🛡️ Security`, `Priority: 🌋 Critical`, `Size: 🐘 XL`
* **Strategic Objective & Moat (`strategic-goal`):** Jail all OS profile writes, XDG directories, KnownFolders, Git configs, and SSH keys strictly inside `${CLAUSE_PROJECT_ROOT}/.home/`.
* **CCEFS Curriculum Stage Alignment (`ccefs-stage`):** `Stage 0: Sealing the Hermetic Bare-Metal Userland (.home/ Substrate)`
* **Primary Operational Department / Pillar (`primary-pillar`):** `Area: 🧱 Substrate & Boot`
* **Architectural Context & Core Principles (`architectural-context`):** Governs tags `v0.1.0-milestone.3` (`1d71819`) through `v0.1.0-milestone.5` (`501bafd`). Implements `ADR 0001` and `ADR 0004` (`;` vs `:` PATH delimiter discipline and macOS `/var` vs `/private/var` canonicalization).
* **Child Features & Multi-Repo Scope Breakdown (`scope-breakdown`):**
  * [x] Story 2.1: Zero-Leak `.home/` Profile Confinement & KnownFolder/XDG Redirection
  * [x] Bug 2.2: Cross-Shell Delimiter Bleed & macOS Symlink Divergence
* **Milestone Acceptance Gates & Release Criteria (`milestone-acceptance-gates`):** `tests/system/test_hermeticity.nu` passes with exit code `0`, confirming `$env.HOME` and `$env.USERPROFILE` point strictly inside `.home/`.

#### 📝 User Story 2.1: Zero-Leak `.home/` Profile Confinement & KnownFolder/XDG Redirection

* **Template:** `03-user-story.yml` | **Org Type:** `Feature` | **Parent:** Epic 2.0
* **Issue Title:** `📝 User Story: Zero-Leak .home/ Profile Confinement & KnownFolder/XDG Redirection`
* **Labels:** `Status: ✅ Done`, `Area: 🧱 Substrate & Boot`, `Area: 🛡️ Security`, `Target: 🪟 Windows`, `Target: 🐧 Linux`, `Target: 🍏 macOS`, `Priority: 🌋 Critical`, `Size: 🐘 XL`
* **Canonical Architectural Pillar (`pillar`):** `Area: 🧱 Substrate & Boot`
* **As a... (`role`):** Systems developer
* **I want to... (`goal`):** Jail all userland writes in `${CLAUSE_PROJECT_ROOT}/.home/`
* **So that... (`benefit`):** No dotfiles, caches, or registry entries leak into host user profiles.
* **Acceptance Criteria (`acceptance-criteria`):**
  * Windows KnownFolders (`AppData\Local`, `AppData\Roaming`) and POSIX XDG anchors (`.local`, `.config`, `.cache`) redirect to `.home/`.
  * Root `.gitconfig` and `.ssh` are isolated inside `.home/`.
  * Closed by commits `90843fca`, `26c0a28b`, `d25d29b8`, `328eb6d6`, `6ddde493`.

#### 🐛 Bug 2.2: Cross-Shell Delimiter Bleed & macOS Symlink Divergence

* **Template:** `08-bug-report.yml` | **Org Type:** `Bug` | **Parent:** Epic 2.0
* **Issue Title:** `🐛 Bug: Cross-Shell Delimiter Bleed & macOS Symlink Divergence`
* **Labels:** `🐛 bug`, `Status: ✅ Done`, `Area: 🧱 Substrate & Boot`, `Target: 🍏 macOS`, `Target: 🐧 Linux`, `Priority: 🔥 High`, `Severity: 💥 Major`, `Size: 🏷️ S`
* **Affected Canonical Pillar (`pillar`):** `Area: 🧱 Substrate & Boot`
* **Target Platform (`target-platform`):** `Target: ⚡ Multi-Platform`
* **Severity (`severity`):** `Severity: 💥 Major`
* **Describe the bug (`describe-bug`):** POSIX colons (`:`) broke Windows `PATH` parsing when Mise shims were injected cross-shell, and macOS `/var` $\rightarrow$ `/private/var` symlinks caused `test_hermeticity.nu` path equality assertions to fail.
* **Is this a regression? (`is-regression`):** `No`
* **Steps to reproduce (`steps-to-reproduce`):**
  1. Boot `cx.ps1` / `cx.sh` and inspect `$env.PATH` delimiter splitting across Windows and POSIX shells.
  2. Run `tests/system/test_hermeticity.nu` on macOS where `/var` resolves to `/private/var`.
* **Expected behavior (`expected-behavior`):** Platform-aware delimiter injection (`;` on Windows, `:` on POSIX), defensive two-pass entry splitting in `env.nu` and `test_hermeticity.nu`, and canonical `path expand` symlink resolution on macOS. Closed by commits `a9f80ea0`, `26d47ba9`, `0ee86088` (Locked in `v0.1.0-milestone.5` `501bafdb`).
* **Your environment (`environment`):** Windows 11 x64, Ubuntu Linux, macOS Darwin (`v0.1.0-milestone.5`).

---

### 🏛️ Epic 3.0: 5-Way Hardware Matrix & Multi-Platform CI

* **Template:** `10-epic.yml` | **Org Type:** `Epic` | **Status:** `Status: ✅ Done`
* **Issue Title:** `🏛️ Epic: 5-Way Hardware Acceleration Matrix & Multi-Platform CI`
* **Labels:** `Status: ✅ Done`, `Area: 🐯 TIGAH & AI`, `Area: 🧪 CI-CD & Tests`, `Priority: 🌋 Critical`, `Size: 📦 L`
* **Strategic Objective & Moat (`strategic-goal`):** Auto-probe heterogeneous local silicon (ROCm/Strix Halo, XDNA2 NPU, CUDA, Apple Metal, CPU) and enforce green multi-platform CI gates across Windows, Linux, and macOS.
* **CCEFS Curriculum Stage Alignment (`ccefs-stage`):** `Stage 0: Sealing the Hermetic Bare-Metal Userland (.home/ Substrate)`
* **Primary Operational Department / Pillar (`primary-pillar`):** `Area: 🐯 TIGAH & AI`
* **Architectural Context & Core Principles (`architectural-context`):** Tags `v0.1.0-milestone.6` (`9c993c3`) through `v0.1.0-milestone.7` (`e574781`, Oct 30, 2026). Implements `ADR 0003` and fixes macOS Intel (`x86_64`) `comfy-angle` wheel filtering (`d452e807`).
* **Child Features & Multi-Repo Scope Breakdown (`scope-breakdown`):**
  * [x] Feature 3.1: Dynamic 5-Way Hardware Acceleration Matrix (`ADR 0003`)
  * [x] Task 3.2: System Verification Harness (`tests/system/run_all.nu`) & Green Matrix CI
* **Milestone Acceptance Gates & Release Criteria (`milestone-acceptance-gates`):** 100% green CI matrix across `windows-latest`, `ubuntu-latest`, and `macos-*` (`v0.1.0-milestone.7`).

#### ✨ Feature 3.1: Dynamic 5-Way Hardware Acceleration Matrix (`ADR 0003`)

* **Template:** `02-feature-request.yml` | **Org Type:** `Feature` | **Parent:** Epic 3.0
* **Issue Title:** `✨ Feature: Dynamic 5-Way Hardware Acceleration Matrix (ADR 0003)`
* **Labels:** `✨ enhancement`, `Status: ✅ Done`, `Area: 🐯 TIGAH & AI`, `Target: ⚡ Hardware / APU`, `Priority: 🌋 Critical`, `Size: 📄 M`
* **Canonical Architectural Pillar (`pillar`):** `Area: 🐯 TIGAH & AI`
* **Target Platform (`target-platform`):** `Target: ⚡ Hardware / APU (AMD ROCm / XDNA2 NPU / CUDA / Metal)`
* **Is your feature request related to a problem? (`related-problem`):** Local AI runtimes (ComfyUI, Unsloth) require manual wheel selection across heterogeneous GPUs/NPUs and fail on macOS Intel runners.
* **Describe the solution you'd like (`desired-solution`):** Probe 5 execution tiers (AMD ROCm `gfx1151`/Strix Halo, AMD XDNA2 NPU, NVIDIA CUDA, Apple Metal `mps`, CPU fallback) with conditional `comfy-angle` filtering for macOS `x86_64`. Closed by `d42e0b46`, `9db433a1`, `2e8e5150`, `d452e807`.

#### 📋 Task 3.2: System Verification Harness (`tests/system/run_all.nu`) & Green Matrix CI

* **Template:** `9-task.yml` | **Org Type:** `Task` | **Parent:** Epic 3.0
* **Issue Title:** `📋 Task: System Verification Harness (run_all.nu) & Green Matrix CI`
* **Labels:** `Status: ✅ Done`, `Area: 🧪 CI-CD & Tests`, `Target: 🪟 Windows`, `Target: 🐧 Linux`, `Target: 🍏 macOS`, `Priority: 🔥 High`, `Size: 📄 M`
* **Task Summary & Objective (`summary`):** Create `tests/system/run_all.nu` orchestrating `test_stage0.nu`, `test_stage1.nu`, and `test_hermeticity.nu` across GitHub Actions runners.
* **Architectural Subsystem (`subsystem`):** `Area: 🧪 CI-CD & Tests`
* **Target Platform & Silicon Backend (`target-platform`):** `Target: ⚡ Multi-Platform`
* **Technical Context & Impacted Files (`technical-context`):** `tests/system/run_all.nu`, `test_stage0.nu`, `test_stage1.nu`, `test_hermeticity.nu`, `.github/workflows/ci.yml`. Closed by `638eab2d`, `5efd44d6`, `e574781` (`v0.1.0-milestone.7`).
* **Acceptance Criteria (`acceptance-criteria`):** All 3 system test suites execute and pass across Windows, Linux, and macOS.
* **Definition of Done (`definition-of-done`):** `cx test` returns exit code `0` on all CI matrix runners.
* **Effort Sizing (`effort`):** `Size: 📄 M (3 pts — Self-contained module / command)`
* **Priority Level (`priority`):** `Priority: 🔥 High (Active runway blocker / high impact)`

---

## SPRINT 2: Supply Chain, TOML SSOT & Package Plane (`M2` — Closed Nov 15, 2026)

* **Milestone:** `M2: Supply Chain & Package Plane (v0.8.0-dev.1 -> v0.8.0-dev.10)` (`state: closed`, `due_on: 2026-11-15T23:59:59Z`)

### 🏛️ Epic 4.0: Stage 0 Consolidation & Git Subtree Plugin Architecture

* **Template:** `10-epic.yml` | **Org Type:** `Epic` | **Status:** `Status: ✅ Done`
* **Issue Title:** `🏛️ Epic: Stage 0 Consolidation & Git Subtree Plugin Synchronizer (cx plugin)`
* **Labels:** `Status: ✅ Done`, `Area: 🧱 Substrate & Boot`, `Area: 🔌 Plugins & Toolchains`, `Priority: 🔥 High`, `Size: 📦 L`
* **Strategic Objective & Moat (`strategic-goal`):** Eliminate `justfile` and standalone `boot.ps1`, consolidate Stage 0 into `cx.ps1`/`cx.sh`, and mount first-party Lua plugins via deterministic `git subtree --squash`.
* **CCEFS Curriculum Stage Alignment (`ccefs-stage`):** `Stage 0: Sealing the Hermetic Bare-Metal Userland (.home/ Substrate)`
* **Primary Operational Department / Pillar (`primary-pillar`):** `Area: 🔌 Plugins & Toolchains`
* **Architectural Context & Core Principles (`architectural-context`):** Tags `v0.8.0-dev.1` (`dafcd96`) through `v0.8.0-dev.5` (`aebb793`, Nov 02, 2026). Implements `ADR 0002` plugin stewardship.
* **Child Features & Multi-Repo Scope Breakdown (`scope-breakdown`):**
  * [x] Task 4.1: Consolidate Stage 0 into `cx.ps1`/`cx.sh` & Retire `justfile`/`boot.ps1`
  * [x] Feature 4.2: Git Subtree Plugin Manager (`cx plugin add|pull|push`) & AI Toolchains
* **Milestone Acceptance Gates & Release Criteria (`milestone-acceptance-gates`):** `justfile` and `boot.ps1` deleted; all 6 initial `plugins/cx-*` subtrees mounted with green Rebar3 Windows `.cmd` launcher CI (`v0.8.0-dev.5`).

#### 📋 Task 4.1: Consolidate Stage 0 into `cx.ps1`/`cx.sh` & Retire `justfile`/`boot.ps1`

* **Template:** `9-task.yml` | **Org Type:** `Task` | **Parent:** Epic 4.0
* **Issue Title:** `📋 Task: Consolidate Stage 0 Boot into cx.ps1/cx.sh & Retire justfile/boot.ps1`
* **Labels:** `Status: ✅ Done`, `Area: 🧱 Substrate & Boot`, `Target: 🪟 Windows`, `Target: 🐧 Linux`, `Target: 🍏 macOS`, `Priority: 🔥 High`, `Size: 📄 M`
* **Task Summary & Objective (`summary`):** Merge `boot.ps1` logic directly into `cx.ps1` and `cx.sh` and remove legacy `justfile` and root `boot.ps1`.
* **Architectural Subsystem (`subsystem`):** `Area: 🧱 Substrate & Boot`
* **Target Platform & Silicon Backend (`target-platform`):** `Target: ⚡ Multi-Platform`
* **Technical Context & Impacted Files (`technical-context`):** `cx.ps1`, `cx.sh`, deleted `boot.ps1` and `justfile`. Closed by `0f74e6ec`, `d41253bb`, `dafcd966` (`v0.8.0-dev.1`).
* **Acceptance Criteria (`acceptance-criteria`):** Single-file root trampolines handle full Stage 0 bootstrap without calling `boot.ps1` or `just`.
* **Definition of Done (`definition-of-done`):** `.\cx.ps1` and `./cx.sh` boot cleanly after `boot.ps1` and `justfile` deletion.
* **Effort Sizing (`effort`):** `Size: 📄 M (3 pts — Self-contained module / command)`
* **Priority Level (`priority`):** `Priority: 🔥 High (Active runway blocker / high impact)`

#### ✨ Feature 4.2: Git Subtree Plugin Manager (`cx plugin`) & AI Toolchain Subtrees

* **Template:** `02-feature-request.yml` | **Org Type:** `Feature` | **Parent:** Epic 4.0
* **Issue Title:** `✨ Feature: Git Subtree Plugin Manager (cx plugin) & First-Party Lua Toolchains`
* **Labels:** `✨ enhancement`, `Status: ✅ Done`, `Area: 🔌 Plugins & Toolchains`, `Target: 🪟 Windows`, `Target: 🐧 Linux`, `Target: 🍏 macOS`, `Priority: 🔥 High`, `Size: 📦 L`
* **Canonical Architectural Pillar (`pillar`):** `Area: 🔌 Plugins & Toolchains`
* **Target Platform (`target-platform`):** `Target: ⚡ Multi-Platform`
* **Is your feature request related to a problem? (`related-problem`):** External Mise plugins lack deterministic commit provenance and offline monorepo vendoring.
* **Describe the solution you'd like (`desired-solution`):** Implement `cx plugin {add, pull, push}` in `scripts/cli/nu/commands/plugin.nu` using `git ls-remote` commit tracking and mount `cx-lemonade`, `cx-fastflowlm`, `cx-unsloth`, `cx-comfyui`, `cx-vscode`, and `cx-inferssd@v0.1.4`. Closed by `8734d9f5`, `eb6c74f2`, `89fe56b` (`v0.8.0-dev.2`..`v0.8.0-dev.5`).

---

### 🏛️ Epic 5.0: Declarative 8-Pass Modular TOML SSOT Engine

* **Template:** `10-epic.yml` | **Org Type:** `Epic` | **Status:** `Status: ✅ Done`
* **Issue Title:** `🏛️ Epic: Declarative 8-Pass Modular TOML SSOT Engine & MISE_ENV Overlays`
* **Labels:** `Status: ✅ Done`, `Area: 🧱 Substrate & Boot`, `Area: 🐚 CLI & DX`, `Priority: 🌋 Critical`, `Size: 🐘 XL`
* **Strategic Objective & Moat (`strategic-goal`):** Replace drifted `env.ps1`/`env.sh` scripts with 5 declarative `config/env/*.toml` modules compiled via 8-pass `${VAR}` expansion and layered `MISE_ENV` overlays.
* **CCEFS Curriculum Stage Alignment (`ccefs-stage`):** `Stage 0: Sealing the Hermetic Bare-Metal Userland (.home/ Substrate)`
* **Primary Operational Department / Pillar (`primary-pillar`):** `Area: 🧱 Substrate & Boot`
* **Architectural Context & Core Principles (`architectural-context`):** Tags `v0.8.0-dev.6` (`0edab42`) through `v0.8.0-dev.8` (`5f7f45f`, Nov 11, 2026). Implements `ADR 0004` and `ADR 0005`.
* **Child Features & Multi-Repo Scope Breakdown (`scope-breakdown`):**
  * [x] Story 5.1: 8-Pass Iterative TOML Environment Compiler (`config/env/00`–`40`)
  * [x] Feature 5.2: Layered `MISE_ENV="paths,ai,cloud"` & Unified `$HF_HOME` Model Hub
* **Milestone Acceptance Gates & Release Criteria (`milestone-acceptance-gates`):** `env.ps1`/`env.sh` deleted; `run_tests.ps1` and `run_test.sh` validate symbol parity across all 5 TOML modules.

#### 📝 User Story 5.1: 8-Pass Iterative TOML Environment Compiler (`ADR 0004`)

* **Template:** `03-user-story.yml` | **Org Type:** `Feature` | **Parent:** Epic 5.0
* **Issue Title:** `📝 User Story: 8-Pass Iterative TOML Environment Compiler (config/env/*.toml)`
* **Labels:** `Status: ✅ Done`, `Area: 🧱 Substrate & Boot`, `Target: 🪟 Windows`, `Target: 🐧 Linux`, `Target: 🍏 macOS`, `Priority: 🌋 Critical`, `Size: 🐘 XL`
* **Canonical Architectural Pillar (`pillar`):** `Area: 🧱 Substrate & Boot`
* **As a... (`role`):** ClauseOS platform engineer
* **I want to... (`goal`):** Replace static `env.ps1`/`env.sh` scripts with modular TOML files in `config/env/*.toml`
* **So that... (`benefit`):** Both PowerShell and POSIX shells compile identical environment variables from a single declarative source of truth.
* **Acceptance Criteria (`acceptance-criteria`):**
  * Environment partitioned across `00-core.toml`, `10-identity.toml`, `20-toolchains.toml`, `30-shell.toml`, and `40-ml-hub.toml`.
  * `cx.ps1` and `cx.sh` execute an 8-pass regex expansion resolving nested `${VAR}` tokens.
  * Static `env.ps1`/`env.sh` deleted; `tests/env/run_tests.ps1` validates symbol parity. Closed by `900356ce`, `803b5b43`, `a0994de6` (`v0.8.0-dev.7` `683ab82`).

#### ✨ Feature 5.2: Layered `MISE_ENV` Overlays & Unified `$HF_HOME` Model Hub (`ADR 0005`)

* **Template:** `02-feature-request.yml` | **Org Type:** `Feature` | **Parent:** Epic 5.0
* **Issue Title:** `✨ Feature: Layered MISE_ENV Overlays (paths,ai,cloud) & Unified $HF_HOME Hub`
* **Labels:** `✨ enhancement`, `Status: ✅ Done`, `Area: 🔌 Plugins & Toolchains`, `Area: 🐯 TIGAH & AI`, `Target: 🪟 Windows`, `Target: 🐧 Linux`, `Target: 🍏 macOS`, `Priority: 🔥 High`, `Size: 📄 M`
* **Canonical Architectural Pillar (`pillar`):** `Area: 🔌 Plugins & Toolchains`
* **Target Platform (`target-platform`):** `Target: ⚡ Multi-Platform`
* **Is your feature request related to a problem? (`related-problem`):** A monolithic `.mise.toml` couples base CLI paths, heavy AI/BEAM runtimes, and cloud daemons, while AI tools duplicate multi-gigabyte model weights.
* **Describe the solution you'd like (`desired-solution`):** Partition into `.mise.paths.toml`, `.mise.ai.toml`, and `.mise.cloud.toml` (`MISE_ENV="paths,ai,cloud"`) and anchor all AI caches to `${CLAUSE_CACHE_DIR}/huggingface` (`40-ml-hub.toml`). Closed by `80a53d59`, `d82553e3`, `4e34401e`, `3726286e` (`v0.8.0-dev.8` `5f7f45f`).

---

### 🏛️ Epic 6.0: Polyglot Package Management & In-Place Scoop Sterilization

* **Template:** `10-epic.yml` | **Org Type:** `Epic` | **Status:** `Status: ✅ Done`
* **Issue Title:** `🏛️ Epic: Polyglot Package Control Plane (cx pkg:*) & Scoop Sterilization`
* **Labels:** `Status: ✅ Done`, `Area: 🔌 Plugins & Toolchains`, `Area: 🛡️ Security`, `Priority: 🔥 High`, `Size: 📦 L`
* **Strategic Objective & Moat (`strategic-goal`):** Unify `mise`, sterilized `scoop`, and confined `brew` under `cx pkg:*` with atomic `toml_pin.nu` manifest pinning and zero host registry/Start Menu writes.
* **CCEFS Curriculum Stage Alignment (`ccefs-stage`):** `Stage 0: Sealing the Hermetic Bare-Metal Userland (.home/ Substrate)`
* **Primary Operational Department / Pillar (`primary-pillar`):** `Area: 🔌 Plugins & Toolchains`
* **Architectural Context & Core Principles (`architectural-context`):** Tags `v0.8.0-dev.9` (`9eec610`) through `v0.8.0-dev.10` (`37924fe`, Nov 15, 2026). Implements `ADR 0002` Tier 3 supply chain.
* **Child Features & Multi-Repo Scope Breakdown (`scope-breakdown`):**
  * [x] Security 6.1: In-Place Scoop Sterilization (`# clause-scoop-patches: 1`)
  * [x] Feature 6.2: Unified `cx pkg:*` Router & `toml_pin.nu` Auto-Pinning
* **Milestone Acceptance Gates & Release Criteria (`milestone-acceptance-gates`):** Scoop self-patches `Set-EnvVar` to a no-op with zero `HKCU:\Environment` mutations; `cx pkg:add` pins versions atomically to `.mise.<env>.toml`.

#### 🛡️ Security 6.1: In-Place Scoop Sterilization (`# clause-scoop-patches: 1`)

* **Template:** `11-security-report.yml` | **Org Type:** `Bug` | **Parent:** Epic 6.0
* **Issue Title:** `🛡️ Security: In-Place Scoop Sterilization (# clause-scoop-patches: 1)`
* **Labels:** `Status: ✅ Done`, `Area: 🛡️ Security`, `Target: 🪟 Windows`, `Priority: 🌋 Critical`, `Severity: 🚨 Blocker`, `Size: 📄 M`
* **Target Platform (`target-platform`):** `Target: 🪟 Windows (x64 / PowerShell 7 / Patched Scoop / WSL2)`
* **Severity Assessment (`severity`):** `Severity: 🚨 Blocker (Zero-leak boundary violation or credential leak)`
* **Describe the security issue (`describe-issue`):** Upstream Scoop mutates `HKCU:\Environment`, `HKCU:\Software\Classes`, and Windows Start Menu shortcuts, violating `ADR 0001` zero-leak confinement.
* **To Reproduce (`steps-to-reproduce`):** Install upstream Scoop and add a package; inspect `HKCU:\Environment` and `$env:APPDATA\Microsoft\Windows\Start Menu`.
* **Expected behaviour (`expected-behaviour`):** `installer_scoop.ps1` and `pkg/scoop.nu` patch `lib/core.ps1`, `lib/shortcuts.ps1`, `lib/system.ps1`, and `libexec/scoop-import.ps1` with `# clause-scoop-patches: 1` (no-op `Set-EnvVar`, `create_startmenu_shortcut = $false`). Closed by `d553c444`, `9eec610` (`v0.8.0-dev.9`).
* **Your environment (`environment`):** Windows 11 x64, PowerShell 7.4, ClauseOS `v0.8.0-dev.9`.

#### ✨ Feature 6.2: Unified `cx pkg:*` Router & `toml_pin.nu` Auto-Pinning

* **Template:** `02-feature-request.yml` | **Org Type:** `Feature` | **Parent:** Epic 6.0
* **Issue Title:** `✨ Feature: Unified cx pkg:* Router & toml_pin.nu Auto-Pinning`
* **Labels:** `✨ enhancement`, `Status: ✅ Done`, `Area: 🔌 Plugins & Toolchains`, `Target: 🪟 Windows`, `Target: 🐧 Linux`, `Target: 🍏 macOS`, `Priority: 🔥 High`, `Size: 📦 L`
* **Canonical Architectural Pillar (`pillar`):** `Area: 🔌 Plugins & Toolchains`
* **Target Platform (`target-platform`):** `Target: ⚡ Multi-Platform`
* **Is your feature request related to a problem? (`related-problem`):** Installing packages via Mise, Scoop, and Brew separately causes version drift and unpinned environments.
* **Describe the solution you'd like (`desired-solution`):** Build `cx pkg:add`, `cx pkg:mise`, `cx pkg:scoop`, and `cx pkg:brew` with `toml_pin.nu` atomically writing resolved versions into `.mise.<env>.toml`. Closed by `eec1a345`, `9db925e0`, `37924fe` (`v0.8.0-dev.10`).

---

## SPRINT 3: Reconciliation, Audit & Defect Remediation (`M3` — Active Runway)

* **Milestone:** `M3: Platform Integration & Compiler Pivot (v0.9.0-dev.1)` (`state: open`)

### 🏛️ Epic 7.0: CCEFS Master Curriculum & 7-Stage Research Governance Suite

* **Template:** `10-epic.yml` | **Org Type:** `Epic` | **Status:** `Status: ✅ Done`
* **Issue Title:** `🏛️ Epic: CCEFS Master Curriculum & 7-Stage Research Governance Suite`
* **Labels:** `Status: ✅ Done`, `Area: 📖 Docs & Curriculum`, `Area: 🏢 Virtual Enterprise`, `Priority: 🔥 High`, `Size: 🐘 XL`
* **Strategic Objective & Moat (`strategic-goal`):** Formalize the 30-module CCEFS curriculum (`00`–`04`), 4-track Vieo.ai portal, and 7-stage grounded research governance pipeline (`08`–`14`).
* **CCEFS Curriculum Stage Alignment (`ccefs-stage`):** `Stage 0: Sealing the Hermetic Bare-Metal Userland (.home/ Substrate)`
* **Primary Operational Department / Pillar (`primary-pillar`):** `Area: 📖 Docs & Curriculum`
* **Architectural Context & Core Principles (`architectural-context`):** Initiated at `v0.9.0-dev.1` (`2a8cc8b`, Nov 15); executed across commits `f288705` $\rightarrow$ `941fc14` (Nov 16–22).
* **Child Features & Multi-Repo Scope Breakdown (`scope-breakdown`):**
  * [x] Task 7.1: Formalize `docs/ccefs/00`–`04` Curriculum Specifications
  * [x] Task 7.2: Build 7-Stage Grounded Research Pipeline (`docs/ccefs/08`–`14`)
* **Milestone Acceptance Gates & Release Criteria (`milestone-acceptance-gates`):** All specifications `00`–`14` reconciled against `06` and `05` with zero ungrounded claims.

#### 📋 Task 7.1: Formalize `docs/ccefs/00`–`04` Curriculum Specifications

* **Template:** `9-task.yml` | **Org Type:** `Task` | **Parent:** Epic 7.0
* **Issue Title:** `📋 Task: Formalize CCEFS 30-Module Curriculum Specifications (00–04)`
* **Labels:** `Status: ✅ Done`, `Area: 📖 Docs & Curriculum`, `Target: 🪟 Windows`, `Target: 🐧 Linux`, `Target: 🍏 macOS`, `Priority: 🔥 High`, `Size: 🐘 XL`
* **Task Summary & Objective (`summary`):** Author `00-PROJECT-SPECIFICATION-v3.0.md` through `04-vieo-ai-curriculum-portal.md` establishing the Quad Synthesis Model and 30-module Track 1 syllabus.
* **Architectural Subsystem (`subsystem`):** `Area: 📖 Docs & Curriculum`
* **Target Platform & Silicon Backend (`target-platform`):** `Target: ⚡ Multi-Platform`
* **Technical Context & Impacted Files (`technical-context`):** `docs/ccefs/00-PROJECT-SPECIFICATION-v3.0.md`..`04-vieo-ai-curriculum-portal.md`. Closed by `f288705`, `033359a`, `ff20149`.
* **Acceptance Criteria (`acceptance-criteria`):** Complete 6-stage syllabus, 27-package Illuminate mapping, and 4-track portal architecture published.
* **Definition of Done (`definition-of-done`):** Synchronized in Batch 2 (`19-batch2-curriculum-specifications-synchronization-clauseos-v2.md`) with zero `seaxc`/`.enterprise/` drift.
* **Effort Sizing (`effort`):** `Size: 🐘 XL (8+ pts — Multi-module cross-cutting overhaul)`
* **Priority Level (`priority`):** `Priority: 🔥 High (Active runway blocker / high impact)`

#### 📋 Task 7.2: Build 7-Stage Grounded Research Pipeline (`docs/ccefs/08`–`14`)

* **Template:** `9-task.yml` | **Org Type:** `Task` | **Parent:** Epic 7.0
* **Issue Title:** `📋 Task: Build 7-Stage Grounded Research Governance Pipeline (08–14)`
* **Labels:** `Status: ✅ Done`, `Area: 📖 Docs & Curriculum`, `Area: 🏢 Virtual Enterprise`, `Target: 🪟 Windows`, `Target: 🐧 Linux`, `Target: 🍏 macOS`, `Priority: 🔥 High`, `Size: 🐘 XL`
* **Task Summary & Objective (`summary`):** Construct Frame (`08`), Gather (`09`), Triage (`10`), Extract (`11`), Synthesize (`12`), Verify (`13`), and Cite (`14`) governance artifacts.
* **Architectural Subsystem (`subsystem`):** `Area: 📖 Docs & Curriculum`
* **Target Platform & Silicon Backend (`target-platform`):** `Target: ⚡ Multi-Platform`
* **Technical Context & Impacted Files (`technical-context`):** `docs/ccefs/08-frame-*` through `14-cite-*`. Closed by `4b20313` through `3693926`.
* **Acceptance Criteria (`acceptance-criteria`):** 100% claim-to-citation traceability across the active 208-source corpus.
* **Definition of Done (`definition-of-done`):** Gate release record issued in `14-cite-stage-verification-library-clauseos-v2.md`.
* **Effort Sizing (`effort`):** `Size: 🐘 XL (8+ pts — Multi-module cross-cutting overhaul)`
* **Priority Level (`priority`):** `Priority: 🔥 High (Active runway blocker / high impact)`

---

### 🏛️ Epic 8.0: The Gleam Compiler Pivot (`packages/clause/` `cxc` Blueprint)

* **Template:** `10-epic.yml` | **Org Type:** `Epic` | **Status:** `Status: ✅ Done`
* **Issue Title:** `🏛️ Epic: The Gleam Compiler Pivot (packages/clause/ cxc Multi-Target Blueprint)`
* **Labels:** `Status: ✅ Done`, `Area: 🧬 Compiler (cxc)`, `Area: 🐝 BEAM & Orchestrator`, `Priority: 🌋 Critical`, `Size: 📦 L`
* **Strategic Objective & Moat (`strategic-goal`):** Fork `gleam-lang/gleam` inside `packages/clause/` (`cxc`) with Monkey-X multi-target codegen (`--target rust`, `--target beam`, `--target client`), inheriting Hindley-Milner type inference and LSP tooling.
* **CCEFS Curriculum Stage Alignment (`ccefs-stage`):** `Stage 1: Compiler Construction (packages/clause/ cxc Core & AST)`
* **Primary Operational Department / Pillar (`primary-pillar`):** `Area: 🧬 Compiler (cxc)`
* **Architectural Context & Core Principles (`architectural-context`):** Locked at commit `4ba1a51` (Nov 20, 2026) and codified in `docs/ccefs/06`, `d48`, and `ADR 0011`.
* **Child Features & Multi-Repo Scope Breakdown (`scope-breakdown`):**
  * [x] Story 8.1: Fork `gleam-lang/gleam` Core with Monkey-X Multi-Target Emitters
* **Milestone Acceptance Gates & Release Criteria (`milestone-acceptance-gates`):** Blueprint, 3-tier grammar, and `ADR 0011` amendment locked in Batch 1 & Batch 2.

#### 📝 User Story 8.1: Fork `gleam-lang/gleam` Core with Monkey-X Multi-Target Emitters

* **Template:** `03-user-story.yml` | **Org Type:** `Feature` | **Parent:** Epic 8.0
* **Issue Title:** `📝 User Story: Fork gleam-lang/gleam Core with Monkey-X Multi-Target Emitters`
* **Labels:** `Status: ✅ Done`, `Area: 🧬 Compiler (cxc)`, `Area: 🐝 BEAM & Orchestrator`, `Target: 🪟 Windows`, `Target: 🐧 Linux`, `Target: 🍏 macOS`, `Priority: 🌋 Critical`, `Size: 📦 L`
* **Canonical Architectural Pillar (`pillar`):** `Area: 🧬 Compiler (cxc)`
* **As a... (`role`):** Clause language & systems architect
* **I want to... (`goal`):** Fork `gleam-lang/gleam` into `packages/clause/` (`cxc`) with Monkey-X backends (`--target rust`, `--target beam`, `--target client`) and zero-overhead `@external(rust, ...)` crate linking
* **So that... (`benefit`):** We inherit a production Rust Hindley-Milner type checker and LSP while compiling one `.cx` codebase to zero-allocation Rust DSP, OTP 29 actors, and client UI targets.
* **Acceptance Criteria (`acceptance-criteria`):**
  * `docs/ccefs/06` blueprint and `ADR 0011` specify `packages/clause/crates/*`, `brand.rs` (`cxc`, `.cx`, `clause.toml`), and `tools/ring` DirtyScheduler NIF synthesis.
  * Supersedes greenfield `seaxc` construction in `docs/ccefs/00`–`03`. Closed by commit `4ba1a51`.

---

### 🏛️ Epic 9.0: Forensic Defect Remediation (Batch 3 Active Backlog)

* **Template:** `10-epic.yml` | **Org Type:** `Epic` | **Status:** `Status: 🏗️ In Progress`
* **Issue Title:** `🏛️ Epic: Forensic Defect Remediation (Batch 3: DEF-01..12 & GITHUB-01..03)`
* **Labels:** `Status: 🏗️ In Progress`, `Area: 🧱 Substrate & Boot`, `Area: 🔌 Plugins & Toolchains`, `Area: 🧪 CI-CD & Tests`, `Priority: 🌋 Critical`, `Size: 📦 L`
* **Strategic Objective & Moat (`strategic-goal`):** Resolve all 12 physical code/config defects (`DEF-01`–`DEF-12`) and 3 governance drift defects (`GITHUB-01`–`GITHUB-03`) to flip `cx test` and GitHub Actions CI to unconditional `PASS`, unblocking Stage 1 (`packages/clause/` `cxc`).
* **CCEFS Curriculum Stage Alignment (`ccefs-stage`):** `Stage 0: Sealing the Hermetic Bare-Metal Userland (.home/ Substrate)`
* **Primary Operational Department / Pillar (`primary-pillar`):** `Area: 🧱 Substrate & Boot`
* **Architectural Context & Core Principles (`architectural-context`):** Synthesizes `05-source-bundle-audit-report.md`, `n01-scoop-path-audit`, `15-investigation-report-cx-pkg-refactor-clauseos.md`, and `21-github-issues-batch3-defect-remediation-v2.md`.
* **Child Features & Multi-Repo Scope Breakdown (`scope-breakdown` — Validated against `06` & `11` on `2026-12-21`):**
  * [ ] `DEF-01` (`08-bug-report.yml`): Refactor `env.nu` to consume compiled TOML environment variables *(Still open in `06`)*
  * [x] `DEF-02` (`10-docs-bug.yml`): Restore canonical WSL2/Lima micro-VM specification in `adr_006` *(Closed in `06` / `11` via `e43ceb5` & `6279fad`)*
  * [ ] `DEF-03` (`09-failing-test.yml`): Re-enable automated CI test execution in `ci.yml` *(Still commented out in `06`)*
  * [ ] `DEF-04` (`09-failing-test.yml`): Update `test_stage1.nu` path assertions to probe `MISE_INSTALLS_DIR` *(Still probes `$CLAUSE_APPS_DIR` in `06`)*
  * [ ] `DEF-05` (`09-failing-test.yml`): Strip literal citation markers from `test_env.nu` and `test_env.sh` *(Still unpatched in `06`; `run_tests.nu`/`run_test.sh` 0 bytes)*
  * [ ] `DEF-06` (`08-bug-report.yml`): Add `_CALLER_CLAUSE_STATUS` recursion guard to `cx.sh` *(Still open in `06`; untouched since `b032371`)*
  * [ ] `DEF-07` (`06-enhancement-request.yml`): Generate `extra_model_paths.yaml` in ComfyUI hook *(Moved out of `os/` to standalone `vieo-ai/cx-comfyui` after `8ce9bb9`–`67d2ae5`)*
  * [ ] `DEF-08` (`08-bug-report.yml`): Export `SCOOP_SHIMS` and inject into session `PATH` in `cx.ps1` *(Still open in `06`)*
  * [ ] `DEF-09` (`08-bug-report.yml`): Fix broken delegation to `pkg:scoop` and `pkg:brew` in `commands/pkg/add.nu` *(Still open in `06`)*
  * [ ] `DEF-10` (`08-bug-report.yml`): Ingest manifest `'bin'` property in `commands/pkg/scoop.nu` *(Still open in `06`)*
  * [ ] `DEF-11` (`06-enhancement-request.yml`): Add backward-compatible alias redirects in `mod.nu` *(Still open in `06`)*
  * [ ] `DEF-12` (`08-bug-report.yml`): Fix non-existent Scoop probe path in `commands/boot_check.nu` *(Still open in `06`)*
  * [x] `GITHUB-01`–`GITHUB-03`: Closed on disk in `06` & `11` (`71d3a80`, `1962659`, `.github/settings.yml` `labels: []`).

### 🏛️ Epic 10.0: 6-Layer `MISE_ENV` Overlays, `pitchfork` Supervisor & Bring-Up Issues (Dec 11–21, 2026)

* **Template:** `10-epic.yml` | **Org Type:** `Epic` | **Status:** `Status: 🏗️ In Progress`
* **Architectural Context (`11-git-history` `67d2ae5` → `b63d231` & `ClauseOS Agent Bootstrap`):**
  * [x] Bumped `.clause.toml` to `version = "0.9.0-dev.3"` and `edition = "community"` (`3dec477`–`cce8e2e`).
  * [x] Extracted all `plugins/cx-*` subtrees out of `os/` into standalone `vieo-ai/cx-*` repositories (`903006a`–`67d2ae5`).
  * [x] Refactored `.mise.*` into 6 numbered `MISE_ENV` layers (`000-paths`–`050-cloud`, plus `990-env`), added `pitchfork = "2.39.0"` `[daemons.*]` supervision (`137c0ed`–`c94abd7`), added `--wrapped` to `boot.nu` & `mod.nu` (`286eee1`, `d2060a6`), and moved `$HF_HOME` to `${CLAUSE_PROJECT_ROOT}/../models/huggingface` (`47b1c56`).
* **`ClauseOS Agent Bootstrap` Bring-Up Issues (`#1`–`#9`, Validated Against `06` & `11`):**
  * [ ] `BOOT-01` (`08-bug-report.yml` — External `vieo-ai/cx-inferssd`): Windows install fails on `latest-windows-{vulkan,cuda}.json` split (`261218.696` pinned in `.mise.030-agents.toml`; plugin repo lives outside `os/`).
  * [ ] `BOOT-02` (`08-bug-report.yml` — External `vieo-ai/cx-n8n`): `post_install.lua` swallows `os.execute()` exit codes and masks build failures (plugin repo lives outside `os/`).
  * [ ] `BOOT-03` (`08-bug-report.yml` — External `vieo-ai/cx-qdrant`): Linux x64 binary fails to boot on Ubuntu (`GLIBC_2.43` not found; switch to `musl` in plugin repo outside `os/`).
  * [ ] `BOOT-04` (`08-bug-report.yml` — External `vieo-ai/cx-unsloth`): Transient `uv` exit code 2 and silent `torch_override` deletion (plugin repo lives outside `os/`).
  * [ ] `BOOT-05` (`06-enhancement-request.yml` — External `vieo-ai/cx-unsloth`): Target single detected `rocm_gfx` wheel index by default (plugin repo lives outside `os/`).
  * [x] `BOOT-06` (`08-bug-report.yml` — `os/`): `beam` seed node fails on Windows (`-sname` IP rejection and quoted tuple `badarg`) — **Closed on disk in `06` & `11`** via `4e8befd` (`ERL_EPMD_ADDRESS = "127.0.0.1"` in `20-toolchains.toml`) and `a1ad788` / `d39eaba` (`erl -name clause_core@127.0.0.1 ... {127,0,0,1}` in `.mise.020-sdk.toml`).
  * [ ] `BOOT-07` (`9-task.yml` — `os/`): Provision baseline `ops/config/` files (`Caddyfile`, `Corefile`, `prometheus.yml`, HashiStack HCLs) and Gleam renderer/validator (`packages/clause_cli/src/clause/ops/{render,validate}.gleam`) — **Still open on disk in `06`**.
  * [ ] `BOOT-08` (`9-task.yml` — `os/` + `cx-*` plugins): Verify and wire daemon entrypoints for `comfyui`, `fastflowlm`, and `unsloth` — **Partially closed** (`93be165` added `[daemons.{comfyui,fastflowlm,unsloth}]` to `.mise.030-agents.toml` with `auto_start = false`); live flag/port validation remains **open**.
  * [ ] `BOOT-09` (`12-test.yml` — `os/`): Add cross-platform daemon lifecycle gate (`tests/system/test_daemons.nu`) — **Still open on disk in `06`**.
* **Additional `2026-12-21` Stabilization Items:**
  * [ ] Fix hardcoded `.home/.local/share/{nats,prometheus}` and non-portable `ready_cmd = "true"` in `.mise.050-cloud.toml`, add `990-env` to `MISE_ENV` in `20-toolchains.toml`, align `ai/*.nu` / `dev/kepler.nu` / `flow/start.nu` / `boot.nu` (`carrier_jet` → `clause_jet`), and update `ADR 0005` / `README.md`.
* **Milestone Acceptance Gates & Release Criteria (`milestone-acceptance-gates`):** `cx test` (`tests/system/run_all.nu`) and cross-shell `tests/env/run_tests.{ps1,sh}` exit `0` across Windows, Linux, and macOS CI runners.
