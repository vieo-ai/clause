# ClauseOS Evolution, Architectural Compliance, and Production Readiness Assessment

## 1. Orienting Context: From Bootstrap Scaffolding to a Declarative Control Plane

As of the December 21, 2026 repository snapshot in `06-clauseos-source-bundle.md` (145 tracked files, synchronized through commit `b63d231` in `11-git-history`), ClauseOS has crossed an architectural threshold. Across more than two months of development—from the initial Stage 0 confinement commit (`559d454d` on October 19, 2026) through `v0.9.0-dev.3`—the project has stripped away early custom glue (`justfile`, standalone `boot.ps1`, static `env.ps1`/`env.sh`, in-repo plugin subtrees, and a greenfield `seaxc` Rust rewrite) and converged on a declarative, bare-metal control plane.

Evaluating the repository across its live codebase (`06-clauseos-source-bundle.md`), forensic audit baseline (`05-source-bundle-audit-report.md`), curriculum specifications (`00-PROJECT-SPECIFICATION-v3.0.md` through `04-vieo-ai-curriculum-portal.md`), and Architecture Decision Records (`ADR 0001`–`0013`) reveals that ClauseOS is no longer a single monolithic build. It has crystallized into two distinct, nested systems operating at very different stages of physical realization:

* **System A — The Bare-Metal Sovereign Workbench & Local Control Plane (`cx` + `Mise` + `Pitchfork`):** A cross-platform, zero-Docker userland sandbox (`.home/`), an 8-pass TOML environment compiler (`config/env/*.toml`), a 6-layer numbered `MISE_ENV` toolchain stack, a declarative `pitchfork` daemon supervisor, and a multi-harness AI workstation wired to a persistent sibling model hub (`../models/huggingface`).
* **System B — The Dual-Plane Carrier & Transmedia Compiler Platform (`cxc` + `clause_jet`):** An upstream-clean fork of `gleam-lang/gleam` (`packages/clause/` emitting `cxc`) with Monkey-X multi-target lowering (`--target beam`, `--target rust`, `--target client`), an Erlang/OTP 29 control plane (`packages/clause_jet/`), native Rust IaC (`crates/clause-pulumi/`), and `tools/ring/` DirtyScheduler FFI bridges.

This report synthesizes the December 11–21 architectural evolution, audits the concrete regressions and specification drift introduced during that rapid expansion, reconciles the active Batch 3 defect ledger, evaluates production readiness against ClauseOS's own engineering ideals, and maps the three-repository stabilization and release sequence (`clause-starter` to open-source `clause` to enterprise `ClauseOS`).

---

## 2. The December 11–21 Architectural Evolution: Consolidation Through Subtraction and Layering

Between December 11 and December 21, 2026, the ClauseOS monorepo underwent a deliberate structural contraction in tracked file count—dropping from 235 tracked files to 145—while simultaneously expanding its runtime orchestration surface. Rather than writing bespoke orchestration scripts, the architecture delegated process supervision, dependency layering, and plugin maintenance to dedicated primitives.

### 2.1 Version Reset, Edition Alignment, and One-Way Plugin Extraction

The root manifest `.clause.toml` was updated across commits `3dec477`, `462befd`, `47d2fe9`, and `cce8e2e` to `version = "0.9.0-dev.3"` and `edition = "community"`, pinning the Stage 0/1 substrate binaries to `mise = "2026.12.12"`, `nu = "0.117.0"`, `scoop = "0.6.0"`, and `wsl = "3.0.5"`. Shifting the monorepo's `edition` from `"enterprise"` to `"community"` in `3dec477` formalizes the open-core boundary ahead of separating the starter substrate from commercial enterprise cartridges.

Simultaneously, commits `903006a` through `67d2ae5` removed all `plugins/cx-*` subtrees (`cx-comfyui`, `cx-fastflowlm`, `cx-inferssd`, `cx-lemonade`, `cx-multipass`, `cx-unsloth`, `cx-vscode`) from the monorepo. Under the updated workspace topology—where an untracked parent `clause/` directory hosts `os/` (the monorepo), `plugins/` (standalone plugin repositories), and `runners/` (local CI/CD runners)—all plugin development and defect tracking now live exclusively in each plugin's standalone repository. The `.mise.030-agents.toml` and `.mise.040-ade.toml` manifests consume those plugins via remote `https://github.com/vieo-ai/cx-*` URLs, expanding the ecosystem with six additional toolchains: `cx-open-webui`, `cx-n8n`, `cx-qdrant`, `cx-gitkraken`, `cx-kepler`, and `cx-coder`.

### 2.2 The 6-Layer Numbered `MISE_ENV` Stack and `pitchfork` Daemon Supervisor

To eliminate lexicographical sorting ambiguity and establish carrier-grade drop-in precedence mirroring `config/env/00`–`40`, commits `137c0ed` through `ec48783` refactored the flat `paths,ai,cloud` overlays into three-digit zero-padded manifests. Concurrently, `.mise.toml` was stripped down to a minimal kernel base (`pitchfork = "2.39.0"`, `auto_install = false`, `legacy_version_file = false`, `github_attestations = false`), while `config/env/20-toolchains.toml` (`ec48783`, `4e8befd`) centralized `MISE_ENV = "000-paths,010-bootstrap,020-sdk,030-agents,040-ade,050-cloud"`, `MISE_EXPERIMENTAL = "1"`, `ERL_EPMD_ADDRESS = "127.0.0.1"`, and `PITCHFORK_{CONFIG,STATE,LOGS}_DIR`. Commit `c94abd7` added `.mise.990-env.toml` as a dedicated workspace override layer.

The table below maps the resulting manifest hierarchy in `06-clauseos-source-bundle.md` and the runtime responsibilities assigned to each layer.

| Manifest File | Layer Role | Key Pinned Runtimes, Tools, and Daemons |
| :--- | :--- | :--- |
| `.mise.toml` | Kernel Base | `pitchfork = "2.39.0"`, strict non-auto-install and attestation defaults. |
| `.mise.000-paths.toml` | Base Path Anchor | Prepends `CLAUSE_BIN_DIR` onto `_.path`. |
| `.mise.010-bootstrap.toml` | Host Build Prereqs | Linux `apt:`, `dnf:`, and `pacman:` C/C++ and OpenSSL headers required for BEAM compilation. |
| `.mise.020-sdk.toml` | Core Language SDKs | `erlang = "29.2"`, `elixir = "1.20.5-otp-29"`, `gleam = "1.19.2"`, `rebar = "3.28.1"`, `node = "26.15.1"`, `python = "3.12.9"`, `pnpm = "12.4.2"`, `uv = "0.13.17"`, plus `[daemons.beam]`. |
| `.mise.030-agents.toml` | AI & Agentic Stack | `lemonade` (`2026.51.5`), `fastflowlm` (`1.0.16`), `inferssd` (`261218.696`), `unsloth` (`2026.12.13`), `comfyui` (`v0.49.3`), `apm` (`v1.0.0`), `open-webui` (`0.14.3`), `n8n` (`3.6.8`), `qdrant` (`1.20.4`), plus `[daemons.*]`. |
| `.mise.040-ade.toml` | Agentic Dev Environment | `code` (`1.151.1`), `gitkraken` (`12.8.0`), `kepler`, `coder` (`2.40.2`), plus `[daemons.coder]`. |
| `.mise.050-cloud.toml` | Cloud & Network Plane | `brew:lima`, `pulumi` (`3.281.0`), `packer` (`1.16.3`), `nomad` (`2.1.1`), `consul` (`2.1.1`), `vault` (`2.2.2`), `boundary` (`0.21.3`), `caddy` (`2.11.9`), `prometheus` (`3.17.0`), `coredns` (`1.15.0`), `nats-server` (`2.15.4`), plus `[daemons.*]`. |
| `.mise.990-env.toml` | Workspace Env Overrides | Low-friction user and workspace `[env]` overrides applied after core overlays. |

Declaring `[daemons.*]` blocks with `depends` ordering (such as Nomad depending on `["consul", "vault"]`) and `ready_http` health checks allows `pitchfork` to act as a bare-metal process supervisor without container overhead. To drive this layer from Nushell, commits `d3996fa`, `02a2bf7`, `0f0fed5`, `848d171`, `8b882d0`, `aa985eb`, `6920ef2`, and `22034ef` introduced `scripts/cli/nu/commands/svc/{up,down,logs}.nu`, `status.nu`, `ai/{serve,ui}.nu`, `dev/kepler.nu`, and `flow/start.nu`.

### 2.3 Sibling Model Hub, Inference Configuration, and Self-Exporting SSOT

Three targeted operational improvements rounded out the December 18–21 changes:

1. **Sibling Model Hub (`47b1c56`):** `config/env/40-ml-hub.toml` moved `CLAUSE_MODELS_DIR` to `"${CLAUSE_PROJECT_ROOT}/../models"` and `HF_HOME` to `"${CLAUSE_MODELS_DIR}/huggingface"`. Anchoring multi-gigabyte weights outside `.home/` preserves model caches across `.home/` resets and shares them across sibling repositories under `clause/`.
2. **Inference Configuration (`ddd37fa`):** Added `config/inference/config.json`, `recipe_options.json`, and `user_models.json` (`config_version: 2`, `max_loaded_models: -1`) for `lemond`.
3. **Self-Exporting Audit Bundle (`b63d231`):** `scripts/cli/nu/commands/bundle.nu` now emits both `06-clauseos-source-bundle.md` and `11-git-history.csv` into `.ground/hermetics/`, alongside `.gitignore` updates (`f4e18f0`, `7da9913`, `8036ded`) adding `.webui_secret_key`, `lefthook.yml`, `.qdrant-initialized`, and `erl_crash.dump`.

---

## 3. Regression and Drift Audit: Where Velocity Outran Synchronization

While the architectural direction of the December 11–21 commits is sound, rapid layering on top of an un-gated Stage 0/1 baseline introduced new cross-platform bugs and left older CLI wrappers and documentation out of sync.

### 3.1 Cross-Platform and Missing-Config Bugs in `.mise.050-cloud.toml`

Inspection of `.mise.050-cloud.toml` in `06-clauseos-source-bundle.md` exposes four immediate runtime breaks that violate ClauseOS's Windows/POSIX symmetry and config completeness invariants:

```toml
[daemons.caddy]
run = "caddy run --config ops/config/Caddyfile --adapter caddyfile"
ready_http = "http://127.0.0.1:2019/config/"
auto_start = false

[daemons.coredns]
run = "coredns -conf ops/config/Corefile"
ready_cmd = "true"
auto_start = false

[daemons.nats]
run = "nats-server -a 127.0.0.1 -p 4222 -m 8222 -js -sd .home/.local/share/nats"
ready_http = "http://127.0.0.1:8222/healthz"

[daemons.prometheus]
run = "prometheus --config.file=ops/config/prometheus.yml --web.listen-address=127.0.0.1:9090 --storage.tsdb.path=.home/.local/share/prometheus"
ready_http = "http://127.0.0.1:9090/-/ready"
auto_start = false
```

* **Hardcoded POSIX Data Paths:** `[daemons.nats]` (`-sd .home/.local/share/nats`) and `[daemons.prometheus]` (`--storage.tsdb.path=.home/.local/share/prometheus`) bypass `CLAUSE_DATA_DIR`, which resolves to `.home/AppData/Local` on Windows rather than `.home/.local/share`.
* **Missing Config Files:** `ops/config/Caddyfile`, `ops/config/Corefile`, and `ops/config/prometheus.yml` do not exist in `06-clauseos-source-bundle.md`, so enabling any of those three daemons will fail on startup.
* **Non-Portable Readiness Probe:** `[daemons.coredns]` uses `ready_cmd = "true"`, which fails under Windows `cmd.exe`.

### 3.2 CLI Wrapper Lag, `990-env` Omission, and `boot.nu` Drift

Several Nushell commands added on December 14 were overtaken by the December 18–21 `pitchfork` and `000`–`050` refactoring and were not retroactively updated:

* **Stale Overlay and Daemon References:** `scripts/cli/nu/commands/ai/serve.nu`, `ai/ui.nu`, `dev/kepler.nu`, and `flow/start.nu` still print error diagnostics referencing `MISE_ENV='paths,ai,cloud'` or `'ai'`. Additionally, `ai/serve.nu` invokes `lemonade-server` / `lemonade` instead of `lemond` (used in `.mise.030-agents.toml`), falls back to `$env.CLAUSE_CACHE_DIR/huggingface` rather than `$CLAUSE_MODELS_DIR/huggingface`, and attempts to launch `inferssd` on port `13306` despite commit `6012f66` removing the `inferssd` daemon configuration. Running `ai/serve.nu`, `ai/ui.nu`, or `flow/start.nu` directly also duplicates and risks port collisions with `pitchfork` (`cx svc:up`).
* **Unwired `990-env` Layer:** Commit `c94abd7` added `.mise.990-env.toml`, but `config/env/20-toolchains.toml` still declares `MISE_ENV = "000-paths,010-bootstrap,020-sdk,030-agents,040-ade,050-cloud"` without `990-env`, preventing Mise from loading workspace overrides unless `MISE_ENV` is manually overridden by the caller.
* **Legacy `carrier_jet` Path:** `scripts/cli/nu/core/boot.nu` still resolves `packages/carrier_jet/build/erlang-shipment` rather than `packages/clause_jet`.

### 3.3 Reconciled Batch 3 Monorepo Defect Ledger

Extracting `plugins/cx-*` into standalone repositories shifted **`DEF-07`** (`plugins/cx-comfyui/hooks/post_install.lua` `extra_model_paths.yaml` generation) out of the `os/` monorepo into the standalone `cx-comfyui` repository. Meanwhile, **`DEF-02`** (`adr_006` restoration) and **`GITHUB-01`–`03`** are already resolved on disk. That leaves **10 physical defects** still open in `06-clauseos-source-bundle.md`, summarized below.

| Defect ID | Target File(s) in `06` | Verified State on Disk (`2026-12-21`) | Required Monorepo Remediation |
| :--- | :--- | :--- | :--- |
| **`DEF-01`** | `scripts/cli/nu/config/env.nu` | Parses retired `.env` and indexes missing `WIN_*` / `POSIX_*` keys. | Consume compiled `config/env/*.toml` environment variables exported by `cx.ps1` / `cx.sh`. |
| **`DEF-03`** | `.github/workflows/ci.yml` | `# ./cx.sh test` (line 74) and `# .\cx.ps1 test` (line 84) remain commented out. | Uncomment matrix test invocations so `cx test` gates every commit. |
| **`DEF-04`** | `tests/system/test_stage1.nu` | Probes legacy `$CLAUSE_APPS_DIR` instead of `$MISE_INSTALLS_DIR`. | Update assertions to probe `$MISE_INSTALLS_DIR` across active `MISE_ENV` overlays. |
| **`DEF-05`** | `tests/env/test_env.{nu,ps1,sh}`, `run_tests.nu`, `run_test.sh` | `test_env.nu` and `test_env.sh` retain literal `[cite: ...]` strings; `test_env.ps1`/`test_env.sh` source deleted `env.ps1`/`env.sh`; `run_tests.nu` and `run_test.sh` are 0-byte. | Strip citation markers, remove dead `env.*` sourcing, and restore runner scripts. |
| **`DEF-06`** | `cx.sh` | No commits since Nov 14 (`b032371`); lacks `_CALLER_CLAUSE_STATUS` subshell guard. | Mirror `cx.ps1`'s `_CALLER_CLAUSE_STATUS` save, verify, and `CLAUSE_STATUS="online"` export. |
| **`DEF-08`** | `config/env/20-toolchains.toml`, `cx.ps1` | `SCOOP_SHIMS` / `$env:SCOOP\shims` is omitted from `PATH`. | Export `SCOOP_SHIMS` in `20-toolchains.toml` and inject into `PATH` in `cx.ps1`. |
| **`DEF-09`** | `scripts/cli/nu/commands/pkg/add.nu` | Delegates to bare `scoop` and `brew` instead of `pkg:scoop` and `pkg:brew`. | Update internal `mod.nu` delegation calls to `pkg:scoop` and `pkg:brew`. |
| **`DEF-10`** | `scripts/cli/nu/commands/pkg/scoop.nu` | Parses only `env_add_path` and ignores `"bin"` in Scoop manifests. | Expand manifest parser to resolve `"bin"` executables (or rely on `SCOOP_SHIMS` on `PATH`). |
| **`DEF-11`** | `scripts/cli/nu/mod.nu` | `resolve-command-script` lacks redirects for `scoop`, `brew`, `mise`, and `add`. | Add backward-compatible redirect table mapping flat package commands to `pkg/`. |
| **`DEF-12`** | `scripts/cli/nu/commands/boot_check.nu` | Probes non-existent `.cache/toolchain/scoop/shims/scoop.ps1`. | Probe `apps/scoop/current/bin/scoop.ps1` or `$env:CLAUSE_BIN_DIR/scoop.cmd`. |

### 3.4 Documentation and Hermeticity Contract Drift

Rapid iteration between December 18 and December 21 also created fresh divergence between the live configuration files and the documentation tier:

* **`ADR 0005` (`docs/adr/adr_005_unified_model_storage_hub.md`) and `ADR 0001`:** `ADR 0005` still anchors `$HF_HOME` at `${CLAUSE_CACHE_DIR}/huggingface` (`.home/.cache/huggingface`), whereas `40-ml-hub.toml` (`47b1c56`) moved it to `${CLAUSE_PROJECT_ROOT}/../models/huggingface`. Both `ADR 0001` and `ADR 0005` (as well as `test_hermeticity.nu`) should explicitly codify `../models` as an authorized sibling workspace hub so the contract matches reality.
* **`README.md`:** Still references `v0.9.0-dev.1`, `MISE_ENV="paths,ai,cloud"`, `.mise.{paths,ai,cloud}.toml`, and in-repo `plugins/cx-*` subtrees.
* **`docs/ccefs/00`–`04` and `20`:** Still cite `MISE_ENV="paths,ai,cloud"`, `.mise.{paths,ai,cloud}.toml`, in-repo `plugins/cx-*`, and `v0.9.0-dev.1` tool versions.

---

## 4. Concept Compliance and Production Readiness: Two Systems at Different Altitudes

Evaluating the project against its founding thesis—first-principles elimination of accidental complexity and Curriculum-Driven Development (*"the code is the product, not the end results"*)—shows that the architecture's evolution has consistently moved toward cleaner, more durable abstractions. Retiring `justfile`, `boot.ps1`, and `env.ps1`/`env.sh` in favor of `config/env/*.toml` and `MISE_ENV` overlays removed fragile cross-shell glue. Pivoting from greenfield `seaxc` to a surgical `gleam-lang/gleam` fork (`cxc`) eliminated years of frontend compiler tax while preserving Hindley-Milner type safety. Externalizing `plugins/cx-*` and `../models/huggingface` eliminated subtree merge noise and protected multi-gigabyte weights from `.home/` wipes.

### 4.1 Evaluating the "Stacking Two Walls" Strategy

Developing System A's daemon overlays (`020-sdk` through `050-cloud` and `pitchfork`) while the 10 Batch 3 Stage 0/1 defects remained open was an intentional effort to materialize the full bare-metal architecture on disk so collisions and redundancies become visible before freezing the release boundary. That strategy succeeded in surfacing the exact structural shape of the workbench—especially the 6-layer `000`–`990` taxonomy, the one-way plugin boundary, and the sibling `../models` hub.

However, continuing to add external tools (now exceeding 20 runtimes, IDEs, and daemons) without turning `cx test` back on in CI carries mounting risk: regressions accumulate silently, and `packages/clause/` (`cxc`), `packages/clause_jet/`, `crates/clause-pulumi/`, and `tools/ring/` remain 0% materialized on disk (`#packages/` is still commented out in `.gitignore`). The minimum conceptual footprint of System A is now physically on disk; further overlay expansion before closing Batch 3 adds surface area without reducing risk.

### 4.2 Production Readiness Assessment

Assessing production readiness requires separating the thesis from the current shipping artifact across both systems:

* **Conceptual and Architectural Readiness (Production-Grade):** Unifying bare-metal `.home/` confinement, `Mise` as a process-scoped HAL, `Pitchfork` as a containerless node supervisor, local-first multi-harness AI (`TIGAH` + `APM`), and a dual-plane Rust/BEAM compiler (`cxc` + `clause_jet`) is coherent, defensible, and structurally differentiated.
* **System A Implementation Readiness (~85% / Alpha Pre-RC):** The Stage 0 bootloader, 8-pass TOML compiler, Scoop sterilization, and 6-layer `MISE_ENV` definitions are substantial working engineering, but System A is not yet shippable until the 10 Batch 3 defects (`DEF-01`, `DEF-03`–`DEF-06`, `DEF-08`–`DEF-12`) and the `.mise.050-cloud.toml` / `ai/*.nu` / `boot.nu` regressions are patched and `cx test` passes green on Windows, Linux, and macOS CI.
* **System B Implementation Readiness (Stage 1 Queued / Blueprint Complete):** `packages/clause/`, `packages/clause_jet/`, `crates/clause-pulumi/`, and `tools/ring/` are fully specified in `00`–`04`, `06-blueprint`, and `ADR 0010`–`0012`, and remain queued behind Stage 0/1 verification.

---

## 5. The Three-Repo Stabilization and Release Roadmap

Once the stabilization brake is pulled, ClauseOS's architecture maps cleanly onto a three-repository progression (`clause-starter` to open-source `clause` to enterprise `ClauseOS`), already anticipated by `.clause.toml`'s `edition = "community" | "enterprise"` field. Because Stage 0 (`cx.bat`, `cx.ps1`, `cx.sh`), `config/env/*.toml`, and `scripts/cli/nu/` are decoupled from the numbered `MISE_ENV` overlays, extracting the starter kernel is a surgical pruning operation rather than a rewrite.

The table below defines the target boundaries across all three repositories.

| Repository | `.clause.toml` Edition | Tracked Footprint | Core Purpose |
| :--- | :--- | :--- | :--- |
| **`clause-starter`** | `community` (`slug = "clause-starter"`) | `.clause.toml`, `.mise.toml`, `.mise.000-paths.toml` (plus optional `.mise.990-env.toml`), `config/env/*.toml`, `cx.*`, `scripts/cli/`, `tests/` | Blank hermetic kernel that boots straight into a zero-leak `.home/` Nushell and Mise shell ready to be turned into any stack. |
| **`clause` (OSS)** | `community` | Starter kernel plus `010`–`050` overlays, open-source `cx-*` plugins, `packages/clause/` (`cxc`), and OSS `cx` CLI extensions | Open-source **Portable AI Development Studio** and core language/substrate ecosystem. |
| **`clause-os` (Enterprise Fork)** | `enterprise` | Fork of OSS `clause` plus commercial `.apm/` cartridges (`ADR 0007`), `clause_jet`, Kazoo softswitch, Membrane OTT, Storytold `Craft` / `oximedia` / `nih-plug`, and `Pixiecore` MaaS | Commercial **Portable Carrier-Grade AI Transmedia Platform**. |

### 5.1 Pre-Freeze Stabilization Sequence

Before cutting `clause-starter`, executing a single finite stabilization pass ensures all three downstream repositories inherit a verified, CI-green Stage 0/1 floor:

1. **Freeze Overlay and Tool Additions:** Halt new `[tools]` and `[daemons.*]` entries in `.mise.*` until `cx test` is green.
2. **Remediate the 10 Open Batch 3 Monorepo Defects:** Apply fixes for `DEF-01`, `DEF-03`–`DEF-06`, and `DEF-08`–`DEF-12`, and verify `tests/system/run_all.nu` and `tests/env/run_tests.{ps1,sh}` pass on Windows, Linux, and macOS CI runners.
3. **Resolve December 18–21 Overlay and Wrapper Drift:** Replace hardcoded `.home/.local/share/{nats,prometheus}` in `.mise.050-cloud.toml` with `{{env.CLAUSE_DATA_DIR}}`, add or stub `ops/config/{Caddyfile,Corefile,prometheus.yml}`, replace `ready_cmd = "true"` with a cross-platform probe, append `990-env` to `MISE_ENV` in `20-toolchains.toml`, align `ai/serve.nu` / `ai/ui.nu` / `dev/kepler.nu` / `flow/start.nu` with `lemond`, `../models`, and `pitchfork`, and fix `carrier_jet` to `clause_jet` in `boot.nu`.
4. **Synchronize SSOT Documentation:** Update `ADR 0001`, `ADR 0005` (`../models/huggingface`), `README.md`, and `docs/ccefs/00`–`04` to match the frozen disk state, and close the Batch 3 backlog.

### 5.2 Three Mechanical Coupling Points When Cutting `clause-starter`

When pruning the stabilized `os/` repository down to `clause-starter`, three specific coupling points in the current `06-clauseos-source-bundle.md` codebase must be adjusted so the blank kernel boots cleanly without `010`–`050`:

1. **Reset `MISE_ENV` in `config/env/20-toolchains.toml`:** Change `MISE_ENV` from `"000-paths,010-bootstrap,020-sdk,030-agents,040-ade,050-cloud"` to `"000-paths"` (or `"000-paths,990-env"` if keeping the blank workspace override file) so Mise does not fail or warn on missing overlays.
2. **Guard the `limactl` Bootstrap in `cx.sh` and `cx.ps1` (and `pitchfork` in `.mise.toml`):** Both `cx.sh` and `cx.ps1` (on POSIX) unconditionally check for `limactl` and invoke `mise bootstrap packages apply --manager brew` if absent; in `clause-starter`, remove or gate that check behind `050-cloud` so a minimal starter checkout does not pull Lima unexpectedly, and decide whether `pitchfork` stays in `.mise.toml` or moves to the OSS `clause` overlays.
3. **Export as a Clean Orphan Commit:** Create `clause-starter` from a clean orphan snapshot rather than deleting `010`–`050` and `docs/ccefs/` on an existing branch, ensuring the starter repository ships with a clean, single-commit history free of internal enterprise and curriculum artifacts.
