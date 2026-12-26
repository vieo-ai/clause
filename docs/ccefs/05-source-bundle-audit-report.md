# ClauseOS Source Bundle & Notebook Forensic Audit Report (v2)

**Audit Scope:** `06-clauseos-source-bundle.md` (`v0.9.0-dev.3`, 145 tracked files, synchronized through commit `b63d231` in `11-git-history`), cross-referenced against `05-source-bundle-audit-report.md` (`v0.9.0-dev.1` baseline), `ClauseOS Agent Bootstrap` (`#1`–`#9`), `Git History Reconstruction`, and `11a-tag-history`.

---

## 1. Executive Summary

* **Core Stage 0 Hermetic Substrate (`cx.bat`, `cx.ps1`, `cx.sh`, `config/env/*.toml`, `installer_scoop.ps1`, `installer_brew.sh`):** **Strong & Production-Grade.** The 8-pass symbol expansion TOML SSOT compiler (`00-core.toml`–`40-ml-hub.toml`), host hygiene redlines, in-place sterilized Scoop (`# clause-scoop-patches: 1` + `HKCU\Environment\Path` snapshot/restore), and confined Homebrew accurately implement `ADR 0001`–`0004`.
* **Declarative Overlay & Supervisor Evolution (`v0.9.0-dev.1` $\rightarrow$ `v0.9.0-dev.3`):** Between Dec 11 and Dec 21, 2026 (`67d2ae5` $\rightarrow$ `b63d231`), ClauseOS extracted all `plugins/cx-*` subtrees into standalone `vieo-ai/cx-*` repositories (`8ce9bb9`–`67d2ae5`), refactored `.mise.*` into 6 numbered `MISE_ENV` layers (`000-paths`–`050-cloud`, plus `990-env`), integrated `pitchfork = "2.39.0"` `[daemons.*]` supervision (`137c0ed`–`c94abd7`), and moved `$HF_HOME` to `${CLAUSE_PROJECT_ROOT}/../models/huggingface` (`47b1c56`).
* **Reconciled Defect & Drift Posture:**
  * **4 original defects/governance items are CLOSED on disk** (`DEF-02`, `GITHUB-01`, `GITHUB-02`, `GITHUB-03`).
  * **1 original enhancement moved out of `os/`** (`DEF-07` $\rightarrow$ standalone `vieo-ai/cx-comfyui`).
  * **10 Batch 3 monorepo defects remain OPEN on disk in `06`** (`DEF-01`, `DEF-03`–`DEF-06`, `DEF-08`–`DEF-12`).
  * **3 new `v0.9.0-dev.3` regression clusters** were introduced by the Dec 18–21 overlay/daemon refactor (`.mise.050-cloud.toml` non-portable paths/missing `ops/config/`, unwired `990-env` in `20-toolchains.toml`, and stale `ai/*.nu` / `dev/kepler.nu` / `flow/start.nu` / `boot.nu` wrappers).
  * **9 `ClauseOS Agent Bootstrap` bring-up issues (`BOOT-01`–`BOOT-09`):** `BOOT-06` is **closed on disk**, `BOOT-08` is **partially closed** (daemon blocks added, live validation open), `BOOT-07` and `BOOT-09` remain **open in `os/`**, and `BOOT-01`–`BOOT-05` live in external `vieo-ai/cx-*` plugin repos.

---

## 2. Reconciliation of Batch 3 Baseline Findings (`DEF-01`–`DEF-12` & `GITHUB-01`–`GITHUB-03`)

### 2.1 Closed on Disk in `06` & `11-git-history` (4 Items)

| ID | Target File(s) | Closing Proof in `06` & `11-git-history` |
| :--- | :--- | :--- |
| **`DEF-02`** | `docs/adr/adr_006-micro-instance-virtualization.md` | Canonical WSL2/Lima micro-VM specification restored in commit `e43ceb5` (`2026-11-23`) and marked done in `6279fad` / `ca1cddb` (`2026-12-11`). |
| **`GITHUB-01`** | `.github/PULL_REQUEST_TEMPLATE.md` | Synchronized in `71d3a80` (`2026-12-07`) to reference `packages/clause/` (`cxc`), `packages/clause_jet/`, `crates/clause-pulumi/`, `apm.yml`, and `.apm/`. |
| **`GITHUB-02`** | `.github/ISSUE_TEMPLATE/11-security-report.yml` | Personal email replaced with `security@vieo.ai` in `1962659` (`2026-11-24`) and `aa9731c` (`2026-12-07`). |
| **`GITHUB-03`** | `.github/settings.yml` | Phantom `.enterprise/` label description purged; `.github/settings.yml` now declares `labels: []` in `06`. |

### 2.2 Moved Out of `os/` Monorepo (1 Item)

* **`DEF-07` (`extra_model_paths.yaml` in ComfyUI `post_install.lua`):** All `plugins/cx-*` subtrees were removed from `os/` in `8ce9bb9`–`67d2ae5`. This enhancement remains open on the standalone **`vieo-ai/cx-comfyui`** repository and must point `base_path` to `$HF_HOME` (`${CLAUSE_PROJECT_ROOT}/../models/huggingface` per `47b1c56`).

### 2.3 Verified Still Open on Disk in `06` (10 Items)

| ID | Severity | Location in `06` | Verified State on Disk (`2026-12-21`) & Required Fix |
| :--- | :--- | :--- | :--- |
| **`DEF-01`** | **CRITICAL** | `scripts/cli/nu/config/env.nu` | Still parses retired `.env` and indexes missing `WIN_*` / `POSIX_*` keys. Refactor to consume compiled `config/env/*.toml` vars exported by `cx.ps1`/`cx.sh`. |
| **`DEF-03`** | **CRITICAL** | `.github/workflows/ci.yml` | `# ./cx.sh test` (line 74) and `# .\cx.ps1 test` (line 84) remain commented out. Uncomment both to restore automated CI gating. |
| **`DEF-04`** | **MAJOR** | `tests/system/test_stage1.nu` | Still probes legacy `$CLAUSE_APPS_DIR` instead of `$MISE_INSTALLS_DIR`. Update assertions to probe `$MISE_INSTALLS_DIR`. |
| **`DEF-05`** | **MAJOR** | `tests/env/test_env.{nu,ps1,sh}`, `run_tests.nu`, `run_test.sh` | `test_env.nu` and `test_env.sh` retain literal `[cite: ...]` strings; `test_env.ps1`/`test_env.sh` source deleted `env.ps1`/`env.sh`; `run_tests.nu` and `run_test.sh` are 0-byte. |
| **`DEF-06`** | **MAJOR** | `cx.sh` | Untouched since Nov 14 (`b032371`); lacks `_CALLER_CLAUSE_STATUS` recursion guard. Mirror `cx.ps1`'s `_CALLER_CLAUSE_STATUS="online"` check. |
| **`DEF-08`** | **MAJOR** | `config/env/20-toolchains.toml`, `cx.ps1` | `SCOOP_SHIMS` / `$env:SCOOP\shims` is still omitted from session `PATH`. Export `SCOOP_SHIMS` in `20-toolchains.toml` and prepend in `cx.ps1`. |
| **`DEF-09`** | **CRITICAL** | `scripts/cli/nu/commands/pkg/add.nu` | Delegates to bare `scoop` and `brew` instead of `pkg:scoop` and `pkg:brew`, breaking `cx pkg:add`. |
| **`DEF-10`** | **MAJOR** | `scripts/cli/nu/commands/pkg/scoop.nu` | Parses only `env_add_path` and ignores `"bin"` in Scoop manifests. Expand parser to ingest `"bin"`. |
| **`DEF-11`** | **MINOR** | `scripts/cli/nu/mod.nu` | `resolve-command-script` lacks redirects for flat `scoop`, `brew`, `mise`, `add`. Add backward-compatible redirect table to `pkg/`. |
| **`DEF-12`** | **MINOR** | `scripts/cli/nu/commands/boot_check.nu` | Probes non-existent `.cache/toolchain/scoop/shims/scoop.ps1`. Probe `apps/scoop/current/bin/scoop.ps1` or `$env:CLAUSE_BIN_DIR/scoop.cmd`. |

---

## 3. New Forensic Findings (`v0.9.0-dev.3` — Dec 11–21 Commits)

### Finding A (CRITICAL — Cross-Platform Break & Missing Configs): `.mise.050-cloud.toml`

* **Location:** `.mise.050-cloud.toml` (`b0e799d`, `8079e50`)
* **Issues:**
  1. `[daemons.nats]` (`-sd .home/.local/share/nats`) and `[daemons.prometheus]` (`--storage.tsdb.path=.home/.local/share/prometheus`) hardcode POSIX `.home/.local/share` paths, bypassing `$CLAUSE_DATA_DIR` (`.home/AppData/Local` on Windows).
  2. `[daemons.caddy]`, `[daemons.coredns]`, and `[daemons.prometheus]` reference `ops/config/Caddyfile`, `ops/config/Corefile`, and `ops/config/prometheus.yml`, none of which exist in `06`.
  3. `[daemons.coredns]` uses `ready_cmd = "true"`, which fails under Windows `cmd.exe`.
* **Fix:** Parameterize data directories with `{{env.CLAUSE_DATA_DIR}}`, provision baseline `ops/config/` files (`BOOT-07`), and replace `ready_cmd = "true"` with a cross-platform readiness probe.

### Finding B (HIGH — Unwired Override Layer): `.mise.990-env.toml` Omitted from `MISE_ENV`

* **Location:** `config/env/20-toolchains.toml` (`ec48783`, `c94abd7`)
* **Issue:** Commit `c94abd7` added `.mise.990-env.toml`, but `20-toolchains.toml` still exports `MISE_ENV = "000-paths,010-bootstrap,020-sdk,030-agents,040-ade,050-cloud"`, so Mise never loads `.mise.990-env.toml` by default.
* **Fix:** Append `,990-env` to `MISE_ENV` in `config/env/20-toolchains.toml`.

### Finding C (HIGH — CLI Wrapper Lag): Stale Overlay, Daemon, and Package Paths in Nushell Commands

* **Locations:** `scripts/cli/nu/commands/ai/{serve,ui}.nu`, `dev/kepler.nu`, `flow/start.nu`, `core/boot.nu`
* **Issues:**
  1. `ai/serve.nu`, `ai/ui.nu`, `dev/kepler.nu`, and `flow/start.nu` still emit error messages referencing `MISE_ENV='paths,ai,cloud'` or `'ai'`.
  2. `ai/serve.nu` invokes `lemonade-server`/`lemonade` instead of `lemond`, falls back to `$env.CLAUSE_CACHE_DIR/huggingface` instead of `$CLAUSE_MODELS_DIR/huggingface`, and attempts to launch `inferssd` on port `13306` after `6012f66` removed the `inferssd` daemon config.
  3. `scripts/cli/nu/core/boot.nu` still resolves `packages/carrier_jet/build/erlang-shipment` instead of `packages/clause_jet`.
* **Fix:** Align `ai/*.nu`, `dev/kepler.nu`, and `flow/start.nu` with `000`–`990` overlays, `lemond`, `../models/huggingface`, and `pitchfork` (`cx svc:up`), and update `boot.nu` to `packages/clause_jet`.

---

## 4. `ClauseOS Agent Bootstrap` Bring-Up Issues (`BOOT-01`–`BOOT-09`)

| ID | Scope | Verified State (`2026-12-21`) |
| :--- | :--- | :--- |
| **`BOOT-06`** | `os/` (`20-toolchains.toml`, `.mise.020-sdk.toml`) | **Closed on disk** (`4e8befd` `ERL_EPMD_ADDRESS = "127.0.0.1"`, `a1ad788`/`d39eaba` `erl -name clause_core@127.0.0.1 ... {127,0,0,1}`). |
| **`BOOT-08`** | `os/` (`.mise.030-agents.toml`) + plugins | **Partially closed** (`93be165` added `[daemons.{comfyui,fastflowlm,unsloth}]` with `auto_start = false`); live flag/port validation remains **open**. |
| **`BOOT-07`** | `os/` (`ops/config/`, `packages/clause_cli/`) | **Open on disk** — `ops/config/*` and `clause/ops/{render,validate}.gleam` do not exist in `06`. |
| **`BOOT-09`** | `os/` (`tests/system/test_daemons.nu`) | **Open on disk** — `test_daemons.nu` does not exist in `06`. |
| **`BOOT-01`–`05`** | External `vieo-ai/cx-{inferssd,n8n,qdrant,unsloth}` | **Externalized outside `os/`** after `8ce9bb9`–`67d2ae5`; cannot be verified from `os/` bundle `06` alone. |

---

## 5. Secondary Hygiene & Documentation Drift (`v0.9.0-dev.3`)

1. **`ADR 0005` (`docs/adr/adr_005_unified_model_storage_hub.md`) & `ADR 0001` vs. `40-ml-hub.toml`:** `ADR 0005` (`72222db`) still specifies `${CLAUSE_CACHE_DIR}/huggingface`, whereas `40-ml-hub.toml` (`47b1c56`) moved `HF_HOME` to `${CLAUSE_PROJECT_ROOT}/../models/huggingface`. Both `ADR 0001` and `ADR 0005` (and `test_hermeticity.nu`) should codify `../models` as an authorized sibling workspace hub.
2. **`README.md` & `docs/ccefs/00`–`04`:** Still reference `v0.9.0-dev.1`, `MISE_ENV="paths,ai,cloud"`, `.mise.{paths,ai,cloud}.toml`, and in-repo `plugins/cx-*` subtrees.
3. **ADR Filename Slug Mismatch (`docs/adr/` vs. `README.md` / `TASK.md`):** ADRs `001`–`005` use underscores (`adr_001_...`), ADRs `006`–`013` use hyphens (`adr_006-...`), and some docs link to `0001-...`.
4. **Unimplemented Stage 1/2 Targets (`packages/`, `crates/`, `tools/`):** `packages/clause/` (`cxc`), `packages/clause_jet/`, `crates/clause-pulumi/`, and `tools/ring/` remain unmaterialized on disk (`#packages/` is still commented out in `.gitignore`).

---

## 6. Recommended Immediate Remediation Order

1. **Close the 10 Open Batch 3 Monorepo Defects (`DEF-01`, `DEF-03`–`DEF-06`, `DEF-08`–`DEF-12`)** and re-enable `cx test` in `.github/workflows/ci.yml` so Windows, Linux, and macOS CI runners enforce exit code `0`.
2. **Patch `v0.9.0-dev.3` Overlay & Wrapper Regressions (Findings A–C & `BOOT-07`–`BOOT-09`):** Fix `.mise.050-cloud.toml` paths/probes, add `990-env` to `20-toolchains.toml`, provision `ops/config/`, align `ai/*.nu` / `dev/kepler.nu` / `flow/start.nu` / `boot.nu`, and add `test_daemons.nu`.
3. **Synchronize `ADR 0001`, `ADR 0005`, `README.md`, and `docs/ccefs/00`–`04`** with `v0.9.0-dev.3`, `000`–`990` overlays, externalized `cx-*` plugins, and `../models/huggingface`.
4. **Verify External Plugin Fixes (`DEF-07`, `BOOT-01`–`BOOT-05`)** in their standalone `vieo-ai/cx-*` repositories.
