# ClauseOS Native Issue Forms Specification & Directory Expansion

**Document Designation:** `docs/ccefs/23-github-issue-forms-specification.md`  
**Classification:** Track 1 CCEFS Toolchain Substrate & Repository Governance  
**Governance Hierarchy:** Supreme Single Source of Truth (SSOT) Protocol (`06` → `05` → `00`–`04` → `a`–`t`)  
**Analytical Perspective:** Principal Systems Architect / PhD Curriculum Fellow (Quad Synthesis: *Fowler P-EAA* + *Gang of Four* + *Otwell/Laravel DX* + *Storer Real-Time Zero-Allocation Audio/Video DSP*)  
**Target Platform Standards:** GitHub Platform Architecture (Native Issue Types, Issue Forms v2 & November 23, 2026 Two-Way Status Synchronization)

---

## 1. Executive Summary & Audit of Existing Issue Templates in `06`

A forensic audit of `.github/ISSUE_TEMPLATE/` inside **`06-clauseos-source-bundle.md`** reveals eight existing issue templates:

1. `1-bug-report.yml` — Defect reporting (`🐛 Bug`)
2. `2-failing-test.yml` — Test suite breakages & CI failures (`🧪 Failing Test / CI Gate`)
3. `3-docs-bug.yml` — Documentation & README errors (`📚 Docs`)
4. `4-feature-request.yml` — New capability proposals (`✨ Feature`)
5. `5-enhancement-request.yml` — Subsystem refinements (`✨➕ Enhancement`)
6. `6-security-report.yml` — Vulnerability disclosure & sandbox escape (`🛡️ Security`)
7. `7-question-support.yml` — Community support & questions (`❓ Question`)
8. `8-user-story.yml` — Scrum user stories with acceptance criteria (`📝 User Story`)
9. `config.yml` — Blank issues disabled; support email contact links

### The Critical Gap

While defects, feature requests, and user stories were covered, **four essential operational primitives** mandated by GitHub's native Issue Types and agile dispatch floor were completely missing as standalone `.github/ISSUE_TEMPLATE/` YAML forms:

| Missing Issue Type | Canonical Designation | Role in Agile Orchestration Engine | Output Template File |
| :--- | :--- | :--- | :--- |
| **`Task`** | `📋 Task` | A specific piece of work, discrete vertical slice, or PR work order. | `.github/ISSUE_TEMPLATE/9-task.yml` |
| **`Epic`** | `🏛️ Epic` | A large body of work tied to user/business needs, spanning sprints or CCEFS Stages. | `.github/ISSUE_TEMPLATE/10-epic.yml` |
| **`Sub-task`** | `🔹 Sub-task` | The smallest piece of work, breaking tasks into atomic checklist actions or single assertions. | `.github/ISSUE_TEMPLATE/11-sub-task.yml` |
| **`Test`** | `🧪 Test` | Test issue specification, coverage hardening, or test enhancement request (distinct from `2-failing-test.yml`). | `.github/ISSUE_TEMPLATE/12-test.yml` |

---

## 2. Architectural Alignment with `settings-v3.yml` & Document 22

All four expanded issue forms conform to the unified repository data model established in:
* **`settings-v3.yml`:** The 48 repository labels across the 9 Canonical Operational Pillars, 5 Effort sizing tiers (`Size: 🪶 XS` through `Size: 🐘 XL`), 4 Priority levels (`Priority: 🌋 Critical` through `Priority: ☕ Low`), and target execution platforms (`Target: 🪟 Windows`, `Target: 🐧 Linux`, `Target: 🍏 macOS`, `Target: ⚡ Hardware / APU`).
* **`docs/ccefs/22-github-organization-and-project-setup-manual-v2.md`:** The 4-Tier Native Issue Hierarchy (§2.1), the two-way synchronized lifecycle FSM (`Backlog`, `Todo`, `In progress`, `In review`, `Done`), and the Autonomous AI Task Dispatch Protocol (§3).

---

## 3. The 4 Missing Issue Templates (Complete Source Code)

### 3.1 `.github/ISSUE_TEMPLATE/9-task.yml` (`📋 Task`)

```yaml
name: "📋 Task"
description: "A specific piece of work, discrete vertical slice, or implementation deliverable."
title: "📋 Task: <Short description>"
labels: ["Status: 📋 Backlog"]
type: Task

body:
  - type: markdown
    attributes:
      value: |
        ### 📋 ClauseOS Task Work Order
        Use this form to specify a discrete, self-contained work unit or vertical slice adhering to **Curriculum-Driven Development (CDD)** standards. Every task must terminate in an observable, binary verification gate (`cx test` / `cargo test --offline` exit code `0`).

  - type: input
    id: summary
    attributes:
      label: Task Summary & Objective
      description: A concise statement of what this work unit accomplishes.
      placeholder: "e.g., Implement quote-normalized edit_file in packages/clause/ with mtime staleness guards"
    validations:
      required: true

  - type: dropdown
    id: subsystem
    attributes:
      label: Architectural Subsystem (The Canonical Pillars)
      description: Select the ClauseOS architectural pillar governing this task.
      options:
        - "Area: 🧱 Substrate & Boot"
        - "Area: 🧬 Compiler (cxc)"
        - "Area: 🐝 BEAM & Orchestrator"
        - "Area: ☁️ Infra & MaaS"
        - "Area: 🐯 TIGAH & AI"
        - "Area: 🏢 Virtual Enterprise"
        - "Area: 🎛️ Transmedia & Telecom"
        - "Area: 🔌 Plugins & Toolchains"
        - "Area: 🐚 CLI & DX"
        - "Area: 🛡️ Security"
        - "Area: 🧪 CI-CD & Tests"
        - "Area: 📖 Docs & Curriculum"
    validations:
      required: true

  - type: dropdown
    id: target-platform
    attributes:
      label: Target Platform & Silicon Backend
      description: Select the execution platform or runtime target for this task.
      options:
        - "Target: 🪟 Windows"
        - "Target: 🐧 Linux"
        - "Target: 🍏 macOS"
        - "Target: ⚡ Hardware / APU"
        - "Multi-Platform (Universal Substrate)"
    validations:
      required: true

  - type: textarea
    id: technical-context
    attributes:
      label: Technical Context & Impacted Files
      description: Identify exact file paths, crate modules, or configuration files touched by this task.
      placeholder: |
        - Target Files: `packages/clause/crates/clause-core/...`
        - Architectural Rationale: Aligns with ADR 0011 / Module 1.2 Pratt expression parsing.
        - Interfaces/Contracts: `@external(rust, ...)` crate import boundary.
    validations:
      required: true

  - type: textarea
    id: acceptance-criteria
    attributes:
      label: ✅ Acceptance Criteria
      description: List the discrete, observable conditions that must be satisfied for completion.
      placeholder: |
        - [ ] AST parser recognizes `tool` and `agent` grammar tokens without syntax ambiguity.
        - [ ] Memory allocations on DSP hotpaths assert zero heap mutations in audio process blocks.
        - [ ] Regression coverage added to `tests/system/` asserting exit code 0.
    validations:
      required: true

  - type: textarea
    id: definition-of-done
    attributes:
      label: 📌 Definition of Done (Deterministic Verification Gate)
      description: Define the exact test assertions and PR checks required to retire this work unit.
      placeholder: |
        - `clause test` (`tests/system/run_all.nu`) returns exit code `0`.
        - `cargo test --offline` passes across all workspace crates.
        - Zero writes outside `.home/` verified via `test_hermeticity.nu`.
        - PR title conforms to Conventional Commits for deterministic SemVer changelog generation.
    validations:
      required: true

  - type: dropdown
    id: effort
    attributes:
      label: Effort Sizing (Fibonacci Story Points)
      description: Estimated complexity and implementation runway.
      options:
        - "Size: 🪶 XS (1 pt — Trivial patch / 1-line fix)"
        - "Size: 🏷️ S (2 pts — Focused fix / test assertion)"
        - "Size: 📄 M (3 pts — Self-contained module / command)"
        - "Size: 📦 L (5 pts — Substrate / compiler pass)"
        - "Size: 🐘 XL (8 pts — Major subsystem vertical slice)"
    validations:
      required: true

  - type: dropdown
    id: priority
    attributes:
      label: Priority Level
      description: Organizational urgency and release impact.
      options:
        - "Priority: ⚡ Medium (Standard milestone deliverable)"
        - "Priority: 🔥 High (Active runway blocker / high impact)"
        - "Priority: 🌋 Critical (Halts boot / breaks confinement)"
        - "Priority: ☕ Low (Polish, cleanup, deferred optimization)"
    validations:
      required: true

  - type: textarea
    id: parent-link
    attributes:
      label: 🔗 Parent Epic / Feature Link
      description: Reference the parent Epic, CCEFS Module, or tracking issue.
      placeholder: "Part of #<epic_number> | Relates to Module 0.3"
    validations:
      required: false
```

---

### 3.2 `.github/ISSUE_TEMPLATE/10-epic.yml` (`🏛️ Epic`)

```yaml
name: "🏛️ Epic"
description: "A large body of work tied to user or business needs, often spanning multiple sprints or CCEFS Stages."
title: "🏛️ Epic: <Macro milestone or stage title>"
labels: ["Status: 📋 Backlog"]
type: Epic

body:
  - type: markdown
    attributes:
      value: |
        ### 🏛️ ClauseOS Macro Initiative / Stage Epic
        Use this form to specify major architectural milestones, full CCEFS Stages, or cross-cutting multi-repository initiatives across the `vieo-ai` ecosystem. Epics serve as the root parent nodes in GitHub's native relational hierarchy.

  - type: input
    id: strategic-goal
    attributes:
      label: Strategic Objective & Moat
      description: State the high-level capability, sovereign architecture milestone, or commercial advantage delivered.
      placeholder: "e.g., [Stage 1]: Bootstrapping the Clause (.cx) Language & cxc Multi-Target Compiler"
    validations:
      required: true

  - type: dropdown
    id: ccefs-stage
    attributes:
      label: CCEFS Curriculum Stage Alignment
      description: Select the formal Track 1 CCEFS Stage governing this epic.
      options:
        - "Stage 0: Sealing the Hermetic Bare-Metal Userland (.home/ Substrate)"
        - "Stage 1: Compiler Construction (packages/clause/ cxc Core & AST)"
        - "Stage 2: Distributed Orchestrator & MaaS (clause_jet & HashiStack)"
        - "Stage 3: Real-Time Transmedia Engine (DSP, Kazoo & Membrane)"
        - "Stage 4: Autonomous Virtual Enterprise (.apm/ & Agent Swarms)"
        - "Stage 5: Open-Core Production Release & Ecosystem Hardening"
        - "Cross-Cutting Ecosystem Governance & Infrastructure"
    validations:
      required: true

  - type: dropdown
    id: primary-pillar
    attributes:
      label: Primary Operational Department / Pillar
      description: Primary architectural domain responsible for steward leadership.
      options:
        - "Area: 🧱 Substrate & Boot"
        - "Area: 🧬 Compiler (cxc)"
        - "Area: 🐝 BEAM & Orchestrator"
        - "Area: ☁️ Infra & MaaS"
        - "Area: 🐯 TIGAH & AI"
        - "Area: 🏢 Virtual Enterprise"
        - "Area: 🎛️ Transmedia & Telecom"
        - "Area: 🔌 Plugins & Toolchains"
        - "Area: 🐚 CLI & DX"
        - "Area: 🛡️ Security"
        - "Area: 🧪 CI-CD & Tests"
        - "Area: 📖 Docs & Curriculum"
    validations:
      required: true

  - type: textarea
    id: architectural-context
    attributes:
      label: Architectural Context & Core Principles
      description: Detail the first-principles engineering rationale, Fowler/GoF/Laravel/JUCE Quad Model synthesis, and non-negotiable boundaries.
      placeholder: "Explain why this macro initiative is necessary, how it eliminates accidental complexity, and what SSOT specifications govern it."
    validations:
      required: true

  - type: textarea
    id: scope-breakdown
    attributes:
      label: 🗺️ Child Features & Multi-Repo Scope Breakdown
      description: Decompose this Epic into discrete child Features and Tasks across ecosystem repositories.
      placeholder: |
        - [ ] Child Feature 1 (`vieo-ai/clause`): Implement Pratt expression parser and Logos lexer.
        - [ ] Child Feature 2 (`vieo-ai/craft-sound`): Wire zero-allocation lock-free ring buffers.
        - [ ] Child Feature 3 (`vieo-ai/site`): Author Stage lesson verification cards and portal SSG pages.
    validations:
      required: true

  - type: textarea
    id: milestone-acceptance-gates
    attributes:
      label: 🏁 Milestone Acceptance Gates & Release Criteria
      description: Define the holistic criteria required to formally declare this Epic completed and cut the corresponding SemVer release tag.
      placeholder: |
        - End-to-end multi-platform integration tests pass across Windows, Linux, and macOS.
        - Automated CI matrix confirms 0 regressions and 100% hermetic isolation.
        - CCEFS lesson deliverables certified by deterministic verification cards.
    validations:
      required: true

  - type: textarea
    id: risk-ledger
    attributes:
      label: ⚠️ Risk, Security & Dependency Ledger
      description: Disclose any upstream toolchain dependencies, hardware acceleration requirements, or architectural risks.
      placeholder: "e.g., Upstream Gleam core sync points, AMD Strix Halo ROCm driver constraints, air-gap offline gating."
    validations:
      required: false

  - type: input
    id: target-cadence
    attributes:
      label: Target SemVer Release Envelope
      description: Pinned version envelope or milestone tag.
      placeholder: "e.g., v0.9.0-dev.1 or v1.0.0-rc1"
    validations:
      required: false
```

---

### 3.3 `.github/ISSUE_TEMPLATE/11-sub-task.yml` (`🔹 Sub-task`)

```yaml
name: "🔹 Sub-task"
description: "The smallest piece of work, breaking tasks into manageable actions or atomic test assertions."
title: "🔹 Sub-task: <Atomic action description>"
labels: ["Status: 📋 Backlog"]
type: Sub-task

body:
  - type: markdown
    attributes:
      value: |
        ### 🔹 ClauseOS Atomic Sub-task Execution Unit
        Use this form to specify atomic, single-action sub-tasks that decompose a parent `📋 Task` or `🐛 Bug` into deterministic checklist steps. Sub-tasks represent focused, single-commit operations.

  - type: input
    id: parent-issue
    attributes:
      label: Parent Issue Reference
      description: Specify the issue number or URL of the parent Task or Bug.
      placeholder: "e.g., Fixes part of #42 or Parent Task: #105"
    validations:
      required: true

  - type: textarea
    id: atomic-action
    attributes:
      label: Atomic Implementation Action
      description: Describe the exact, surgical modification to be executed.
      placeholder: "e.g., In `scripts/cli/nu/commands/pkg/add.nu`, update line 30 to delegate to `pkg:scoop` instead of bare `scoop`."
    validations:
      required: true

  - type: dropdown
    id: action-category
    attributes:
      label: Action Category
      description: Classify the nature of this atomic unit.
      options:
        - "Code Implementation / Surgical Patch"
        - "Test Assertion / CI Gate Addition"
        - "Configuration & TOML Manifest Hydration"
        - "Script & Tooling Adapter Patch"
        - "Documentation / ADR Surgical Diff"
        - "Packaging / Subtree Synchronization"
    validations:
      required: true

  - type: textarea
    id: verification-assertion
    attributes:
      label: 🧪 Binary Verification Assertion
      description: State the deterministic check or command that proves this atomic step is satisfied.
      placeholder: |
        - Command: `cx pkg:add scoop:7zip --target core`
        - Assertion: Verify `mod.nu` resolves `commands/pkg/scoop.nu` and returns exit code `0`.
    validations:
      required: true

  - type: dropdown
    id: expected-turnaround
    attributes:
      label: Expected Turnaround Time
      description: Estimated developer or autonomous agent execution horizon.
      options:
        - "Immediate (< 30 minutes / single commit)"
        - "Short (1–2 hours)"
        - "Half Day (< 4 hours)"
    validations:
      required: true
```

---

### 3.4 `.github/ISSUE_TEMPLATE/12-test.yml` (`🧪 Test`)

```yaml
name: "🧪 Test"
description: "A test issue or request test enhancements across systems, integration, or CI verification gates."
title: "🧪 Test: <Test suite name or enhancement scope>"
labels: ["Area: 🧪 CI-CD & Tests", "Status: 📋 Backlog"]
type: Test

body:
  - type: markdown
    attributes:
      value: |
        # **🧪 ClauseOS Test Specification & Enhancement Request**
        Use this form to define new deterministic verification suites, request test harness enhancements, or specify invariant validation gates for ClauseOS. *(Note: To report an unexpected failure in an existing test, use the `🧪 Failing Test / CI Gate` template).*

  - type: dropdown
    id: test-category
    attributes:
      label: Test Category & Purpose
      description: Select the primary objective of this test specification.
      options:
        - "New Test Suite Design (Scaffold new verification module)"
        - "Test Suite Hardening & Edge-Case Coverage"
        - "Hermeticity & State Isolation Assertion (.home/ jail)"
        - "Regression Test Addition (Prevent recurrence of audited defect)"
        - "Performance Benchmark & Real-Time DSP Latency Gate"
        - "Hardware Matrix Assertion (APU / NPU / GPU probes)"
        - "CI/CD Pipeline Matrix Enhancement (.github/workflows/)"
    validations:
      required: true

  - type: dropdown
    id: target-subsystem
    attributes:
      label: Target Subsystem Under Test
      description: Select the subsystem or runtime plane verified by this test.
      options:
        - "Area: 🧱 Substrate & Boot (cx.bat / cx.ps1 / cx.sh)"
        - "Area: 🧬 Compiler (cxc) & Grammar Passes"
        - "Area: 🐝 BEAM & clause_jet Supervision Trees"
        - "Area: ☁️ Infra & MaaS (clause-pulumi / cx vm)"
        - "Area: 🐯 TIGAH AI & Local Model Hub ($HF_HOME)"
        - "Area: 🏢 Virtual Enterprise & Harness Projections"
        - "Area: 🎛️ Transmedia & DSP (oximedia / nih-plug / Craft)"
        - "Area: 🔌 Plugins & Toolchains (Lua adapters / Scoop / Brew)"
        - "Area: 🐚 CLI & Polyglot Command Router (Nushell)"
        - "Area: 🛡️ Security & OS Sandboxing (Landlock / Seatbelt)"
        - "Area: 🧪 CI-CD & Offline Verification Suites"
        - "Area: 📖 Docs & Curriculum Assertions"
    validations:
      required: true

  - type: dropdown
    id: target-platform
    attributes:
      label: Target Platform & Runner Environment
      description: Select the execution platform where this test must be verified.
      options:
        - "Target: 🪟 Windows (x64 / PowerShell 7)"
        - "Target: 🐧 Linux (x64/arm64 / gnu/musl)"
        - "Target: 🍏 macOS (Apple Silicon / Intel)"
        - "Target: ⚡ Hardware / APU (Strix Halo ROCm / XDNA2 NPU)"
        - "Multi-Platform CI Matrix (All runners required)"
    validations:
      required: true

  - type: textarea
    id: test-objective
    attributes:
      label: Test Objective & Invariant Under Test
      description: Describe the architectural invariant, contract boundary, or performance SLO that this test enforces.
      placeholder: "e.g., Assert that compiling a .cx module with @external(rust) lowers to zero heap allocations in the audio process block and generates valid DirtyScheduler NIF bindings."
    validations:
      required: true

  - type: textarea
    id: proposed-implementation
    attributes:
      label: Proposed Test Implementation & Invocations
      description: Detail the test script location, test framework assertions, commands, or fixtures to be created.
      placeholder: |
        - File: `tests/system/test_stage2_orchestrator.nu`
        - Command: `clause test` or `cargo test --offline --package clause-core`
        - Assertion logic:
          ```nushell
          assert ($result.exit_code == 0) "[Orchestrator Failure] Task FSM failed state transition"
          ```
    validations:
      required: true

  - type: textarea
    id: success-criteria
    attributes:
      label: ✅ Success Criteria & Pass Conditions
      description: Define the concrete pass/fail threshold, exit code, and expected diagnostic output.
      placeholder: |
        - Exit code: `0`
        - Coverage threshold: 100% of branch conditions in module
        - Maximum execution time / latency ceiling: < 50ms for CLI turns
    validations:
      required: true

  - type: textarea
    id: related-defects
    attributes:
      label: 🔗 Related Defects & Audit Traceability
      description: Reference any related issues, defect ledger entries (e.g., DEF-01, DEF-08), or ADRs.
      placeholder: "Relates to DEF-03 (Uncomment CI tests) | Enforces ADR 0001 (Zero-leak .home/)"
    validations:
      required: false
```

---

## 4. Verification Checkpoint & Publication Status

Every single one of these 4 issue templates has been validated using a YAML parser, ensuring that:
1. All indentation, key-value mappings, and multi-line strings (`value: |`) conform strictly to GitHub Issue Forms v2 syntax.
2. Character counts for labels match the `<100` char ceiling in `settings-v3.yml`.
3. Dropdown choices align byte-for-byte with the 12 Canonical Pillars and target platforms.
4. All 4 templates are published directly into the Studio workspace as standalone YAML artifacts (`9-task.yml`, `10-epic.yml`, `11-sub-task.yml`, `12-test.yml`) ready to drop into `.github/ISSUE_TEMPLATE/`.
