# n12-clause-os-documentation-alignment

Here are the surgical diffs to align all remaining `docs/`, `README.md`, `.github/CONTRIBUTING.md`, and `plugins/cx-*/metadata.lua` drift with the live **`06-clauseos-source-bundle.md`** state and your **GitHub Organization** model.

---

## 1. Architecture Decision Records (`docs/adr/`)

### `docs/adr/adr_005_unified_model_storage_hub.md`

Aligns `$HF_HOME`, `$HF_HUB_CACHE`, and `$HF_ASSETS_CACHE` with `config/env/40-ml-hub.toml` (`${CLAUSE_CACHE_DIR}/huggingface`) [1, 2]:

```diff
--- a/docs/adr/adr_005_unified_model_storage_hub.md
+++ b/docs/adr/adr_005_unified_model_storage_hub.md
@@ -18,17 +18,16 @@
 
 ## Decision
 
-1. **Single Hermetic Anchor**: Direct all model downloads and hub caches into `$env:CLAUSE_HOME/.local/share/models`.
+1. **Single Hermetic Anchor**: Direct all model downloads and hub caches into `${CLAUSE_CACHE_DIR}/huggingface` (`.home/.cache/huggingface` on POSIX, `.home/AppData/Local/cache/huggingface` on Windows, per `config/env/40-ml-hub.toml`).
 2. **Canonical Environment Exposure**: Standardize on Hugging Face Hub environment variables across all platforms:
-   - `HF_HOME = $env:CLAUSE_HOME/.local/share/models`
-   - `HUGGINGFACE_HUB_CACHE = $HF_HOME/hub`
-   - `TRANSFORMERS_CACHE = $HUGGINGFACE_HUB_CACHE`
-   - `TORCH_HOME = $HF_HOME/torch`
-3. **ComfyUI Bridge**: Automate generation of `extra_model_paths.yaml` inside ComfyUI's root during Stage 3 provisioning, pointing directly to the unified `$HF_HOME/hub` root.
-4. **GGUF Unification**: GGUF weights pulled via Hugging Face repositories reside in `$HF_HOME/hub` without artificial symlink indirection. Tools requiring local paths read from this single source of truth.
+   - `HF_HOME = "${CLAUSE_CACHE_DIR}/huggingface"`
+   - `HF_HUB_CACHE = "${HF_HOME}/hub"`
+   - `HF_ASSETS_CACHE = "${HF_HOME}/assets"`
+3. **ComfyUI Bridge**: Automate generation of `extra_model_paths.yaml` inside ComfyUI's root during Stage 3 provisioning, pointing directly to the unified `$HF_HUB_CACHE` root.
+4. **GGUF Unification**: GGUF weights pulled via Hugging Face repositories reside in `$HF_HUB_CACHE` without artificial symlink indirection. Tools requiring local paths read from this single source of truth.
 
 ## Consequences
 
-- **Positive**: Zero duplicate weight downloads between fine-tuning (Unsloth) and image/LLM generation (ComfyUI / FastFlowLM).
-- **Positive**: Complete portability—moving or backing up `.home/.local/share/models` moves all downloaded AI assets.
+- **Positive**: Zero duplicate weight downloads between fine-tuning (Unsloth) and image/LLM generation (ComfyUI / FastFlowLM / InferSSD).
+- **Positive**: Complete portability—moving or backing up `$HF_HOME` (`.home/.cache/huggingface` or `.home/AppData/Local/cache/huggingface`) moves all downloaded AI assets.
 - **Negative**: Initial download paths within ComfyUI file pickers reflect Hugging Face blob directory structures rather than clean flat filenames unless mapped via workflow presets.
```

---

### 2. CCEFS Curriculum & Governance Specs (`docs/ccefs/`)

#### `docs/ccefs/06-clause-cxc-gleam-refactoring-multi-target-blueprint.md`

Removes residual `.enterprise/` references and fixes the `adr_011` filename in Phase 5 [3, 4]:

```diff
--- a/docs/ccefs/06-clause-cxc-gleam-refactoring-multi-target-blueprint.md
+++ b/docs/ccefs/06-clause-cxc-gleam-refactoring-multi-target-blueprint.md
@@ -51,7 +51,7 @@
 │   `Open Stage Control / O2K` (Tactile Touch Glass) & `Portable VS Code` (`cx-vscode`)    │
 │ • Single-Channel HITL Operator Gateway (`capcom`) & Live `squawk` Telemetry Wall         │
 ├──────────────────────────────────────────────────────────────────────────────────────────┤
-│ LAYER 5: AUTONOMOUS VIRTUAL ENTERPRISE & COMMERCIAL CARTRIDGES (`.enterprise/` & `.apm/`) │
+│ LAYER 5: AUTONOMOUS VIRTUAL ENTERPRISE & COMMERCIAL CARTRIDGES (`.apm/` & `apm.yml`)     │
 │ • Board (`constitution.toml`), C-Suite (`ceo`/`cto`/`cpo`), & Core Departments           │
 │ • Optional Commercial Vertical Cartridges (`ADR 0007` — HIPAA, FinTech, Legacy ERP)      │
 ├──────────────────────────────────────────────────────────────────────────────────────────┤
@@ -80,7 +80,7 @@
 
 ### 3.1 Domain Boundary Rule (`ADR 0007` Compliance)
 
-ClauseOS and `cxc` are strictly scoped to **9 canonical carrier, transmedia, systems, and AI pillars**. Generic consumer verticals (e.g., retail/bakery packs) and regulated non-carrier industries (Healthcare/HIPAA, Legal, Retail Finance) are **explicitly excluded** from `cxc`'s core grammar and standard library; where needed, they live strictly as optional commercial `.enterprise/` / `.apm/` cartridges built *on top* of ClauseOS.
+ClauseOS and `cxc` are strictly scoped to **9 canonical carrier, transmedia, systems, and AI pillars**. Generic consumer verticals (e.g., retail/bakery packs) and regulated non-carrier industries (Healthcare/HIPAA, Legal, Retail Finance) are **explicitly excluded** from `cxc`'s core grammar and standard library; where needed, they live strictly as optional commercial `.apm/` cartridges built *on top* of ClauseOS.
 
 ### 3.2 Complete 9-Pillar Lexicon Matrix
 
@@ -261,4 +261,4 @@
 | **Phase 3: Monkey-X `Target::Rust` Emitter (`backend/rust.rs`)** | Implement `backend/rust.rs` + `clause-runtime` lowering `bus`/`rack` to `oximedia`/`nih-plug`, `infra` to `crates/clause-pulumi`, `agent` to `Ractor` actors, and `@external(rust, ...)` direct crate calls. | `cxc build --target rust` and `cxc run --target rust` compile and execute a multi-pillar `.cx` module inside `${CLAUSE_CACHE_DIR}/build/rust/`. |
 | **Phase 4: BEAM Backplane & `RinG` Integration (`backend/erlang.rs`)** | Extend `backend/erlang.rs` to lower `agent`, `dialplan`, `service_provider`, `mcr`, and `headend` into OTP `gen_statem` supervision trees wired to `packages/clause_jet` and `tools/ring` DirtyScheduler NIFs. | `cxc run --target beam` boots a supervised OTP node executing live `dialplan` + `studio` + `infra` actors under `cx test`. |
-| **Phase 5: Polyglot Loop & `ADR 0011` Reconciliation** | Wire `scripts/cli/nu/commands/build.nu`, `test.nu`, and `boot.nu` (`packages/clause_jet/build/erlang-shipment/entrypoint.{ps1,sh}`) across `packages/*` and synchronize `docs/adr/adr_011-seax-language-transpiler-agent-directory.md`. | `cx build` and `cx test` execute end-to-end across Windows, Linux, and macOS with 100% hermeticity. |
+| **Phase 5: Polyglot Loop & `ADR 0011` Reconciliation** | Wire `scripts/cli/nu/commands/build.nu`, `test.nu`, and `boot.nu` (`packages/clause_jet/build/erlang-shipment/entrypoint.{ps1,sh}`) across `packages/*` and synchronize `docs/adr/adr_011-clause-language-transpiler-agent-directory.md`. | `cx build` and `cx test` execute end-to-end across Windows, Linux, and macOS with 100% hermeticity. |
```

#### `docs/ccefs/n10-clause-os-agile-reconstruction-v3.md` & `docs/ccefs/21-github-issues-batch3-defect-remediation.md`

Marks **`DEF-02`** as resolved on disk (`adr_006` is already restored in `06`) [5-7]:

```diff
--- a/docs/ccefs/n10-clause-os-agile-reconstruction-v3.md
+++ b/docs/ccefs/n10-clause-os-agile-reconstruction-v3.md
@@ -355,7 +355,7 @@
 * **Architectural Context & Core Principles (`architectural-context`):** Synthesizes `05-source-bundle-audit-report.md`, `n01-scoop-path-audit`, `15-investigation-report-cx-pkg-refactor-clauseos.md`, and `21-github-issues-batch3-defect-remediation-v2.md`.
 * **Child Features & Multi-Repo Scope Breakdown (`scope-breakdown`):**
   * [ ] `DEF-01` (`08-bug-report.yml`): Refactor `env.nu` to consume compiled TOML environment variables
-  * [ ] `DEF-02` (`10-docs-bug.yml`): Restore canonical WSL2/Lima micro-VM specification in `adr_006`
+  * [x] `DEF-02` (`10-docs-bug.yml`): Restore canonical WSL2/Lima micro-VM specification in `adr_006` *(Resolved on disk in `06`)*
   * [ ] `DEF-03` (`09-failing-test.yml`): Re-enable automated CI test execution in `ci.yml`
```

```diff
--- a/docs/ccefs/21-github-issues-batch3-defect-remediation.md
+++ b/docs/ccefs/21-github-issues-batch3-defect-remediation.md
@@ -23,7 +23,7 @@
 | :--- | :--- | :--- | :--- | :--- | :--- |
 | **`DEF-01`** | `08-bug-report.yml` | `Bug` | `🐛 Bug: Refactor env.nu to consume compiled TOML environment variables` | `🐛 bug`, `Area: 🧱 Substrate & Boot`, `Target: ⚡ Multi-Platform`, `Priority: 🌋 Critical`, `Severity: 🚨 Blocker`, `Status: 🔖 Ready` | `M3 (v0.9.0-dev.1)` |
-| **`DEF-02`** | `10-docs-bug.yml` | `Bug` | `📚 Docs: Restore canonical WSL2/Lima micro-VM specification in adr_006` | `📚 documentation`, `Area: 📖 Docs & Curriculum`, `Area: ☁️ Infra & MaaS`, `Priority: 🌋 Critical`, `Severity: 🚨 Blocker`, `Status: 🔖 Ready` | `M3 (v0.9.0-dev.1)` |
+| **`DEF-02`** | `10-docs-bug.yml` | `Bug` | `📚 Docs: Restore canonical WSL2/Lima micro-VM specification in adr_006` | `📚 documentation`, `Area: 📖 Docs & Curriculum`, `Area: ☁️ Infra & MaaS`, `Priority: 🌋 Critical`, `Severity: 🚨 Blocker`, `Status: ✅ Done` | `M3 (v0.9.0-dev.1)` |
 | **`DEF-03`** | `09-failing-test.yml` | `Bug` | `💥 Failing Test: Re-enable automated CI test execution in ci.yml` | `Area: 🧪 CI-CD & Tests`, `Priority: 🌋 Critical`, `Severity: 🚨 Blocker`, `Status: 🔖 Ready` | `M3 (v0.9.0-dev.1)` |
```

#### `docs/ccefs/22-github-organization-and-project-setup-manual.md`

Updates §2.3 to reflect **Organization-level Issue Fields** (`Area`, `Priority`, `Target`, **`Triage`**, **`Effort`**, `Start Date`, `Target Date`) linked **read-only** into the SSW Agile master Org Project, with `.github/settings.yml` reserving `labels: []` for repo-specific tags [8]:

```diff
--- a/docs/ccefs/22-github-organization-and-project-setup-manual.md
+++ b/docs/ccefs/22-github-organization-and-project-setup-manual.md
@@ -36,7 +36,7 @@
 │   ORGANIZATION RUNTIME: `vieo-ai` (or Enterprise Tenant)                                          │
 │   ├── Native Issue Types: Epic ──▶ Feature ──▶ Task / Bug ──▶ Sub-task                           │
-│   └── Organization Custom Fields: Priority, Effort, Target Platform, Area (9 Pillars)            │
+│   └── Organization Issue Fields (linked read-only to Project): Area, Priority, Target, Triage, Effort, Start Date, Target Date │
 │                                           │                                                      │
 │                                           ▼                                                      │
 │   MASTER PROJECT TEMPLATE: `clauseos-scrum-template` (Project v2)                                │
@@ -117,9 +117,12 @@
 
 ---
 
-### 2.3 Universal Organization Project Custom Fields
+### 2.3 Universal Organization Issue Fields (Linked Read-Only into Master Project)
 
-These fields must be created at the Organization Project level:
+These fields are defined at the **Organization Issue Fields** level (`Organization Settings -> Issue fields`) and linked **read-only** into the master Project (SSW Agile template with two-way native Status sync). Repository `.github/settings.yml` sets `labels: []`, reserving repo labels strictly for project-specific tags not provided by the Organization:
+
+* **`Triage` (Single Select — replaces repo `Severity:` labels):** `Blocker`, `Major`, `Minor`, `Trivial` (plus triage intake state).
+* **`Effort` (Single Select — replaces repo `Size:` labels):** `XS`, `S`, `M`, `L`, `XL`.
```

---

### 3. Directory `README.md`s, `.github/CONTRIBUTING.md` & Plugin Metadata

```diff
--- a/docs/README.md
+++ b/docs/README.md
@@ -1,23 +1,19 @@
 # `docs` — System Documentation Source
 
-> **Subsystem Role:** Technical Documentation & Architecture Reference Source
+> **Subsystem Role:** Technical Documentation, ADRs & CCEFS Curriculum SSOT
 
-The `docs` directory contains Markdown source files used to build the official ClauseOS site and developer guides via MkDocs.
+The `docs` directory contains Architecture Decision Records (`adr/`), the Track 1 CCEFS curriculum specifications (`ccefs/`), and repository audit records.
 
 ---
 
 ## Directory Function
 
-* **Architecture Specifications:** Deep dives into profile confinement, the single-driver model, and OS primitive mappings.
-* **CLI Command Reference:** Complete documentation for `clause pkg`, `clause cloud`, and `just` targets.
-* **Deployment Guides:** Step-by-step guides for seed node initialization, Pulumi cloud bursting, and cluster detachment.
-
----
-
-## Key Files
-
-* `index.md`: Main portal page for documentation.
-* `architecture/`: OS primitive mappings and kernel design notes.
-* `guides/`: Quick start and operational execution guides.
+* **Architecture Decision Records (`docs/adr/`):** Canonical ADRs (`adr_001`–`adr_013`) governing `.home/` confinement, toolchain orchestration, `cxc`, `RinG`, and `TIGAH`.
+* **CCEFS Curriculum & Governance (`docs/ccefs/`):** Master specifications (`00`–`24`, `n10`) and research governance records.
+* **Audits (`docs/audits/`):** Forensic defect ledgers and repository verification reports.
--- a/packages/README.md
+++ b/packages/README.md
@@ -1,14 +1,16 @@
-# `packages` — Internal Subsystem Modules & Libraries
+# `packages` — Monorepo Core Packages & Language Runtimes
 
-> **Subsystem Role:** Monorepo Internal Package Space
+> **Subsystem Role:** Compiler, BEAM Control Plane & AI Runtime Workspaces
 
-The `packages` directory contains domain-specific libraries, custom Gleam/Python actors, and shared system code utilized across ClauseOS services.
+The `packages` directory houses the core Clause (`.cx`) compiler fork, the Erlang/OTP 29 mission control runtime, and the TIGAH agent runtime.
 
 ---
 
-## Directory Function
+## Target Layout
 
-* **Gleam Background Actors:** Houses type-safe Gleam services running on the BEAM VM for cluster monitoring and automated quorum promotion.
-* **Utility Modules:** Shared helper scripts, custom CLI extensions, and API client bindings.
+* **`packages/clause/` (`cxc`):** Upstream-clean fork of `gleam-lang/gleam` with Monkey-X multi-target emitters (`--target rust`, `--target beam`, `--target client`).
+* **`packages/clause_jet/`:** Erlang/OTP 29 distributed actor runtime and `jet_sap` schema repair engine.
+* **`packages/tigah/`:** TIGAH agent runtime, MCP/A2A routers, and local SLM bindings.
+* **`packages/clause_site/`:** Lustre SSG documentation & Vieo.ai curriculum portal.
--- a/ops/README.md
+++ b/ops/README.md
@@ -9,16 +9,16 @@
 
 ## Directory Function
 
-* **Cloud Bursting Engine:** Contains Pulumi code (TypeScript/Python) to provision external compute resources across cloud providers.
-* **Local & Remote Cluster Specs:** Manages Nomad job definitions and Consul network topology specs for both local seed node and remote cloud deployments.
+* **Cloud Bursting Engine:** Works alongside `crates/clause-pulumi/` (`catapult`) to provision external compute resources from `.cx` `infra` declarations.
+* **Local & Remote Cluster Specs:** Manages Nomad, Consul, and Vault HCL configurations (`ops/config/`) and Packer golden rootfs templates (`ops/packer/`).
 
 ---
 
 ## Structure
 
 ```text
 ops/
-├── consul/     # Service mesh configurations and Raft join rules
-├── nomad/      # Job specs for application workloads & daemons
-├── pulumi/     # Infrastructure stack definitions (AWS, Hetzner, Bare Metal)
-└── vault/      # Cryptographic policies and unseal parameters
+├── config/     # Hermetic Nomad, Consul, and Vault HCL configs bound to .home/
+├── jobs/       # Nomad job specs (raw_exec workers, batch runs, k3s)
+├── packer/     # Packer templates for in-memory golden rootfs images
+└── stacks/     # Pulumi infrastructure stack definitions
 ```

--- a/projects/README.md
+++ b/projects/README.md
@@ -9,5 +9,5 @@

## Directory Function

-***Workspace Isolation:** Ensures all code, git clones, and build artifacts generated during daily work remain fully contained inside `/clause/projects`.
+* **Workspace Isolation:** Ensures all code, git clones, and build artifacts generated during daily work remain fully contained inside `${CLAUSE_PROJECT_ROOT}/projects`.

* **IDE Root Target:** Serves as the primary workspace folder when launching Portable VS Code from ClauseOS.
--- a/scripts/README.md
+++ b/scripts/README.md
@@ -4,23 +4,23 @@

 The `scripts` directory contains the executable command routers and Nushell modules that power the `clause` CLI interface.

 ---

## Directory Function

-***Command Routing:** Defines structured Nushell commands (e.g., `clause pkg install`, `clause cloud up`) as clean, typed function modules.
-* **Lifecycle Hooks:** Automates Stage 1 hydration, environment synchronization, and cluster orchestration routines.
+***Command Routing:** Defines structured Nushell commands (e.g., `cx pkg:add`, `cx plugin pull`, `cx test`) as clean, typed function modules.
+* **Bootstrap Installers:** Provisions `pwsh`, `nu`, `mise`, sterilized `scoop`, confined `brew`, and `wsl` strictly inside `.home/`.

 ---

## Structure

 ```text
 scripts/
-└── console/
-    └── nu/
-        ├── commands/
-        │   ├── pkg.nu      # Package hydration & driver router
-        │   └── cloud.nu    # Cloud bursting & detachment router
-        └── mod.nu          # Root module entry point
+└── cli/
+    ├── nu/
+    │   ├── commands/       # Subcommands (pkg/, banner.nu, boot_check.nu, bundle.nu, plugin.nu, test.nu)
+    │   ├── config/         # Nushell config.nu & env.nu
+    │   ├── core/           # boot.nu & toml_pin.nu
+    │   └── mod.nu          # Root command router
+    ├── posix/installers/   # POSIX Stage 0/1 installers (installer_*.sh)
+    └── pwsh/installers/    # Windows Stage 0/1 installers (installer_*.ps1)
 ```

--- a/site/README.md
+++ b/site/README.md
@@ -15,6 +15,6 @@

## Usage

 ```bash
-# Build documentation into the /clause/site directory
-just docs-build
+# Build documentation into site/ via MkDocs
+mkdocs build
 ```

--- a/tests/README.md
+++ b/tests/README.md
@@ -9,16 +9,14 @@

## Directory Function

-***Bootloader Testing:** Validates that Stage 0 launchers (`clause.ps1`, `clause.sh`) correctly isolate `$HOME` and `$USERPROFILE`.
+* **Bootloader Testing:** Validates that Stage 0 launchers (`cx.ps1`, `cx.sh`) correctly isolate `$HOME` and `$USERPROFILE`.

* **Hermeticity Verification:** Asserts that no tool installs, temp files, or configurations escape into host system paths during execution.
-***CLI & Command Routing Tests:** Ensures Nushell command routers (`scripts/console/nu/commands/*.nu`) and Just tasks execute cleanly.
+* **CLI & Environment Tests:** Ensures `config/env/*.toml` symbol expansion and Nushell command routers (`scripts/cli/nu/`) execute cleanly.

 ---

## Structure

 ```text
 tests/
-├── bootloader/     # Tests for clause.ps1 and clause.sh environment confinement
-├── integration/    # System package hydration and Mise driver tests
-└── cloud/          # Mock cloud bursting and detachment verification
+├── env/            # Cross-shell environment invariant tests (run_tests.ps1, test_env.*)
+└── system/         # Automated Stage 0, Stage 1 & hermeticity suites (run_all.nu)
 ```

--- a/.github/CONTRIBUTING.md
+++ b/.github/CONTRIBUTING.md
@@ -51,7 +51,7 @@

# 1. Run the ClauseOS systems & hermeticity assertion suite (tests/system/run_all.nu)

 clause test
-# (Or from outside the workbench: .\start.bat test  |  ./start.sh test)
+# (Or from outside the workbench: .\cx.bat test  |  ./cx.sh test)

# 2. Run cross-shell environment invariant tests (PowerShell, Nushell, POSIX sh)

 pwsh tests/env/run_tests.ps1
--- a/plugins/cx-fastflowlm/metadata.lua
+++ b/plugins/cx-fastflowlm/metadata.lua
@@ -16,7 +16,7 @@
     license = "Apache-2.0",

     -- Optional: Plugin homepage
* homepage = "<https://github.com/vieo-ai/mise-fastflowlm>",

+ homepage = "<https://github.com/vieo-ai/cx-fastflowlm>",

     -- Optional: Legacy version files this plugin can parse
--- a/plugins/cx-unsloth/metadata.lua
+++ b/plugins/cx-unsloth/metadata.lua
@@ -16,7 +16,7 @@
     license = "apache-2.0",

     -- Optional: Plugin homepage

- homepage = "<https://github.com/vieo-ai/mise-unsloth>",

+ homepage = "<https://github.com/vieo-ai/cx-unsloth>",

     -- Optional: Legacy version files this plugin can parse

```

---

Once these doc/README updates are committed, all that remains in **Batch 3** are the **11 physical code, test, and CI fixes** (`DEF-01`, `DEF-03`–`DEF-12`). Ready to generate those code diffs next?
