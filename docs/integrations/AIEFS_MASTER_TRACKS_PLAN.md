# AIEFS In-Place Refactoring & Extension Architecture Plan

**Status:** forensic plan; no repository files moved or changed
**Scope:** native AIEFS site, curriculum, certifications, projects, manuals, practice, and agent tooling
**Baseline inventory:** 20 phase directories, 542 lesson directories, 81 project directories, and multiple encyclopedia/certification surfaces

## Executive Decision

Keep the repository native. Do not port it to MkDocs, replace `site/`, or flatten its existing content model.

The target experience is:

1. **Master Tracks** are the top navigation and the shortest path to ClauseOS work.
2. **AIEFS phases and certifications** remain stable foundation and reference material.
3. **A catalog/track manifest is the canonical index** for navigation, search, llms.txt, and agent consumption.
4. **`site/` is reorganized internally only through compatibility-preserving steps**, so every old URL and script entry remains valid until it is intentionally migrated.
5. **Languages and runtimes are lesson metadata, not a global all-lessons requirement**. Rust, Gleam, Elixir, and `cx` can roll out incrementally.
6. **ClauseOS `cx` is introduced as a local verifier and workspace bridge first**, while Pyodide remains the browser preview for Python-compatible lessons.

## 1. Repository Baseline

### 1.1 Root layout

The repository currently mixes curriculum content, generated site assets, tooling, API code, and companion delivery systems:

- `phases/`: 20 phase trees and 542 lesson directories.
- `projects/`: staged build projects, with `project.json`, `README.md`, stages, solutions, and project tests.
- `certifications/`: independent Claude, Google, AWS, and MCPA programs, tracks, lessons, assessments, and source verification.
- `manuals/`: pinned 101 manuals, captures, figures, and shared templates.
- `cheatsheets/`: evidence-backed cheat sheets and evidence files.
- `glossary/terms.md`: canonical terms, consumed by `site/build.js`.
- `interviews/`: interview bank source and generated interview content.
- `landscape/`, `learning-paths/`, `practice/`: supporting encyclopedia and exercise surfaces.
- `skills/` and `.claude/skills/`: portable and Claude-discovered agent skills.
- `scripts/`: catalog, audits, translation, projects, links, and build automation.
- `site/`: native static site, builders, browser widgets, templates, generated data, playground, figures, tests, and assets.
- `api/` and `lib/`: runtime/API and shared page/render helpers.
- `assets/`, `i18n/`, `book/`, `docs/`, `compare/`, `credits/`, `outputs/`, `research/`, `web/`: special-purpose support surfaces.
- `.github/workflows/`: curriculum, project, practice, playground, manuals, interviews, cheatsheets, translation, and book gates.

This is coherent but overly horizontal. The immediate risk is not path proliferation; it is **two parsers/builders owning the same truths**: README/ROADMAP parsing in `site/build.js`, and filesystem/catalog parsing in `scripts/build_catalog.py`.

### 1.2 Important existing reference seeds

- The AIEFS Rust project is [projects/rust-agent-shell/project.json](</Users/Studio/Downloads/aiefs/projects/rust-agent-shell/project.json>) and [projects/rust-agent-shell/README.md](</Users/Studio/Downloads/aiefs/projects/rust-agent-shell/README.md>). It already demonstrates a bounded Rust stdin/stdout shell, staged grading, and Python/Rust multi-language execution.
- [phases/14-agent-engineering/](</Users/Studio/Downloads/aiefs/phases/14-agent-engineering>) contains agent loops, tools, memory, Claude SDK, multi-agent patterns, observability, and an agent-workbench sequence.
- [phases/16-multi-agent-and-swarms/](</Users/Studio/Downloads/aiefs/phases/16-multi-agent-and-swarms>) contains coordination, handoffs, consensus, negotiation, swarm, and 2026 case studies.
- Claude certificate lessons already include Claude Code team and CI material, notably [certifications/claude/lessons/15-claude-code-for-development-teams/docs/en.md](</Users/Studio/Downloads/aiefs/certifications/claude/lessons/15-claude-code-for-development-teams/docs/en.md>) and memory/rules/SKILL/CI material in lesson 19.
- The Claude route manifest [certifications/claude/tracks/ccar-f.json](</Users/Studio/Downloads/aiefs/certifications/claude/tracks/ccar-f.json>) already has a machine-readable track shape and stable lesson/deep-dive paths.
- The skill ecosystem includes portable and Claude-discovered Agent Skills in [skills/](</Users/Studio/Downloads/aiefs/skills>) and [.claude/skills/](</Users/Studio/Downloads/aiefs/.claude/skills>) and explicitly advertises Claude, Cursor, Codex, OpenClaw, and Hermes compatibility in README and skill docs.
- No checked-in `ClauseOS`, `Seax`, or `cx` implementation/runner convention was found. It must be a new contract and should not be assumed to exist because the name appears in the requested objective.

## 2. Target in-place layout

Do not move all existing folders in one change. Introduce aliases and compatibility shims first.

```text
master-tracks/
  index.json
  carrier-class-engineering/
    track.json
    lessons/
      NN-slug/
        lesson.json
        docs/en.md
        code/
        labs/
        quiz.json
        outputs/
  clauseos-build/
    track.json
    lessons/
  claude-code/
    track.json
    lessons/
  hermes/
    track.json
    lessons/
  openclaw/
    track.json
    lessons/

phases/                    # existing phase encyclopedia; paths remain stable
projects/                  # existing staged projects and new ClauseOS projects
certifications/            # existing certification routes
manuals/                   # existing source-grounded manuals
cheatsheets/               # existing quick-reference encyclopedia
glossary/                  # canonical definitions
interviews/                # existing interview bank
practice/                  # existing browser practice system
skills/                    # portable skills
.claude/skills/            # Claude discovery mirror
```

A top-level `tracks/` alias may be simpler than `master-tracks/`, but `master-tracks/` is unambiguous. Add `master-tracks/` and keep `tracks/` only if a public URL or existing automation explicitly needs it.

## 3. Canonical catalog schema

### 3.1 Extend rather than replace

`python3 scripts/build_catalog.py` should emit schema version 2 with backward-compatible `phases`, `totals`, and lesson records.

```json
{
  "schema_version": 2,
  "sources": {
    "encyclopedia": "phases",
    "certifications": "certifications",
    "master_tracks": "master-tracks",
    "projects": "projects",
    "manuals": "manuals",
    "cheatsheets": "cheatsheets",
    "glossary": "glossary/terms.md"
  },
  "tracks": [],
  "phases": [],
  "certifications": [],
  "projects": [],
  "manuals": [],
  "glossary": [],
  "totals": {}
}
```

Every indexable record should use:

```json
{
  "id": "master/ccefs/01-cx-workspace",
  "kind": "track-lesson",
  "title": "...",
  "path": "master-tracks/carrier-class-engineering/lessons/01-cx-workspace",
  "url": "/tracks/carrier-class-engineering/01-cx-workspace",
  "track": "carrier-class-engineering",
  "stage": 1,
  "status": "planned",
  "languages": ["cx", "rust", "python"],
  "runners": ["cx", "rustc", "python"],
  "prerequisites": ["..."],
  "encyclopedia": ["phases/14-agent-engineering/01-the-agent-loop"],
  "manuals": ["manuals/a2a-101"],
  "cheatsheets": ["cheatsheets/multi-agent-case-studies.md"],
  "project": "projects/rust-agent-shell",
  "lab": "lab/cx.json",
  "outputs": []
}
```

Stable IDs are immutable, even if display titles or slugs change. The existing `phases/<phase>/<lesson>` path remains the canonical encyclopedia ID.

### 3.2 Master track manifest

Each `track.json` should contain:

- `id`, `name`, `summary`, `audience`, `status`, `track_type`
- ordered `levels` or `units`
- stable lesson paths
- prerequisites and external source policy
- `encylopedia_backlinks` to phase lessons
- `certification_links` and `project_links`
- `runners` and minimum local requirements
- `last_verified` and source ledger location

Carrier-Class Engineering should be modeled as the primary ClauseOS engineering track. ClauseOS-specific build tracks should be units inside one ClauseOS route or separate manifests for architecture domains, not a folder dump.

Recommended initial tracks:

- `master-tracks/carrier-class-engineering/track.json`
- `master-tracks/clauseos/track.json`
- `master-tracks/claude-code/track.json`
- `master-tracks/hermes/track.json`
- `master-tracks/openclaw/track.json`

The three runtime tracks can cross-link a shared ClauseOS architecture spine rather than duplicate core labs.

## 4. Navigation and portal hierarchy

### 4.1 Homepage

Make [site/index.html](</Users/Studio/Downloads/aiefs/site/index.html>) lead with:

1. Carrier-Class Engineering
2. ClauseOS build tracks
3. Claude Code / Hermes / OpenClaw tracks
4. Existing AIEFS 20-phase encyclopedia
5. Certifications, projects, manuals, practice, and interview resources

This is a content and link addition; do not replace the existing data-driven sections. A single homepage card component should be fed from `master-tracks/index.json` instead of hard-coded HTML.

### 4.2 Navigation

Extend the shared header and catalog/app discovery to include `Master Tracks`, `AIEFS Encyclopedia`, `Projects`, `Certifications`, `Manuals`, and `Practice`. The existing paths remain aliases.

Recommended clean routes:

- `/tracks` — master track catalog
- `/tracks/<track-id>` — track overview and ordered route
- `/tracks/<track-id>/<lesson-id>` — track lesson
- existing `/learn/...` — 20-phase lesson route
- existing `/lesson?path=...` — compatibility route
- existing `/certifications` and `/certification?...` — unchanged

### 4.3 Lesson page

[site/lesson.html](</Users/Studio/Downloads/aiefs/site/lesson.html>) should receive optional Master Track metadata:

- `track` badge and ordered-track position
- prerequisites, next, and previous track lesson
- `encyclopedia_backlinks` links back to phase/glossary/manual/cheatsheet resources
- a lab panel with `preview`, `local cx`, and `copy command` states
- source verification / last-checked metadata for source-grounded track lessons

The 20-phase lesson route must continue to infer path, title, quiz, and code as it does today.

### 4.4 ROADMAP and llms.txt

Add a Master Tracks section before Phase 0 in [ROADMAP.md](</Users/Studio/Downloads/aiefs/ROADMAP.md>). Keep phase status syntax unchanged. Add one new manifest-backed section to llms.txt generation.

[site/build.js](</Users/Studio/Downloads/aiefs/site/build.js>) currently writes llms.txt and phase data from README/ROADMAP/glossary; see the generation block around [site/build.js](</Users/Studio/Downloads/aiefs/site/build.js>:2700). That parser should consume the canonical catalog for new track records but should retain fallbacks for legacy phase parsing.

## 5. Cross-link contract

A track lesson owns links out to source material, while every AIEFS encyclopedia page remains authoritative and may ignore track context.

Use frontmatter/JSON fields instead of embedding brittle navigation in Markdown:

```yaml
track:
  id: ccefs
  unit: 01
  lesson: 03
encopedia:
  - phases/14-agent-engineering/01-the-agent-loop
  - phases/13-tools-and-protocols/05-tool-schema-design
manuals:
  - manuals/agent-substrate-101
cheatsheets:
  - cheatsheets/multi-agent-case-studies.md
glossary:
  - agent-loop
  - tool-call
project: projects/rust-agent-shell
lab:
  runner: cx
  manifest: lab/cx.json
```

Backlinks should be generated into [site/lesson.html](</Users/Studio/Downloads/aiefs/site/lesson.html>) and catalog data rather than manually repeated in every document. Existing Markdown links remain valid.

## 6. `site/` reorganization plan

### 6.1 Current inventory

A read-only inventory found:

- 27 HTML templates/pages
- 27 CSS files
- 330 JavaScript files
- 1224 PNGs
- 134 SVGs
- 7 JSON files at the immediate site surface
- 6 Markdown files
- 3 MJS test/runtime files
- immediate directories: `agent-skills/`, `anatomy/`, `assets/`, `figures/`, `lib/`, `logos/`, `playground/`

HTML includes the public templates [site/index.html](</Users/Studio/Downloads/aiefs/site/index.html>), [site/lesson.html](</Users/Studio/Downloads/aiefs/site/lesson.html>), certifications, catalog, projects, practice, manuals, and interactive explainers. JS includes build scripts, browser runtimes, figure providers, tests, and generated-content helpers. [site/playground/](</Users/Studio/Downloads/aiefs/site/playground>) contains the browser editor/runtime; [site/playground/src/ui/editor.js](</Users/Studio/Downloads/aiefs/site/playground/src/ui/editor.js>) is the CodeMirror side and [site/playground/src/runtime/](</Users/Studio/Downloads/aiefs/site/playground/src/runtime>) is the Pyodide side.

### 6.2 Proposed modular structure

```text
site/
  builders/          # build*.js and specialized data builders
  templates/         # static html templates copied/generated to root routes
  styles/            # css, with compatibility copies until URL migration
  widgets/           # progress, header, next-step, highlights, etc.
  playground/
    src/             # existing editor/runtime source
    dist/            # generated playground bundle/output
  figures/
    providers/       # existing figures-*.js providers
    project/         # existing figures/projects
    assets/          # existing anatomy/assets/logos/figures assets
  generated/         # data.js, catalog.js, maps, JSON, SEO/manifests
  tests/             # existing test_*.js and test_*.mjs
  public/ or root/   # no move: preserve deployable static roots first
```

Do not generate `dist/` and serve it as a separate deploy root until Vercel/package/build behavior is stable. For phase one, `generated/` should be represented as a manifest or symlink-free conceptual grouping only; physical moves happen later.

### 6.3 Compatibility migration

Keep public URLs and existing script filenames unchanged. Before physical moves:

1. Add `site/builders/` modules and have `site/build.js` import thin wrappers in place.
2. Add `site/widgets/` and `site/styles/` copies only after a CSS/JS import manifest proves every route.
3. Change internal imports, never public asset URLs, in a first pass.
4. After 30 days or one green release, delete old duplicate paths and update only the compatibility redirects/tests.
5. Keep `data.js`, `certification-data.js`, `lesson-seo.json`, `llms.txt`, and `lesson-code/` as generated outputs until their consumers are migrated in one release.

Likely exact import/path changes:

- `site/build.js` require targets move behind `./builders/build-projects.js`, `./builders/build-hubs.js`, `./builders/build-landscape.js`, and so on.
- [site/playground-loader.js](</Users/Studio/Downloads/aiefs/site/playground-loader.js>) and [site/playground.html](</Users/Studio/Downloads/aiefs/site/playground.html>) remain public entry points and point to `./playground/dist/...` only after bundle verification.
- HTML `<link>` and `<script>` paths remain `/style.css`, `/code.css`, `/lesson-markdown.js`, `/progress.js`, and `/playground-loader.js` until aliases are explicitly retired.
- Figure providers remain at root URLs or aliases of `figures/providers/*.js`.
- [site/build-lessons.js](</Users/Studio/Downloads/aiefs/site/build-lessons.js>) and [site/lib/code.js](</Users/Studio/Downloads/aiefs/site/lib/code.js>) become shared modules in `builders/` and `styles/highlighting` respectively.
- Tests move under `site/tests/` only if the CI and workflow path globs are updated at the same time.

## 7. Language pipeline

### 7.1 Current registration

- [languages.json](</Users/Studio/Downloads/aiefs/languages.json>:1) registers human/natural-language translations, not programming languages. It is the canonical registry for lesson/UI translations.
- [LESSON_TEMPLATE.md](</Users/Studio/Downloads/aiefs/LESSON_TEMPLATE.md>:28) recommends Python, TypeScript, Rust, Julia, and Go in frontmatter but the lesson implementation matrix is not enforced from that template.
- [AGENTS.md](</Users/Studio/Downloads/aiefs/AGENTS.md>) states the lesson contract and dependency allowlist; it does not define a machine-readable language registry.
- [scripts/build_catalog.py](</Users/Studio/Downloads/aiefs/scripts/build_catalog.py>:69) recognizes `.py`, `.ts`, `.tsx`, `.js`, `.mjs`, `.rs`, `.jl`, `.go`, `.swift`, and `.ipynb` in code trees.
- [scripts/audit_lessons.py](</Users/Studio/Downloads/aiefs/scripts/audit_lessons.py>:14) audits only phase lesson directories, docs, code presence, quizzes, and internal links. It has no programming-language metadata validation.
- [site/lib/code.js](</Users/Studio/Downloads/aiefs/site/lib/code.js>:3) has a Shiki language allowlist for lesson block rendering, including Rust but not Gleam or Elixir.
- [site/playground/src/ui/languages.js](</Users/Studio/Downloads/aiefs/site/playground/src/ui/languages.js>:1) is the CodeMirror legacy-mode registry and includes Rust, Julia, Go, C, C++, Java, shell, JavaScript, and TypeScript.
- [site/playground/src/ui/editor.js](</Users/Studio/Downloads/aiefs/site/playground/src/ui/editor.js>:1) imports only Python through CodeMirror's full mode; all other modes arrive as legacy modes or plain text from `loadLanguage`.
- [site/playground/src/index.js](</Users/Studio/Downloads/aiefs/site/playground/src/index.js>:1) and [site/playground/src/runtime/](</Users/Studio/Downloads/aiefs/site/playground/src/runtime>) are browser/Pyodide Python-oriented.
- [site/build-lessons.js](</Users/Studio/Downloads/aiefs/site/build-lessons.js>:12) walks phase and certification docs and pre-renders code with Shiki when available.
- [site/build-practice.js](</Users/Studio/Downloads/aiefs/site/build-practice.js>:367) sets practice lesson language as Python; practice also uses Pyodide in [site/practice.js](</Users/Studio/Downloads/aiefs/site/practice.js>:356).
- [scripts/check_quiz_bias.py](</Users/Studio/Downloads/aiefs/scripts/check_quiz_bias.py>:1) only scans `phases/*/*/quiz.json`; it does not scan Master Tracks or certification quizzes unless extended.
- [scripts/link_check.py](</Users/Studio/Downloads/aiefs/scripts/link_check.py>:1) walks repository Markdown and can be applied to track paths by adding roots/globs, not a new external-link implementation.

### 7.2 Partial rollout support

The system does not need every lesson to contain every language. It should support optional `language_variants` for one lesson:

```json
{
  "language_variants": {
    "python": {"status": "primary", "main": "code/main.py", "tests": "code/tests"},
    "rust": {"status": "available", "main": "code/main.rs", "tests": "code/tests"},
    "gleam": {"status": "planned"},
    "elixir": {"status": "planned"},
    "cx": {"status": "preview", "runner": "cx"}
  }
}
```

Audits should validate `available` and `primary` variants only, never fail for `planned`, and should validate `preview` as lab metadata if the implementation is optional. The existing `**Languages:**` text remains a display field and becomes an audit summary of `main.*` files, not a requirement that all listed languages exist.

### 7.3 Add Gleam and Elixir

- Add a programming-language registry separate from `languages.json`, for example `language-registry.json` or `lib/language_registry.json`.
- Add suffixes `.gleam` and `.ex`, `.exs` to `scripts/build_catalog.py`.
- Add Gleam and Elixir to `site/lib/code.js` if Shiki ships stable IDs, otherwise display plain escaped text and mark the exact `lang` alias.
- Add CodeMirror legacy modes only if a maintained package exists; do not add dependencies solely for highlighting. Preserve a fallback plain editor.
- Extend `site/playground/src/ui/languages.js` as a capability registry:
  - `highlight_only`
  - `browser_runnable`
  - `local_runnable`
  - `cx_runnable`
- Elixir is not browser-runnable through the current Pyodide runtime; Gleam can be syntax-highlighted and delegated to local verification unless a browser compiler is deliberately integrated later.

### 7.4 Add Clause/Seax `cx`

- Register `cx` as a programming language and lab runtime separately.
- Add `.cx` and `.seax` suffixes only after the actual ClauseOS tool/file conventions are confirmed. Do not invent syntax or a compiler contract.
- Keep the default `cx` editor read/write mode but make execution a `local` or `bridge` operation, not a Pyodide operation.
- Until a ClauseOS browser runtime exists, `cx` code should render, copy, download, and open in a local workspace; it should never be silently sent through a Python worker.
- Add a runner capability object (`browser`, `local`, `cx`, `disabled`) rather than inferring execution from file suffix.

### 7.5 Rust

Rust is already highlighted and catalogued, but it is not browser-editable/runnable in the current playground. Preserve it as `local_runnable` and add Rust project/demo linking. In `mount()`, the existing `isEditable` and `runNames` logic is Python-only at [site/playground/src/index.js](</Users/Studio/Downloads/aiefs/site/playground/src/index.js>:69); change it through a capability table, not a blanket language switch.

## 8. ClauseOS `cx` universal lab environment

### 8.1 Current checkpoint model

[site/progress.js](</Users/Studio/Downloads/aiefs/site/progress.js>:1) already stores read, build, run, and evidence checkpoints per lesson in local browser storage. [site/progress.js](</Users/Studio/Downloads/aiefs/site/progress.js>:238) exposes set/toggle progress operations. [site/playground.html](</Users/Studio/Downloads/aiefs/site/playground.html>:64) marks a successful playground run as `ran` in browser storage.

This can be reused. Add lesson IDs and runner provenance, not a second progress database:

```json
{
  "runner": "cx",
  "command": "cx test",
  "evidence": "receipts/last-run.json",
  "checkpoint": "ran",
  "source": "local-cx"
}
```

### 8.2 Browser and local split

The browser playground remains a fast preview:

- Python: Pyodide, browser worker, existing editable/scratch behavior
- JavaScript/TypeScript: browser execution only if a bounded runtime is explicitly implemented
- Rust/Gleam/Elixir: syntax preview plus copy/local workspace instructions
- `cx`: local workspace/runner plus optional browser status and receipt viewer

Do not execute arbitrary Rust, Gleam, Elixir, or `cx` inside the Pyodide worker. That would misrepresent browser capabilities and obscure security boundaries.

### 8.3 Proposed lab manifest

Add `labs/lab.json` or `lab.json` in each lab-enabled lesson:

```json
{
  "version": 1,
  "workspace": "learning-artifacts/<lesson-id>",
  "init": ["cx init --lesson <stable-id>"],
  "build": ["cx build"],
  "test": ["cx test --deterministic"],
  "verify": ["cx verify --gate curriculum"],
  "evidence": "receipts/verify.json",
  "checkpoints": ["read", "built", "ran", "evidence"]
}
```

The exact ClauseOS CLI is not specified in this repository. It should be a validated contract after a real `cx` binary/spec is supplied. `cx init`, `cx test`, and `cx verify --gate` are proposed names, not claimed existing behavior.

### 8.4 Companion workspace

Use `projects/` for complete staged builds and `lab/` for a lesson-scale workspace:

- Existing lessons keep `code/main.*` and tests.
- New track lessons add `labs/cx/` as an optional workspace seed.
- Track-level projects add `project.json` and stages like `projects/rust-agent-shell/project.json`.
- [scripts/project_test.py](</Users/Studio/Downloads/aiefs/scripts/project_test.py>) can remain the staged-project grader and gain a `--cx` runner adapter rather than replacing it.
- A deterministic local runner should return machine-readable evidence, exit code, duration, and command provenance.

### 8.5 Agent and llms.txt exposure

[site/build.js](</Users/Studio/Downloads/aiefs/site/build.js>) should add each track lesson's raw Markdown, lab manifest, verification command, and stable ID to llms.txt. Agent skills should expose a route such as:

```console
$ cx init --lesson <stable-id>
$ cx test --deterministic
$ cx verify --gate lesson
```

The skills in [skills/](</Users/Studio/Downloads/aiefs/skills>) and [.claude/skills/](</Users/Studio/Downloads/aiefs/.claude/skills>) should become thin launchers that read the catalog, choose a track lesson, and run the local lab contract. Claude, Codex, OpenClaw, and Hermes should receive the same stable IDs and receive no divergent progress semantics.

### 8.6 Risks

- Python-only progress and Pyodide code assume a browser runtime. Keep browser and local checkpoints separate but visible in one lesson record.
- Certification lessons have existing Python labs and CI assumptions; add `cx` as an optional parallel runner, not a mandatory migration.
- New `cx` commands can break determinism until the binary and evidence schema are pinned.
- Source-grounded tracks may age quickly; every lesson needs source verification metadata and an official-source ledger.
- A local bridge must never imply that browser code is executing `cx` if it is only copying a command or showing a receipt.

## 9. Workflow and audit updates

### 9.1 Canonical checks

Add Master Track discovery to existing workflow globs:

- `master-tracks/**`
- `tracks/**` only if that alias is retained
- `language-registry.json`
- `site/builders/**` after reorganization
- `site/widgets/**`
- `site/styles/**`
- `site/playground/**`
- `lab/**` or per-track `labs/**`

Update both push and pull-request path lists in [`.github/workflows/curriculum.yml`](</Users/Studio/Downloads/aiefs/.github/workflows/curriculum.yml>) and relevant project/playground/manual workflow globs.

### 9.2 Path migrations

Audit and catalog scripts should accept a canonical root registry:

```json
{
  "phase_root": "phases",
  "master_track_root": "master-tracks",
  "certification_root": "certifications",
  "project_root": "projects",
  "manual_root": "manuals",
  "practice_root": "practice"
}
```

Required script changes:

- [scripts/audit_lessons.py](</Users/Studio/Downloads/aiefs/scripts/audit_lessons.py>:14): optional Master Track lesson discovery, language variant validation, lab manifest validation, and stable-ID uniqueness.
- [scripts/audit_certifications.py](</Users/Studio/Downloads/aiefs/scripts/audit_certifications.py>): include `master_track_refs` and source-verification fields only where a track consumes certification lessons.
- [scripts/build_catalog.py](</Users/Studio/Downloads/aiefs/scripts/build_catalog.py>:315): merge phases, tracks, certifications, projects, manuals, and cross-links under schema 2.
- [scripts/check_quiz_bias.py](</Users/Studio/Downloads/aiefs/scripts/check_quiz_bias.py>:1): configurable quiz globs for phase, certification, and track lessons.
- [scripts/link_check.py](</Users/Studio/Downloads/aiefs/scripts/link_check.py>:1): scan Master Track Markdown and track relative links; internal resolution stays in audit_lessons/lab validators.
- [scripts/run_lesson_tests.py](</Users/Studio/Downloads/aiefs/scripts/run_lesson_tests.py>): discover runner metadata and execute only declared variants.
- [scripts/project_test.py](</Users/Studio/Downloads/aiefs/scripts/project_test.py>): add optional `cx` runner and machine-readable evidence.

## 10. Phased implementation roadmap

### Phase 1 — Site and index cleanup

1. Freeze public URLs and add route/link tests before moving files.
2. Add Master Track placeholders in catalog schema but render none publicly.
3. Add compatibility aliases and a canonical asset manifest.
4. Extract `build.js`'s track-independent data parsers into `site/builders/` without deleting old modules.
5. Organize internal copies of CSS/JS only after all links are known.

**Gate:** no public route changes, no generated file drift, and all existing site tests pass.

### Phase 2 — Language pipeline expansion

1. Add a separate programming-language registry and runner capability table.
2. Extend catalog code suffixes and lesson metadata.
3. Add Rust local-run UI and Gleam/Elixir highlight fallbacks.
4. Add `.cx` highlighting only after the real syntax/CLI contract is supplied.
5. Make `build-lessons.js` and quiz/link audits accept optional language variants.

**Gate:** existing Python/TypeScript lessons run unchanged; a lesson can be Python+Rust today and add Gleam/Elixir/`cx` later.

### Phase 3 — Master Track scaffolding and navigation

1. Create `master-tracks/index.json` and the five track manifests.
2. Add schema-2 catalog records and track route builders.
3. Extend `site/index.html`, header/catalog, lesson page, ROADMAP, and llms.txt.
4. Link existing AIEFS lessons, Claude certification lessons, and Rust project stages.
5. Keep track lessons hidden/planned until minimum content exists.

**Gate:** track navigation, stable IDs, prerequisites, and cross-links work while every old route remains green.

### Phase 4 — `cx` lab integration

1. Confirm the real `cx` binary, init/test/verify commands, workspace format, and evidence schema.
2. Add lab manifests and a small local bridge/launcher.
3. Integrate `AIFSProgress` checkpoint sources and receipt evidence.
4. Pilot the bridge on the Rust agent shell and one Phase 14 lesson.
5. Add OpenClaw/Hermes/Claude Code track commands only after they share the same lab contract.

**Gate:** one local `cx` lesson is deterministic, testable, evidence-bearing, and independently verifiable; existing Pyodide/Python remains operational.

### Phase 5 — Authoring Master Tracks

1. Author Carrier-Class Engineering as the ClauseOS architecture spine.
2. Add ClauseOS-specific build units for runtime, tools, memory, safety, operations, and release.
3. Create Claude Code, Hermes, and OpenClaw adaptation routes as thin track overlays.
4. Add staged projects and source ledgers.
5. Add track-only assessments and cross-links, while preserving certification and phase quiz schemas.

**Gate:** each published lesson has stable ID, source ledger, lab, quiz/assessment, verifier, output, and AIEFS backlinks.

## 11. Verification matrix

Run these exact commands at each relevant gate. The baseline run attempted in this environment could not execute `python3`; the Windows shell reports that Python is not installed or aliased.

### Baseline and Phase 1

```bash
python3 scripts/audit_lessons.py
python3 scripts/audit_certifications.py
python3 scripts/check_quiz_bias.py --check
python3 scripts/build_catalog.py --stdout
python3 scripts/link_check.py --strict
node site/build.js
node --test site/test_*.js
node site/build-search.js
```

After `node site/build.js`, restore generated [site/data.js](</Users/Studio/Downloads/aiefs/site/data.js>) if the repository's documented workflow requires it: `git checkout -- site/data.js`.

### For a touched phase lesson

```bash
cd phases/NN-phase/MM-lesson/code
python3 main.py
python3 -m unittest discover tests -v
```

Use the language equivalent for Rust, Go, Julia, TypeScript, Gleam, Elixir, or `cx` runners once declared in `language_variants`.

### For a touched certification

```bash
python3 scripts/audit_certifications.py
python3 scripts/backfill_certification_references.py --check
python3 scripts/check_mcpa_wire.py
python3 scripts/test_check_mcpa_wire.py
```

Run each changed certification lesson's `code/main.py` and `code/tests/test_main.py` using the existing CI pattern.

### For Master Track changes

```bash
python3 scripts/audit_lessons.py --track master-tracks
python3 scripts/check_quiz_bias.py --check --glob "master-tracks/*/lessons/*/quiz.json"
python3 scripts/link_check.py --path master-tracks --strict
python3 scripts/build_catalog.py --stdout
node site/build.js
node --test site/test_catalog.js
node --test site/test_lesson_code.js
node --test site/test_lesson_math.js
node --test site/test_asset_cache.js
```

When these flags are implemented, validate them as part of the script change; do not silently add `--track` behavior with no tests.

### For `cx` changes

```bash
python3 scripts/audit_lessons.py
python3 scripts/audit_certifications.py
python3 scripts/project_test.py rust-agent-shell --all --solution --strict
python3 scripts/project_test.py rust-agent-shell --all --path learning-artifacts/rust-agent-shell --strict
cx init --lesson <stable-id>   # proposed, requires confirmed cx CLI
cx test --deterministic        # proposed
cx verify --gate lesson        # proposed
node site/build.js
node --test site/test_playground_build.js
node --test site/test_playground_runtime*.mjs
```

The three `cx` commands are migration-contract proposals, not statements that these commands exist today.

### Site and workflow gates

```bash
node site/build-cheatsheets.js --check
node site/build-cheatsheets.js --check-quality
node --test site/test_manuals.js
node scripts/audit_manuals.js
node site/build.js
node --test site/test_*.js
CHROME_PATH=<chrome> NODE_PATH=<dir with puppeteer-core>/node_modules node scripts/audit_lesson_figures.js
```

Before pushing, retain the repository's existing rule from [AGENTS.md](</Users/Studio/Downloads/aiefs/AGENTS.md>): no generated `catalog.json`, no tracked `site/data.js` changes, no `package-lock.json`, and no modifications that break existing public routes.

## 12. Highest-risk decisions to resolve before implementation

1. The actual ClauseOS/Seax `cx` CLI, file format, browser bridge, and evidence schema.
2. Whether Master Track lessons are authored in `master-tracks/` or derived dynamically from external manifests.
3. Whether Rust, Gleam, Elixir, and `cx` are independent lesson variants or track-specific runtime overlays.
4. Whether local `cx` evidence should use `AIFSProgress` browser storage, a companion evidence file, or both.
5. Whether the project catalog and the master track catalog share one manifest parser or remain independent until a compatibility layer proves sufficient.
6. Whether `site/` physical directories move in a later PR or only internal modules/imports move after route tests are established.

## 13. Final recommendation

Use one canonical catalog, one track manifest contract, one language/runner capability registry, and one lab manifest. Keep every old phase, certification, project, and public URL stable. Introduce Master Tracks as overlays and navigation first; expand runtimes second; integrate `cx` through a verified local bridge third; and publish ClauseOS-building lessons only after source verification and deterministic lab evidence are in place.
