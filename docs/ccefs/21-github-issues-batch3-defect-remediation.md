# ClauseOS Repository Master Issue Specifications (Batch 3 Defect Remediation — Form-Compliant v2)

**Artifact Designation:** `docs/ccefs/21-github-issues-batch3-defect-remediation.md`  
**Classification:** Track 1 CCEFS Toolchain Substrate & Repository Defect Registry  
**Governance Hierarchy:** Supreme Single Source of Truth (SSOT) Protocol (`06` $\rightarrow$ `05` $\rightarrow$ `00`–`04` $\rightarrow$ `a`–`t`)  
**Validation Status:** **100% Verified** against `.github/ISSUE_TEMPLATE/01–12*.yml`, `.github/settings.yml`, `06-clauseos-source-bundle.md` (`2026-12-21`, 145 files), and `11-git-history` (through `b63d231`)

---

## Executive Summary & Validation Guarantee

This v2 specification updates all **12 Subsystem Code & Configuration Defects (`DEF-01` through `DEF-12`)** and **3 Repository Governance Issues (`GITHUB-01` through `GITHUB-03`)** to be **100% schema-compliant** with the reorganized `.github/ISSUE_TEMPLATE/01–12*.yml` forms and the exact emoji-prefixed label taxonomy in `settings-v3.yml`.

### Remediations Applied vs. v1

1. **Exact `settings-v3.yml` Label Alignment:** Replaced all 82 un-emojified legacy labels (`bug`, `Status: Ready`, `Area: Substrate & Boot`, `Priority: Critical`, `Severity: Blocker`) with exact `settings-v3.yml` strings (`🐛 bug`, `Status: 🔖 Ready`, `Area: 🧱 Substrate & Boot`, `Priority: 🌋 Critical`, `Severity: 🚨 Blocker`).
2. **Template & Org Issue `type:` Binding:** Bound every issue to its canonical `01`–`12` form (`08-bug-report.yml`, `09-failing-test.yml`, `10-docs-bug.yml`, `06-enhancement-request.yml`, `11-security-report.yml`) and declared its native GitHub Organization `type:` (`Bug` or `Feature`).
3. **Emoji Title Prefixes:** Updated all titles from bracketed `[Bug]:` / `[Enhancement]:` / `[Docs]:` / `[Security]:` to match each form's `title:` schema (`🐛 Bug:`, `💥 Failing Test:`, `📚 Docs:`, `✨➕ Enhancement:`, `🛡️ Security:`).
4. **100% Required Form Fields Populated:** Populated every `validations: required: true` field (`pillar`, `target-platform`, `severity`, `is-regression`, `environment`, `doc-tier`, `failing-tests`, `failure-output`, etc.) so every issue can be filed cleanly without schema gaps.

### Board Status Reconciliation (Validated Against `06` & `11` on `2026-12-21`)

* **Closed on Disk (`4` items):** `DEF-02` (`e43ceb5` / `6279fad`), `GITHUB-01` (`71d3a80`), `GITHUB-02` (`1962659`), and `GITHUB-03` (`.github/settings.yml` `labels: []`).
* **Moved Out of `os/` Monorepo (`1` item):** `DEF-07` (`cx-comfyui` `extra_model_paths.yaml`) moved to standalone `vieo-ai/cx-comfyui` after plugin extraction (`8ce9bb9`–`67d2ae5`). Note: `$HF_HOME` is now `${CLAUSE_PROJECT_ROOT}/../models/huggingface` (`47b1c56`).
* **Verified Still Open on Disk in `06` (`10` items):** `DEF-01`, `DEF-03`, `DEF-04`, `DEF-05`, `DEF-06`, `DEF-08`, `DEF-09`, `DEF-10`, `DEF-11`, and `DEF-12` remain unpatched in `06-clauseos-source-bundle.md` (`v0.9.0-dev.3`).

---

## Issue Registry Index

| Issue ID | Form Template | Org `type:` | Canonical Issue Title | Exact `settings-v3.yml` Labels | Milestone |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **`DEF-01`** | `08-bug-report.yml` | `Bug` | `🐛 Bug: Refactor env.nu to consume compiled TOML environment variables` | `🐛 bug`, `Area: 🧱 Substrate & Boot`, `Target: ⚡ Multi-Platform`, `Priority: 🌋 Critical`, `Severity: 🚨 Blocker`, `Status: 🔖 Ready` | `M3 (v0.9.0-dev.1)` |
| **`DEF-02`** | `10-docs-bug.yml` | `Bug` | `📚 Docs: Restore canonical WSL2/Lima micro-VM specification in adr_006` | `📚 documentation`, `Area: 📖 Docs & Curriculum`, `Area: ☁️ Infra & MaaS`, `Priority: 🌋 Critical`, `Severity: 🚨 Blocker`, `Status: ✅ Done` | `M3 (v0.9.0-dev.1)` |
| **`DEF-03`** | `09-failing-test.yml` | `Bug` | `💥 Failing Test: Re-enable automated CI test execution in ci.yml` | `Area: 🧪 CI-CD & Tests`, `Priority: 🌋 Critical`, `Severity: 🚨 Blocker`, `Status: 🔖 Ready` | `M3 (v0.9.0-dev.1)` |
| **`DEF-04`** | `09-failing-test.yml` | `Bug` | `💥 Failing Test: Update test_stage1.nu path assertions to probe MISE_INSTALLS_DIR` | `Area: 🧪 CI-CD & Tests`, `Priority: 🔥 High`, `Severity: 💥 Major`, `Status: 🔖 Ready` | `M3 (v0.9.0-dev.1)` |
| **`DEF-05`** | `09-failing-test.yml` | `Bug` | `💥 Failing Test: Strip literal citation markers from test_env.nu and test_env.sh` | `Area: 🧪 CI-CD & Tests`, `Priority: 🔥 High`, `Severity: 💥 Major`, `Status: 🔖 Ready` | `M3 (v0.9.0-dev.1)` |
| **`DEF-06`** | `08-bug-report.yml` | `Bug` | `🐛 Bug: Add _CALLER_CLAUSE_STATUS recursion guard to POSIX bootloader cx.sh` | `🐛 bug`, `Target: 🐧 Linux`, `Target: 🍏 macOS`, `Area: 🧱 Substrate & Boot`, `Priority: ⚡ Medium`, `Severity: 💥 Major`, `Status: 🔖 Ready` | `M3 (v0.9.0-dev.1)` |
| **`DEF-07`** | `06-enhancement-request.yml` | `Feature` | `✨➕ Enhancement: Generate extra_model_paths.yaml in ComfyUI post-install hook` | `✨ enhancement`, `Area: 🐯 TIGAH & AI`, `Area: 🔌 Plugins & Toolchains`, `Priority: ⚡ Medium`, `Severity: ⚠️ Minor`, `Status: 🔖 Ready` *(Moved to `vieo-ai/cx-comfyui`)* | `M3 (v0.9.0-dev.1)` |
| **`DEF-08`** | `08-bug-report.yml` | `Bug` | `🐛 Bug: Export SCOOP_SHIMS and inject into session PATH in cx.ps1` | `🐛 bug`, `Target: 🪟 Windows`, `Area: 🧱 Substrate & Boot`, `Priority: 🔥 High`, `Severity: 💥 Major`, `Status: 🔖 Ready` | `M3 (v0.9.0-dev.1)` |
| **`DEF-09`** | `08-bug-report.yml` | `Bug` | `🐛 Bug: Fix broken delegation to pkg:scoop and pkg:brew in commands/pkg/add.nu` | `🐛 bug`, `Area: 🔌 Plugins & Toolchains`, `Priority: 🌋 Critical`, `Severity: 🚨 Blocker`, `Status: 🔖 Ready` | `M3 (v0.9.0-dev.1)` |
| **`DEF-10`** | `08-bug-report.yml` | `Bug` | `🐛 Bug: Ingest manifest 'bin' property for path pinning in commands/pkg/scoop.nu` | `🐛 bug`, `Target: 🪟 Windows`, `Area: 🔌 Plugins & Toolchains`, `Priority: 🔥 High`, `Severity: 💥 Major`, `Status: 🔖 Ready` | `M3 (v0.9.0-dev.1)` |
| **`DEF-11`** | `06-enhancement-request.yml` | `Feature` | `✨➕ Enhancement: Add backward-compatible alias redirects for package managers in mod.nu` | `✨ enhancement`, `Area: 🐚 CLI & DX`, `Priority: ⚡ Medium`, `Severity: ⚠️ Minor`, `Status: 🔖 Ready` | `M3 (v0.9.0-dev.1)` |
| **`DEF-12`** | `08-bug-report.yml` | `Bug` | `🐛 Bug: Fix non-existent Scoop probe path in commands/boot_check.nu` | `🐛 bug`, `Target: 🪟 Windows`, `Area: 🧱 Substrate & Boot`, `Priority: ☕ Low`, `Severity: ⚠️ Minor`, `Status: 🔖 Ready` | `M3 (v0.9.0-dev.1)` |
| **`GITHUB-01`** | `10-docs-bug.yml` | `Bug` | `📚 Docs: Synchronize subsystem checklist paths in PULL_REQUEST_TEMPLATE.md` | `📚 documentation`, `Area: 📖 Docs & Curriculum`, `Priority: ⚡ Medium`, `Severity: ⚠️ Minor`, `Status: ✅ Done` | `M3 (v0.9.0-dev.1)` |
| **`GITHUB-02`** | `11-security-report.yml` | `Bug` | `🛡️ Security: Update contact email in ISSUE_TEMPLATE/11-security-report.yml` | `Area: 🛡️ Security`, `Priority: 🔥 High`, `Severity: ⚠️ Minor`, `Status: ✅ Done` | `M3 (v0.9.0-dev.1)` |
| **`GITHUB-03`** | `10-docs-bug.yml` | `Bug` | `📚 Docs: Purge phantom enterprise directory from .github/settings.yml labels` | `📚 documentation`, `Area: 🏢 Virtual Enterprise`, `Priority: ☕ Low`, `Severity: 🔍 Trivial`, `Status: ✅ Done` | `M3 (v0.9.0-dev.1)` |

---

## Form-Compliant Issue Payloads

### Issue DEF-01: Refactor `env.nu` to Consume Compiled TOML Environment Variables

* **Template:** `08-bug-report.yml` | **Org Type:** `Bug` | **Milestone:** `M3: Platform Integration & Compiler Pivot (v0.9.0-dev.1)`
* **Issue Title:** `🐛 Bug: Refactor env.nu to consume compiled TOML environment variables`
* **Labels:** `🐛 bug`, `Area: 🧱 Substrate & Boot`, `Priority: 🌋 Critical`, `Severity: 🚨 Blocker`, `Status: 🔖 Ready`
* **Assignees:** `@mrpastewart`
* **Affected Canonical Pillar (`pillar`):** `Area: 🧱 Substrate & Boot`
* **Target Platform (`target-platform`):** `Target: ⚡ Multi-Platform`
* **Severity (`severity`):** `Severity: 🚨 Blocker`
* **Describe the bug (`describe-bug`):**  
  During Stage 0 boot, `cx.ps1` and `cx.sh` compile the 5 modular configuration files (`config/env/00-core.toml` through `40-ml-hub.toml`) via an 8-pass iterative symbol expansion algorithm and export the resulting environment variables directly into the session process. However, `scripts/cli/nu/config/env.nu` (Lines 1–85) still attempts to read a retired legacy `.env` file and indexes obsolete `WIN_*` keys (e.g., `WIN_LOCALAPPDATA`), halting Nushell boot on clean machines.
* **Is this a regression? (`is-regression`):** `Yes`
* **Steps to reproduce (`steps-to-reproduce`):**  
  1. Clone a fresh ClauseOS checkout without a legacy `.env` file.
  2. Run `.\cx.ps1` (Windows) or `./cx.sh` (Linux/macOS).
  3. Observe Nushell failing on `env.nu` missing `.env` / `WIN_*` key errors.
* **Expected behavior (`expected-behavior`):**  
  `scripts/cli/nu/config/env.nu` ingests existing session environment variables (`$env.CLAUSE_HOME`, `$env.CLAUSE_DATA_DIR`, `$env.CLAUSE_BIN_DIR`, `$env.CLAUSE_CACHE_DIR`, `$env.HF_HOME`) compiled from `config/env/*.toml`, and `cx test` (`tests/system/test_stage0.nu`) exits `0`.
* **Your environment (`environment`):**  
  * OS: Windows 11 x64 / Ubuntu 24.04 LTS / macOS 15 arm64
  * Shell: Nushell 0.116.1
  * ClauseOS Tag / SHA: `v0.9.0-dev.1` (`2a8cc8b`)
  * Hardware / APU: Multi-Platform

---

### Issue DEF-02: Restore Canonical WSL2/Lima Micro-VM Text in `adr_006`

* **Template:** `10-docs-bug.yml` | **Org Type:** `Bug` | **Milestone:** `M3: Platform Integration & Compiler Pivot (v0.9.0-dev.1)`
* **Issue Title:** `📚 Docs: Restore canonical WSL2/Lima micro-VM specification in adr_006`
* **Labels:** `📚 documentation`, `Area: 📖 Docs & Curriculum`, `Area: ☁️ Infra & MaaS`, `Priority: 🌋 Critical`, `Severity: 🚨 Blocker`, `Status: ✅ Done` *(Closed on disk in `06` via `e43ceb5` / `6279fad`)*
* **Assignees:** `@mrpastewart`
* **Affected Documentation Tier (`doc-tier`):** `Architecture Decision Records (docs/adr/adr_001–013)`
* **Describe the documentation issue (`describe-bug`):**  
  The physical file content of `docs/adr/adr_006-micro-instance-virtualization.md` in `06-clauseos-source-bundle.md` is a byte-for-byte duplicate of `ADR 005` (*Unified Model Storage & Ecosystem Cache Projection*). The architectural decision record governing `cx vm`, WSL2 bare-metal hypervisor bridges (`installer_wsl.ps1`), Lima macOS/Linux confinement, and rootless Podman/k3s execution is missing from the live ADR ledger.
* **File Path & Location (`steps-to-reproduce`):**  
  1. Open `docs/adr/adr_006-micro-instance-virtualization.md`
  2. Inspect lines 1–33 (matches `adr_005` verbatim).
* **Describe the solution you'd like (`desired-solution`):**  
  Replace the duplicated text with the canonical WSL2/Lima micro-VM specification staged in `batch1-surgical-diffs.patch`, explicitly detailing `installer_wsl.ps1`, `$LIMA_HOME`, and `cx vm {launch, exec, shell, list, stop, purge}`.

---

### Issue DEF-03: Re-Enable Automated CI Test Execution in `ci.yml`

* **Template:** `09-failing-test.yml` | **Org Type:** `Bug` | **Milestone:** `M3: Platform Integration & Compiler Pivot (v0.9.0-dev.1)`
* **Issue Title:** `💥 Failing Test: Re-enable automated CI test execution in ci.yml`
* **Labels:** `Area: 🧪 CI-CD & Tests`, `Priority: 🌋 Critical`, `Severity: 🚨 Blocker`, `Status: 🔖 Ready`
* **Assignees:** `@mrpastewart`
* **Affected Subsystem / Test Suite (`subsystem`):** `GitHub Actions Workflow (.github/workflows/)`
* **Target Platform & Runner Environment (`target-platform`):** `GitHub Actions CI (windows-latest)`
* **Failing Command, CI Job, or Assertion (`failing-tests`):**  
  `.github/workflows/ci.yml` lines 74 (`# run: ./cx.sh test`) and 84 (`# run: .\cx.ps1 test`)
* **Failure Log & Diagnostic Output (`failure-output`):**  

  ```text
  # Line 74: # run: ./cx.sh test
  # Line 84: # run: .\cx.ps1 test
  CI jobs report green without invoking tests/system/run_all.nu.
  ```

* **Root Cause Analysis / Expected Behavior (`reason-for-failure`):**  
  Uncomment lines 74 and 84 in `.github/workflows/ci.yml` so Ubuntu, Windows, and macOS CI runners execute `cx test` (`tests/system/run_all.nu`) and enforce exit code `0`.
* **Is this a regression? (`is-regression`):** `Yes`

---

### Issue DEF-04: Update `test_stage1.nu` Path Assertions to Probe `MISE_INSTALLS_DIR`

* **Template:** `09-failing-test.yml` | **Org Type:** `Bug` | **Milestone:** `M3: Platform Integration & Compiler Pivot (v0.9.0-dev.1)`
* **Issue Title:** `💥 Failing Test: Update test_stage1.nu path assertions to probe MISE_INSTALLS_DIR`
* **Labels:** `Area: 🧪 CI-CD & Tests`, `Priority: 🔥 High`, `Severity: 💥 Major`, `Status: 🔖 Ready`
* **Assignees:** `@mrpastewart`
* **Affected Subsystem / Test Suite (`subsystem`):** `Systems Verification Suite (tests/system/run_all.nu)`
* **Target Platform & Runner Environment (`target-platform`):** `Target: 🐧 Linux (x64 / arm64 - GNU / musl)`
* **Failing Command, CI Job, or Assertion (`failing-tests`):**  
  `nu tests/system/test_stage1.nu` (Lines 22–35)
* **Failure Log & Diagnostic Output (`failure-output`):**  

  ```text
  Asserts legacy $CLAUSE_APPS_DIR (.home/AppData/Local/Programs/apps/) instead of $env.MISE_INSTALLS_DIR.
  ```

* **Root Cause Analysis / Expected Behavior (`reason-for-failure`):**  
  Under `ADR 0002`, Mise installs runtimes (Erlang, Elixir, Gleam) into `$MISE_INSTALLS_DIR`. Update `test_stage1.nu` to probe `$env.MISE_INSTALLS_DIR` across `MISE_ENV="paths,ai,cloud"` and exit `0`.
* **Is this a regression? (`is-regression`):** `Yes`

---

### Issue DEF-05: Strip Literal Citation Markers from `test_env.nu` and `test_env.sh`

* **Template:** `09-failing-test.yml` | **Org Type:** `Bug` | **Milestone:** `M3: Platform Integration & Compiler Pivot (v0.9.0-dev.1)`
* **Issue Title:** `💥 Failing Test: Strip literal citation markers from test_env.nu and test_env.sh`
* **Labels:** `Area: 🧪 CI-CD & Tests`, `Priority: 🔥 High`, `Severity: 💥 Major`, `Status: 🔖 Ready`
* **Assignees:** `@mrpastewart`
* **Affected Subsystem / Test Suite (`subsystem`):** `Cross-Shell Environment Suite (tests/env/run_tests.ps1)`
* **Target Platform & Runner Environment (`target-platform`):** `Target: 🐧 Linux (x64 / arm64 - GNU / musl)`
* **Failing Command, CI Job, or Assertion (`failing-tests`):**  
  `./tests/env/test_env.sh` and `nu tests/env/test_env.nu`
* **Failure Log & Diagnostic Output (`failure-output`):**  

  ```text
  Syntax/parse errors caused by literal paste citation strings (e.g., [cite: 14], [cite: 18]) and dead config/env.{nu,sh} sourcing.
  ```

* **Root Cause Analysis / Expected Behavior (`reason-for-failure`):**  
  Strip all literal citation markers from `tests/env/test_env.nu` and `tests/env/test_env.sh` and validate variables compiled from `config/env/*.toml` so both scripts exit `0`.
* **Is this a regression? (`is-regression`):** `No`

---

### Issue DEF-06: Add `_CALLER_CLAUSE_STATUS` Nested Subshell Guard to `cx.sh`

* **Template:** `08-bug-report.yml` | **Org Type:** `Bug` | **Milestone:** `M3: Platform Integration & Compiler Pivot (v0.9.0-dev.1)`
* **Issue Title:** `🐛 Bug: Add _CALLER_CLAUSE_STATUS recursion guard to POSIX bootloader cx.sh`
* **Labels:** `🐛 bug`, `Target: 🐧 Linux`, `Target: 🍏 macOS`, `Area: 🧱 Substrate & Boot`, `Priority: ⚡ Medium`, `Severity: 💥 Major`, `Status: 🔖 Ready`
* **Assignees:** `@mrpastewart`
* **Affected Canonical Pillar (`pillar`):** `Area: 🧱 Substrate & Boot`
* **Target Platform (`target-platform`):** `Target: 🐧 Linux`
* **Severity (`severity`):** `Severity: 💥 Major`
* **Describe the bug (`describe-bug`):**  
  `cx.sh` (Lines 14–25) lacks the `_CALLER_CLAUSE_STATUS="online"` nested subshell check implemented in `cx.ps1`. Nested invocations (e.g., `cx pkg:add` calling `cx pkg:scoop`) re-run the full preflight validation sequence on POSIX systems.
* **Is this a regression? (`is-regression`):** `No`
* **Steps to reproduce (`steps-to-reproduce`):**  
  1. Boot `./cx.sh` on Linux or macOS.
  2. Run a nested `cx` subcommand.
  3. Observe redundant preflight re-initialization.
* **Expected behavior (`expected-behavior`):**  
  Mirror `cx.ps1`'s `_CALLER_CLAUSE_STATUS` fast-path guard in `cx.sh` so nested subshells preserve environment variables without recursive preflight execution.
* **Your environment (`environment`):**  
  * OS: Ubuntu 24.04 LTS / macOS 15 arm64
  * Shell: POSIX `sh` / `dash` / `bash`
  * ClauseOS Tag / SHA: `v0.9.0-dev.1` (`2a8cc8b`)

---

### Issue DEF-07: Generate `extra_model_paths.yaml` in ComfyUI Post-Install Hook

* **Template:** `06-enhancement-request.yml` | **Org Type:** `Feature` | **Milestone:** `M3: Platform Integration & Compiler Pivot (v0.9.0-dev.1)`
* **Issue Title:** `✨➕ Enhancement: Generate extra_model_paths.yaml in ComfyUI post-install hook`
* **Labels:** `✨ enhancement`, `Area: 🐯 TIGAH & AI`, `Area: 🔌 Plugins & Toolchains`, `Priority: ⚡ Medium`, `Severity: ⚠️ Minor`, `Status: 🔖 Ready`
* **Assignees:** `@mrpastewart`
* **Canonical Architectural Pillar (`pillar`):** `Area: 🐯 TIGAH & AI`
* **Target Platform (`target-platform`):** `Target: ⚡ Multi-Platform`
* **Is your enhancement request related to a problem? (`related-problem`):**  
  Under `ADR 0005`, all neural model weights reside in `$HF_HUB_CACHE` (`.home/.../cache/huggingface/hub`). ComfyUI defaults to its local `models/` directory because `plugins/cx-comfyui/hooks/post_install.lua` does not emit `extra_model_paths.yaml`, causing model discovery failures or multi-gigabyte duplication.
* **Describe the solution you'd like (`desired-solution`):**  
  Update `hooks/post_install.lua` in the standalone `vieo-ai/cx-comfyui` repository (plugins were extracted from `os/` in `8ce9bb9`–`67d2ae5`) to dynamically generate `extra_model_paths.yaml` inside ComfyUI's root directory, binding `checkpoints`, `unet`, `clip`, `vae`, and `loras` directly to `$HF_HUB_CACHE` (`${CLAUSE_PROJECT_ROOT}/../models/huggingface/hub` per `47b1c56`).

---

### Issue DEF-08: Export `SCOOP_SHIMS` and Inject into Session `PATH` in `cx.ps1`

* **Template:** `08-bug-report.yml` | **Org Type:** `Bug` | **Milestone:** `M3: Platform Integration & Compiler Pivot (v0.9.0-dev.1)`
* **Issue Title:** `🐛 Bug: Export SCOOP_SHIMS and inject into session PATH in cx.ps1`
* **Labels:** `🐛 bug`, `Target: 🪟 Windows`, `Area: 🧱 Substrate & Boot`, `Priority: 🔥 High`, `Severity: 💥 Major`, `Status: 🔖 Ready`
* **Assignees:** `@mrpastewart`
* **Affected Canonical Pillar (`pillar`):** `Area: 🧱 Substrate & Boot`
* **Target Platform (`target-platform`):** `Target: 🪟 Windows`
* **Severity (`severity`):** `Severity: 💥 Major`
* **Describe the bug (`describe-bug`):**  
  While `installer_scoop.ps1` neutralizes host registry writes via `# clause-scoop-patches: 1`, neither `config/env/20-toolchains.toml` nor `cx.ps1` exposes `$env:SCOOP\shims` on session `$env:PATH`. Scoop-installed tools (`jq`, `rg`, `curl`) reside on disk in `.home/.../toolchain/scoop/shims` but are unreachable from the shell (`n01-scoop-path-audit`).
* **Is this a regression? (`is-regression`):** `Yes`
* **Steps to reproduce (`steps-to-reproduce`):**  
  1. Run `.\cx.ps1` on Windows.
  2. Install a tool via Scoop and run `jq --version` or `rg --version`.
  3. Observe command-not-found failure.
* **Expected behavior (`expected-behavior`):**  
  Export `SCOOP_SHIMS = "${SCOOP}/shims"` in `config/env/20-toolchains.toml` and prepend `$env:SCOOP\shims` to `$env:PATH` in `cx.ps1` so Scoop CLI tools execute cleanly.
* **Your environment (`environment`):**  
  * OS: Windows 11 x64
  * Shell: PowerShell 7.4 / Nushell 0.116.1
  * ClauseOS Tag / SHA: `v0.9.0-dev.1` (`2a8cc8b`)

---

### Issue DEF-09: Fix Broken Backend Delegation in `commands/pkg/add.nu`

* **Template:** `08-bug-report.yml` | **Org Type:** `Bug` | **Milestone:** `M3: Platform Integration & Compiler Pivot (v0.9.0-dev.1)`
* **Issue Title:** `🐛 Bug: Fix broken delegation to pkg:scoop and pkg:brew in commands/pkg/add.nu`
* **Labels:** `🐛 bug`, `Area: 🔌 Plugins & Toolchains`, `Priority: 🌋 Critical`, `Severity: 🚨 Blocker`, `Status: 🔖 Ready`
* **Assignees:** `@mrpastewart`
* **Affected Canonical Pillar (`pillar`):** `Area: 🔌 Plugins & Toolchains`
* **Target Platform (`target-platform`):** `Target: ⚡ Multi-Platform`
* **Severity (`severity`):** `Severity: 🚨 Blocker`
* **Describe the bug (`describe-bug`):**  
  In `scripts/cli/nu/commands/pkg/add.nu` (Lines 26–39), the backend match block delegates to `^$nu_bin $mod_nu scoop install ...` and `brew install ...`. Because `mod.nu` resolves colon-namespaced subcommands, it fails with `Command [scoop] not found`, breaking `cx pkg:add` for Scoop and Brew backends.
* **Is this a regression? (`is-regression`):** `Yes`
* **Steps to reproduce (`steps-to-reproduce`):**  
  1. Run `cx pkg:add scoop:7zip` or `cx pkg:add brew:ripgrep`.
  2. Observe `Command [scoop] not found` router error.
* **Expected behavior (`expected-behavior`):**  
  Update lines 30, 32, 37, and 39 in `commands/pkg/add.nu` to invoke `pkg:scoop` and `pkg:brew` so `cx pkg:add` delegates and auto-pins cleanly.
* **Your environment (`environment`):**  
  * OS: Windows 11 x64 / Linux / macOS
  * Shell: Nushell 0.116.1
  * ClauseOS Tag / SHA: `v0.9.0-dev.1` (`2a8cc8b`)

---

### Issue DEF-10: Ingest Manifest `"bin"` Property in `commands/pkg/scoop.nu`

* **Template:** `08-bug-report.yml` | **Org Type:** `Bug` | **Milestone:** `M3: Platform Integration & Compiler Pivot (v0.9.0-dev.1)`
* **Issue Title:** `🐛 Bug: Ingest manifest 'bin' property for path pinning in commands/pkg/scoop.nu`
* **Labels:** `🐛 bug`, `Target: 🪟 Windows`, `Area: 🔌 Plugins & Toolchains`, `Priority: 🔥 High`, `Severity: 💥 Major`, `Status: 🔖 Ready`
* **Assignees:** `@mrpastewart`
* **Affected Canonical Pillar (`pillar`):** `Area: 🔌 Plugins & Toolchains`
* **Target Platform (`target-platform`):** `Target: 🪟 Windows`
* **Severity (`severity`):** `Severity: 💥 Major`
* **Describe the bug (`describe-bug`):**  
  In `scripts/cli/nu/commands/pkg/scoop.nu` (Lines 118–125), `$resolved_paths` only inspects `$manifest.env_add_path`. Over 95% of Scoop manifests declare executables under `"bin"` (strings, arrays, or nested arrays), leaving `env_add_path` empty and preventing `pin-bootstrap-pkg` from pinning binaries to `.mise.<env>.toml`.
* **Is this a regression? (`is-regression`):** `No`
* **Steps to reproduce (`steps-to-reproduce`):**  
  1. Install a standard Scoop package declaring `"bin"` (e.g., `jq` or `fd`).
  2. Inspect `.mise.paths.toml` `_.path`.
  3. Observe missing binary path entry.
* **Expected behavior (`expected-behavior`):**  
  Expand path extraction in `pkg/scoop.nu` to ingest both `env_add_path` and `"bin"` (string, list, and nested list forms) and pass them to `pin-bootstrap-pkg`.
* **Your environment (`environment`):**  
  * OS: Windows 11 x64
  * Shell: Nushell 0.116.1
  * ClauseOS Tag / SHA: `v0.9.0-dev.1` (`2a8cc8b`)

---

### Issue DEF-11: Add Backward-Compatible Alias Redirects in `mod.nu`

* **Template:** `06-enhancement-request.yml` | **Org Type:** `Feature` | **Milestone:** `M3: Platform Integration & Compiler Pivot (v0.9.0-dev.1)`
* **Issue Title:** `✨➕ Enhancement: Add backward-compatible alias redirects for package managers in mod.nu`
* **Labels:** `✨ enhancement`, `Area: 🐚 CLI & DX`, `Priority: ⚡ Medium`, `Severity: ⚠️ Minor`, `Status: 🔖 Ready`
* **Assignees:** `@mrpastewart`
* **Canonical Architectural Pillar (`pillar`):** `Area: 🐚 CLI & DX`
* **Target Platform (`target-platform`):** `Target: ⚡ Multi-Platform`
* **Is your enhancement request related to a problem? (`related-problem`):**  
  Host wrappers (`$LocalBin\scoop.cmd`) and developers typing flat commands (`cx scoop`, `cx brew`, `cx mise`, `cx add`) hit router errors because `resolve-command-script` in `scripts/cli/nu/mod.nu` only maps colons to subdirectories.
* **Describe the solution you'd like (`desired-solution`):**  
  Add a backward-compatible redirect table in `resolve-command-script` inside `scripts/cli/nu/mod.nu` mapping `["scoop", "brew", "mise", "add"]` to `commands/pkg/<cmd>.nu` so `cx scoop --help` routes transparently.

---

### Issue DEF-12: Fix Non-Existent Scoop Probe Path in `commands/boot_check.nu`

* **Template:** `08-bug-report.yml` | **Org Type:** `Bug` | **Milestone:** `M3: Platform Integration & Compiler Pivot (v0.9.0-dev.1)`
* **Issue Title:** `🐛 Bug: Fix non-existent Scoop probe path in commands/boot_check.nu`
* **Labels:** `🐛 bug`, `Target: 🪟 Windows`, `Area: 🧱 Substrate & Boot`, `Priority: ☕ Low`, `Severity: ⚠️ Minor`, `Status: 🔖 Ready`
* **Assignees:** `@mrpastewart`
* **Affected Canonical Pillar (`pillar`):** `Area: 🧱 Substrate & Boot`
* **Target Platform (`target-platform`):** `Target: 🪟 Windows`
* **Severity (`severity`):** `Severity: ⚠️ Minor`
* **Describe the bug (`describe-bug`):**  
  `scripts/cli/nu/commands/boot_check.nu` (Lines 11–15) probes `$root/.cache/toolchain/scoop/shims/scoop.ps1`. However, `installer_scoop.ps1` places `scoop.ps1` in `apps/scoop/current/bin/scoop.ps1` and generates `$LocalBin\scoop.cmd`, causing `cx boot:check` to report a false failure.
* **Is this a regression? (`is-regression`):** `No`
* **Steps to reproduce (`steps-to-reproduce`):**  
  1. Run `cx boot:check` on Windows after Scoop installation.
  2. Observe false failure on Scoop probe.
* **Expected behavior (`expected-behavior`):**  
  Probe `$root/.cache/toolchain/scoop/apps/scoop/current/bin/scoop.ps1` or `$env.CLAUSE_BIN_DIR/scoop.cmd` and report `[PASS] Scoop Package Substrate Online`.
* **Your environment (`environment`):**  
  * OS: Windows 11 x64
  * Shell: Nushell 0.116.1
  * ClauseOS Tag / SHA: `v0.9.0-dev.1` (`2a8cc8b`)

---

### Issue GITHUB-01: Synchronize Subsystem Checklist in `PULL_REQUEST_TEMPLATE.md`

* **Template:** `10-docs-bug.yml` | **Org Type:** `Bug` | **Milestone:** `M3: Platform Integration & Compiler Pivot (v0.9.0-dev.1)`
* **Issue Title:** `📚 Docs: Synchronize subsystem checklist paths in PULL_REQUEST_TEMPLATE.md`
* **Labels:** `📚 documentation`, `Area: 📖 Docs & Curriculum`, `Priority: ⚡ Medium`, `Severity: ⚠️ Minor`, `Status: ✅ Done`
* **Assignees:** `@mrpastewart`
* **Affected Documentation Tier (`doc-tier`):** `GitHub Governance (.github/CONTRIBUTING.md / templates / settings.yml)`
* **Describe the documentation issue (`describe-bug`):**  
  `.github/PULL_REQUEST_TEMPLATE.md` (Lines 21–25) in `06` references retired paths (`compiler/seaxc/`, `packages/clause_cli/`, `packages/carrier_jet/`, `services/orchestrator/`, and `.enterprise/`).
* **File Path & Location (`steps-to-reproduce`):**  
  1. Open `.github/PULL_REQUEST_TEMPLATE.md`
  2. Inspect lines 21–25.
* **Describe the solution you'd like (`desired-solution`):**  
  Align checkboxes 1:1 with the 12 `Area:` pillars in `settings-v3.yml`, referencing `packages/clause/` (`cxc`), `packages/clause_jet/`, `crates/clause-pulumi/`, `apm.yml`, and `.apm/`. *(Closed on disk in `06` via `71d3a80`).*

---

### Issue GITHUB-02: Update Contact Email in `ISSUE_TEMPLATE/11-security-report.yml`

* **Template:** `11-security-report.yml` | **Org Type:** `Bug` | **Milestone:** `M3: Platform Integration & Compiler Pivot (v0.9.0-dev.1)`
* **Issue Title:** `🛡️ Security: Update contact email in ISSUE_TEMPLATE/11-security-report.yml`
* **Labels:** `Area: 🛡️ Security`, `Priority: 🔥 High`, `Severity: ⚠️ Minor`, `Status: ✅ Done`
* **Assignees:** `@mrpastewart`
* **Target Platform (`target-platform`):** `Target: ⚡ Multi-Platform`
* **Severity Assessment (`severity`):** `Severity: ⚠️ Minor`
* **Describe the security issue (`describe-issue`):**  
  `.github/ISSUE_TEMPLATE/6-security-report.yml` (reorganized as `11-security-report.yml`) contained an unscrubbed personal email (`jgracia9988@gmail.com`) in its disclosure instructions, contradicting `.github/SECURITY.md`.
* **To Reproduce (`steps-to-reproduce`):**  
  1. Open `.github/ISSUE_TEMPLATE/6-security-report.yml` in `06`.
  2. Inspect lines 31 and 72.
* **Expected behaviour (`expected-behaviour`):**  
  Direct confidential security disclosures to `security@vieo.ai`. *(Closed on disk in `06` via `1962659` / `aa9731c`).*
* **Your environment (`environment`):**  
  * OS: Multi-Platform Repository Governance
  * ClauseOS Tag / SHA: `v0.9.0-dev.1` (`2a8cc8b`)

---

### Issue GITHUB-03: Purge Phantom Enterprise Directory from `.github/settings.yml` Labels

* **Template:** `10-docs-bug.yml` | **Org Type:** `Bug` | **Milestone:** `M3: Platform Integration & Compiler Pivot (v0.9.0-dev.1)`
* **Issue Title:** `📚 Docs: Purge phantom enterprise directory from .github/settings.yml labels`
* **Labels:** `📚 documentation`, `Area: 🏢 Virtual Enterprise`, `Priority: ☕ Low`, `Severity: 🔍 Trivial`, `Status: ✅ Done`
* **Assignees:** `@mrpastewart`
* **Affected Documentation Tier (`doc-tier`):** `GitHub Governance (.github/CONTRIBUTING.md / templates / settings.yml)`
* **Describe the documentation issue (`describe-bug`):**  
  `.github/settings.yml` referenced the retired `.enterprise/` directory in the description of `Area: Virtual Enterprise`.
* **File Path & Location (`steps-to-reproduce`):**  
  1. Open `.github/settings.yml` in `06`.
  2. Inspect the `Area: Virtual Enterprise` label description.
* **Describe the solution you'd like (`desired-solution`):**  
  Update the description to reference root `apm.yml`, `.apm/` packages, MCP/A2A protocols, and harness projection. *(Closed on disk in `06`: `.github/settings.yml` now sets `labels: []`).*
