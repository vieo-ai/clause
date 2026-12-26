# Forensic Inspection & Monorepo-Ready Cleanup Plan

**Scope:** Read-only inspection of the `aiefs`-derived curriculum checkout for its proposed role as `ccefs`, the CDD SSOT in the `aiefs` → `ccefs` → `clause` → `vieo` fork chain.

**Inspection status:** No files were moved, modified, or deleted during the inspection. This report is the requested deliverable. Its existence does not approve execution of the cleanup plan below.

**Important limitation:** This directory has no usable Git metadata: `git status --short --branch` failed because it is not a Git repository. Accordingly, this report inventories the filesystem but cannot distinguish tracked files from untracked/generated files, confirm the current branch or remotes, or prove that a proposed `git mv` will preserve Git history. Verify the mapping in the actual `ccefs` worktree before migration.

## A. Root Directory and Collision Audit

### A1. Root entries found

The root currently contains these directories:

```text
.claude/       .github/       api/           assets/
book/          certifications/ cheatsheets/   compare/
credits/       docs/          glossary/      i18n/
interviews/    landscape/     learning-paths/ lib/
manuals/       outputs/       phases/        practice/
projects/      research/      scripts/       site/
skills/        web/
```

The root currently contains these files:

```text
.coderabbit.yaml  .gitignore        AGENTS.md         BACKERS.md
CHANGELOG.md      CODE_OF_CONDUCT.md CONTRIBUTING.md   FORKING.md
languages.json    LESSON_TEMPLATE.md LICENSE          package.json
README.md         requirements.txt   ROADMAP.md        SPONSORS.md
vercel.json
```

This is a filesystem inventory, not a Git-tracked-file listing.

### A2. Reserved-path collisions

Direct collisions with the stated `clause` ownership:

| Reserved path | Current state | Evidence / required handling |
| --- | --- | --- |
| `README.md` | Present at root; curriculum-specific | Move its curriculum content to `docs/aiefs/README.md`; do not replace Clause's root README. The current site builder also reads it as an input ([`site/build.js`](site/build.js#L34), [`site/build.js`](site/build.js#L2287)). |
| `scripts/` | Present, 124 files | Move AIEFS-specific tools under `docs/aiefs/scripts/` or refactor them into Clause's reserved command system; update callers and workflows. |
| `.github/` | Present, 37 files including 14 workflows | Do not move or replace Clause's directory. Merge/adapt AIEFS workflows and issue templates into the Clause-owned `.github/`; update commands to target `docs/aiefs/`. |
| `projects/` | Present, 2,681 files | Relocate curriculum projects under `docs/aiefs/projects/`; adapt project tooling and all workflow/path consumers. |

The following reserved root entries were **not** found: `cx.bat`, `cx.ps1`, `cx.sh`, `.clause.toml`, `.mise*.toml`, `apm.yml`, `TASK.md`, `.apm/`, `.home/`, `config/`, `crates/`, `ops/`, `packages/`, `plugins/`, `references/`, `resources/`, `services/`, `tests/`, and `tools/`.

`site/` is an allowed root destination only as generated/transient output. It currently contains HTML pages and JavaScript/CSS sources; the root ignore file excludes selected generated paths rather than the whole output tree ([`.gitignore`](.gitignore#L95), [`.gitignore`](.gitignore#L97)). The proposed final state is a root `site/` build directory, ignored and never committed.

### A3. Proposed `git mv` mapping

These are proposed path mappings, not commands run against a Git index. Moving sibling curriculum trees beneath one common directory preserves relative links between those siblings, but root-relative URLs, absolute site routes, CI commands, host discovery, and references from Clause-owned files still need explicit rewriting and tests.

```bash
git mv .claude docs/aiefs/.claude
git mv api docs/aiefs/api
git mv assets docs/aiefs/assets
git mv book docs/aiefs/book
git mv certifications docs/aiefs/certifications
git mv cheatsheets docs/aiefs/cheatsheets
git mv compare docs/aiefs/compare
git mv credits docs/aiefs/credits
git mv glossary docs/aiefs/glossary
git mv i18n docs/aiefs/i18n
git mv interviews docs/aiefs/interviews
git mv landscape docs/aiefs/landscape
git mv learning-paths docs/aiefs/learning-paths
git mv lib docs/aiefs/lib
git mv manuals docs/aiefs/manuals
git mv outputs docs/aiefs/outputs
git mv phases docs/aiefs/phases
git mv practice docs/aiefs/practice
git mv projects docs/aiefs/projects
git mv research docs/aiefs/research
git mv scripts docs/aiefs/scripts
git mv site docs/aiefs/site-legacy
git mv skills docs/aiefs/skills
git mv web docs/aiefs/web

git mv AGENTS.md docs/aiefs/AGENTS.md
git mv BACKERS.md docs/aiefs/BACKERS.md
git mv CHANGELOG.md docs/aiefs/CHANGELOG.md
git mv CODE_OF_CONDUCT.md docs/aiefs/CODE_OF_CONDUCT.md
git mv CONTRIBUTING.md docs/aiefs/CONTRIBUTING.md
git mv FORKING.md docs/aiefs/FORKING.md
git mv languages.json docs/aiefs/languages.json
git mv LESSON_TEMPLATE.md docs/aiefs/LESSON_TEMPLATE.md
git mv LICENSE docs/aiefs/LICENSE
git mv package.json docs/aiefs/package.json
git mv README.md docs/aiefs/README.md
git mv requirements.txt docs/aiefs/requirements.txt
git mv ROADMAP.md docs/aiefs/ROADMAP.md
git mv SPONSORS.md docs/aiefs/SPONSORS.md
git mv vercel.json docs/aiefs/vercel.json
git mv .coderabbit.yaml docs/aiefs/meta/.coderabbit.yaml
git mv docs/i18n.md docs/aiefs/meta/i18n.md
git mv docs/portfolio-writing-sync.md docs/aiefs/meta/portfolio-writing-sync.md
```

Operational caveats:

* Do **not** move `.github/` or `.gitignore` wholesale. Merge AIEFS workflow/configuration content into Clause-owned root files and change all workflow paths. The current curriculum workflow runs root `scripts/...` commands ([`.github/workflows/curriculum.yml`](.github/workflows/curriculum.yml#L183)).
* Do **not** move the Clause-owned root README into `docs/`; preserve the current AIEFS README as `docs/aiefs/README.md` and update links/entrypoints to it.
* The `.claude/` relocation changes default Claude host discovery. Keep a root Clause-owned adapter or link that delegates to canonical skills in `docs/aiefs/skills/`; do not leave duplicate skill sources. Existing `.claude/skills/lesson-screen/templates/` and `skills/lesson-screen/templates/` copies checked are byte-identical.
* `site-legacy/` is a staging destination only. After the MkDocs conversion, retire legacy compiled output and keep only the intentional portal source (if any) under the curriculum source tree.
* Put the new MkDocs configuration and Jinja overrides at the requested root `mkdocs.yml` and `overrides/`, while keeping curriculum pages below `docs/`.

## B. Build Pipeline and Script Inventory

### B1. Manifests and current build

* [`package.json`](package.json#L1) defines Node `>=20` and pinned development dependencies; it has **no npm scripts**. Dependencies include CodeMirror, `@pierre/diffs`, Shiki, esbuild, Pagefind, and Pyodide.
* [`requirements.txt`](requirements.txt#L1) is a broad AI/ML learning dependency list (including NumPy, PyTorch, Transformers, pandas, and provider SDKs), not a MkDocs build manifest. No root `pyproject.toml` or requirements file for MkDocs is present.
* No root `mkdocs.yml`, `overrides/`, or root `llms.txt` is present.
* Vercel owns the current build chain: [`vercel.json`](vercel.json#L2) runs `site/prebuild.js`, `site/build.js`, project/agent/manual builders, search, URL rewriting, and asset versioning.
* [`site/prebuild.js`](site/prebuild.js#L7) invokes `deepen-history.js`, `fetch-translation-coverage.js`, and `fetch-releases.js`. These may access Git remotes or public services and are not suitable as mandatory air-gap build steps.
* [`site/build.js`](site/build.js#L33) depends on root `README.md`, `ROADMAP.md`, and `glossary/terms.md`; it writes the curriculum agent index as `site/llms.txt` ([`site/build.js`](site/build.js#L2694), [`site/build.js`](site/build.js#L2770)).
* `.github/workflows/` contains 14 workflows. Several run scripts directly from root paths; for example, the curriculum audit uses root `scripts/` ([`.github/workflows/curriculum.yml`](.github/workflows/curriculum.yml#L183)).

### B2. Script classification

| Disposition | Scripts / groups | Recommendation |
| --- | --- | --- |
| **Replace with native MkDocs/Material** | [`site/build-search.js`](site/build-search.js#L1), [`site/build-hubs.js`](site/build-hubs.js), [`site/build-discovery.js`](site/build-discovery.js), [`site/clean-urls.js`](site/clean-urls.js) | Use Material search, MkDocs navigation, native Markdown routes and templates. Preserve custom behavior only where it is part of CDD metadata rather than page stitching. |
| **Port to a small hook or `cx docs:*` command** | [`scripts/audit_lessons.py`](scripts/audit_lessons.py), [`scripts/audit_certifications.py`](scripts/audit_certifications.py), [`scripts/check_quiz_bias.py`](scripts/check_quiz_bias.py), [`scripts/link_check.py`](scripts/link_check.py), [`scripts/audit_manuals.js`](scripts/audit_manuals.js), [`scripts/build_catalog.py`](scripts/build_catalog.py#L68), [`site/build-agents.js`](site/build-agents.js), [`site/build-cheatsheets.js`](site/build-cheatsheets.js), [`site/build-interviews.js`](site/build-interviews.js), [`site/build-manuals.js`](site/build-manuals.js), [`site/build-projects.js`](site/build-projects.js), [`site/build-practice.js`](site/build-practice.js), [`site/build-landscape.js`](site/build-landscape.js), [`site/build-lessons.js`](site/build-lessons.js) | Keep validation and structured-data generation that directly supports the curriculum. Change paths and outputs; emit canonical Markdown/index data, not a parallel hand-built HTML site. Generate nav and `llms.txt` from the same validated track index. |
| **Retain narrowly for interactive assets** | [`site/build-playground.js`](site/build-playground.js), [`site/build-practice.js`](site/build-practice.js) | Keep only if needed to bundle and vendor browser-worker/runtime assets. Ensure deterministic, offline builds and scoped page mounts. |
| **Retire after parity/migration** | [`site/build-compare.js`](site/build-compare.js), [`site/build-credits.js`](site/build-credits.js), [`site/build-skills.js`](site/build-skills.js), [`site/build-dates.js`](site/build-dates.js), the HTML-emitting portions of the builders above, and Vercel-specific routing/API assembly | Replace static page layouts with Markdown and MkDocs templates; remove one-off full-page HTML generation once output parity and links are verified. |
| **Retire or adapt to Clause command ownership** | [`site/prebuild.js`](site/prebuild.js), [`site/version-assets.js`](site/version-assets.js), [`scripts/build-favicons.js`](scripts/build-favicons.js), [`scripts/build-og-fonts.js`](scripts/build-og-fonts.js), [`vercel.json`](vercel.json) | Remove online build dependencies and hosting-specific rewrites, or retain only as clearly optional release tooling. |
| **Retain as separate artifact workflows, subject to root path rewrite** | [`scripts/build_book.py`](scripts/build_book.py), [`scripts/build_readme_i18n.py`](scripts/build_readme_i18n.py), generators under [`scripts/agent-machine/`](scripts/agent-machine), [`scripts/decompiler-machine/`](scripts/decompiler-machine), and [`scripts/gpu-machine/`](scripts/gpu-machine) | Keep only if those book, translation, and figure artifacts remain part of the CCEFS scope; relocate and adjust execution paths. |

The site build/prebuild/search/agent inventory is: [`site/build.js`](site/build.js), [`site/prebuild.js`](site/prebuild.js), [`site/build-agents.js`](site/build-agents.js), [`site/build-cheatsheets.js`](site/build-cheatsheets.js), [`site/build-compare.js`](site/build-compare.js), [`site/build-credits.js`](site/build-credits.js), [`site/build-dates.js`](site/build-dates.js), [`site/build-discovery.js`](site/build-discovery.js), [`site/build-hubs.js`](site/build-hubs.js), [`site/build-interviews.js`](site/build-interviews.js), [`site/build-landscape.js`](site/build-landscape.js), [`site/build-lessons.js`](site/build-lessons.js), [`site/build-manuals.js`](site/build-manuals.js), [`site/build-playground.js`](site/build-playground.js), [`site/build-practice.js`](site/build-practice.js), [`site/build-projects.js`](site/build-projects.js), [`site/build-search.js`](site/build-search.js), [`site/build-skills.js`](site/build-skills.js), [`site/clean-urls.js`](site/clean-urls.js), and [`site/version-assets.js`](site/version-assets.js). Their recommended dispositions are represented in the table and sections above. The root `scripts/` tree has 124 files; its audits, generators, tests, and workflows must be inventoried and path-rewritten before moving it. The classifications identify the site/build-facing and curriculum-gate entrypoints surfaced by the inspection, not a certification that every one of the 124 files has been individually classified.

### B3. Network and CDN assumptions

| Dependency | Evidence | Air-gap consequence |
| --- | --- | --- |
| Google Fonts | [`site/index.html`](site/index.html#L25), plus numerous page and generator templates | Fonts fail to load offline; vendor licensed font files or use local/system stacks. |
| Pyodide CDN | [`site/build-practice.js`](site/build-practice.js#L36), [`site/practice.js`](site/practice.js#L4), [`site/playground-loader.js`](site/playground-loader.js#L187) | Browser Python runtime and its WASM/package assets currently rely on remote delivery. Vendor the required runtime or make execution explicitly unavailable offline with an honest status. |
| KaTeX CDN | [`site/practice.js`](site/practice.js#L4), [`site/build-cheatsheets.js`](site/build-cheatsheets.js#L1370) | Math rendering depends on jsDelivr. Vendor CSS/fonts/JS or use a built-in rendering strategy that works from local assets. |
| Vercel analytics | [`site/blogs.html`](site/blogs.html#L122), other HTML/generated pages | Remove from the air-gap build. |
| Build-time GitHub/repository APIs | [`site/fetch-releases.js`](site/fetch-releases.js#L63), [`site/fetch-translation-coverage.js`](site/fetch-translation-coverage.js#L19), [`site/build-landscape.js`](site/build-landscape.js#L346) | Builds may hang/fail or render incomplete remote fields. Use checked-in snapshots or optional, explicitly separate refresh commands. |
| Pagefind | [`site/build-search.js`](site/build-search.js#L180), [`site/cmdpalette.js`](site/cmdpalette.js#L22) | Local build output is possible, but its index/client must be bundled. Native Material search is simpler and avoids carrying the Pagefind pipeline. |
| Remote GitHub source fallback | [`site/playground-loader.js`](site/playground-loader.js#L235), [`site/playground-loader.js`](site/playground-loader.js#L302) | Playground content resolution must use local docs/assets for the air-gap path. |

## C. HTML-to-Jinja and Interactive Page Element Audit

### C1. HTML inventory and destination

The current legacy static pages are:

```text
site/404.html
site/about.html
site/assessment.html
site/blogs.html
site/catalog.html
site/certification.html
site/certifications.html
site/contact.html
site/developer.html
site/glossary.html
site/highlights.html
site/how-to-learn.html
site/index.html
site/inside-a-decompiler.html
site/inside-an-ai-agent.html
site/inside-an-llm-serving-gpu.html
site/landscape.html
site/learning-paths.html
site/lesson.html
site/playground.html
site/privacy.html
site/project.html
site/projects.html
site/roadmap.html
site/skills.html
site/sponsors.html
site/whats-new.html
```

These are legacy HTML outputs or source templates mixed in `site/`; inspect their build provenance before removing them. Recommended treatment:

* **MkDocs/Jinja overrides:** shared navigation/header/footer chrome, [`site/index.html`](site/index.html#L1) as the landing-page design source, and [`site/404.html`](site/404.html#L1) as the 404 design source. Rebuild these in `overrides/` using MiniJinja-safe constructs and Material-compatible blocks.
* **Markdown / generated content pages:** the lesson/catalog/glossary/roadmap/learning path/how-to/certification/assessment/project/skills/highlights/landscape/blog/about/contact/developer/privacy/sponsors/what’s-new/inside pages. Use canonical Markdown, manifests, or small page-specific data renderers; do not carry over full-page HTML ownership.
* **Interactive lab pages:** `site/playground.html` is a full-page shell today. Prefer a normal MkDocs page containing an isolated playground element unless a separate full-page runtime is an explicit product requirement.
* **Tutor helper templates:** `skills/lesson-screen/templates/{frame,practice,shell}.html` and `skills/motion-figure/templates/mechanism.html` are distinct from the public MkDocs site. The four copies checked under `.claude/skills/` were byte-identical; keep one canonical source and expose host adapters rather than maintaining duplicate templates.

### C2. Interactive widgets and mount readiness

| Feature | Source files / dependencies | DOM ownership and Material navigation |
| --- | --- | --- |
| Header, theme, command palette, search | [`site/header.js`](site/header.js), [`site/cmdpalette.js`](site/cmdpalette.js), [`site/style.css`](site/style.css); Pagefind | Document-global listeners and `DOMContentLoaded` initialization; not instant-navigation-safe without an idempotent `document$` lifecycle. |
| Lesson rendering, quiz, sidebar, progress checkpoints, Mermaid, next-step panels | Large inline script in [`site/lesson.html`](site/lesson.html), [`site/progress.js`](site/progress.js), [`site/next-step.js`](site/next-step.js), [`site/lesson-walkthrough.css`](site/lesson-walkthrough.css), [`site/code.css`](site/code.css); [`site/highlights.js`](site/highlights.js) | Current controller has page-wide DOM assumptions; it needs extraction into scoped mount/destroy components. `AIFSProgress` uses browser storage and is independent of remote services. |
| Progress tracking | [`site/progress.js`](site/progress.js), [`site/app.js`](site/app.js) | Local-storage data model can remain; mount/unmount page presentation and avoid duplicate listeners on navigation. |
| Code editor, Python runner, console, plots, sharing, diff | [`site/playground/src/index.js`](site/playground/src/index.js), [`site/playground/src/ui/editor.js`](site/playground/src/ui/editor.js), [`site/playground/src/ui/console.js`](site/playground/src/ui/console.js), [`site/playground/src/ui/plot.js`](site/playground/src/ui/plot.js), [`site/playground/src/ui/compare.js`](site/playground/src/ui/compare.js), [`site/playground/src/runtime/`](site/playground/src/runtime), [`site/playground/playground.css`](site/playground/playground.css); CodeMirror, `@pierre/diffs`, worker, Pyodide/WASM | Strong isolated-element candidate: `mount(container, …)` exists ([`index.js`](site/playground/src/index.js#L68)) and the returned view has `destroy()` ([`index.js`](site/playground/src/index.js#L932)). Build an outer Material `document$` adapter and ensure destroy is called on navigation. Vendor runtime assets. |
| Practice problems/editor/worker | [`site/practice.js`](site/practice.js), [`site/practice-worker.js`](site/practice-worker.js), [`site/practice.css`](site/practice.css), [`site/build-practice.js`](site/build-practice.js); Pyodide, KaTeX, worker | Worker-based, but page init is tied to `DOMContentLoaded` ([`practice.js`](site/practice.js#L754)). Extract scoped `mount(main)`/`destroy()` and localize all assets. |
| Certification search, assessments, progress | [`site/certifications.js`](site/certifications.js), [`site/certification-progress.js`](site/certification-progress.js), [`site/certifications.css`](site/certifications.css) | Forms and controls are currently page initialized. Add scoped mount/unmount for Material navigation. |
| Highlights/annotations | [`site/highlights-page.js`](site/highlights-page.js), [`site/highlights.js`](site/highlights.js), [`site/highlights.css`](site/highlights.css) | Article highlights already expose mount/unmount ([`highlights.js`](site/highlights.js#L1646), [`highlights.js`](site/highlights.js#L1669)); the page wrapper currently starts on DOM readiness ([`highlights-page.js`](site/highlights-page.js#L712)). Adapt the wrapper. |
| Catalog filters and sorting | [`site/catalog.js`](site/catalog.js), inline page code in [`site/catalog.html`](site/catalog.html) | Bindings are page-specific. Prefer native MkDocs search/nav where possible; otherwise implement an isolated mount. |
| Landscape filters, zoom, lazy logos | [`site/landscape.js`](site/landscape.js), [`site/landscape.css`](site/landscape.css) | Uses `IntersectionObserver` and DOM-ready page initialization ([`landscape.js`](site/landscape.js#L534)); split data rendering from page lifecycle. |
| Project cards and figures | [`site/projects.js`](site/projects.js), [`site/projects.css`](site/projects.css), project figures under [`site/figures/projects/`](site/figures/projects) | Mix of delegated event handlers and figure mounts; scope to the page root and clean up observers/listeners. |
| Figure visualizers / mechanisms | [`site/figures*.js`](site), [`site/figures-workbench.js`](site/figures-workbench.js), [`site/figures/projects/`](site/figures/projects) | Mixed: many are static SVG, others install controls/observers. Preserve only registered figures and give interactive figures an explicit mount/destroy lifecycle. |
| Skill demonstrations | [`site/skills-demo.js`](site/skills-demo.js), [`site/skills.css`](site/skills.css), inline SVG/content in [`site/skills.html`](site/skills.html) | Currently boots at DOM readiness; use a page-root mount or static/SMIL-only content where possible. |

The central contract for surviving widgets should be a page-element mount returning a teardown function. The host should mount on initial load and each Material `document$` event, avoid duplicate initialization, and destroy components whose page elements are removed. Native MkDocs search/navigation should not be burdened with porting widgets that are not needed for the SSOT portal.

## D. Four-Track CDD and SSOT Alignment

| Requested track | Existing source mapping | Current fit / gap |
| --- | --- | --- |
| **Track 1 — `docs/ccefs/`: 30-Module ClauseOS Master Track** | No distinct ClauseOS curriculum was found in the current repository. | New content/route, not a simple rename of the current AIEFS curriculum. |
| **Track 2 — `docs/tracks/`: build Claude Code, OpenClaw, Hermes in Clause & Rust** | Agent/coding material in phases 14–16 and capstones; the Rust agent shell project ([`projects/rust-agent-shell/`](projects/rust-agent-shell)) has grammar, filesystem, session, and streaming stages. OpenClaw appears as a case study in [`phases/16-multi-agent-and-swarms/25-case-studies-2026-sota/docs/en.md`](phases/16-multi-agent-and-swarms/25-case-studies-2026-sota/docs/en.md); Hermes appears in handoff references such as [`phases/14-agent-engineering/40-multi-session-handoff/docs/en.md`](phases/14-agent-engineering/40-multi-session-handoff/docs/en.md). | These are useful prerequisites and references, but not an ordered build track for those systems in Clause/Rust. A route manifest and explicit project/build outcomes are needed. |
| **Track 3 — `docs/aiefs/`: AIEFS Reference Encyclopedia** | Existing `phases/`, `certifications/`, `projects/`, `manuals/`, `cheatsheets/`, `glossary/`, `skills/`, interviews, and practice content. | Most direct migration: retain AIEFS paths under a distinct namespace and have Tracks 1/2 link to stable AIEFS lesson IDs. |
| **Track 4 — bonus: AIEFS Claude Code in Clause + Odin Project lessons** | Claude Code lessons exist in [`certifications/claude/lessons/15-claude-code-for-development-teams/docs/en.md`](certifications/claude/lessons/15-claude-code-for-development-teams/docs/en.md) and [`certifications/claude/lessons/19-claude-code-memory-rules-skills-and-ci/docs/en.md`](certifications/claude/lessons/19-claude-code-memory-rules-skills-and-ci/docs/en.md). | Existing Claude lessons are certification route content, not yet the stated Clause bonus track. No Odin-specific lesson or route was found. |

The current declared AIEFS course is 542 lessons in 20 phases ([`AGENTS.md`](AGENTS.md#L11)), not the proposed 30-module CCEFS track.

### Metadata and SSOT standardization

* Lesson metadata is currently bold Markdown fields, not YAML frontmatter: title, hook, type, languages, prerequisites, and time are defined by [`LESSON_TEMPLATE.md`](LESSON_TEMPLATE.md#L20) and the contributor contract ([`AGENTS.md`](AGENTS.md#L77)).
* Phase quizzes, certification assessments, project manifests, and manual manifests use distinct schemas. Preserve their domain-specific fields, but validate shared stable IDs and route metadata consistently.
* The repository has two competing curriculum index sources: [`scripts/build_catalog.py`](scripts/build_catalog.py#L268) scans phase directories, while [`site/build.js`](site/build.js#L2287) parses README/ROADMAP/glossary. Consolidate to one canonical structured index rather than making Markdown indexes the authority.
* Standardize fields at the shared content/track level: stable ID; track/module/lesson order; title; content type; status; languages; prerequisites; objectives; estimated time; artifact links; and verification commands. Track-specific exam or project data can remain in typed schemas.
* Generate both MkDocs navigation and root `llms.txt` from the same validated index. The current `llms.txt` is generated at `site/llms.txt` ([`site/build.js`](site/build.js#L2770)) and ignored ([`.gitignore`](.gitignore#L102)).
* Agent-facing instructions should state that `docs/` is authoritative, identify the supported schemas and validators, and keep the `clause` root `AGENTS.md` as system/repository integration guidance rather than a duplicate curriculum contract.

## E. Phased Cleanup and Customization Plan

1. **Root sweep and ownership integration (atomic path migration).** In the actual Git worktree, create `docs/aiefs/`; move AIEFS trees/root docs using the mapping in A3; preserve sibling-relative links; rewrite known root paths; merge AIEFS ignore rules and workflow behavior into Clause-owned files. Do not move `.github/` or `.gitignore` wholesale. Decide the root host adapter for skills. Run curriculum audits and a path/link scan before accepting the commit.
2. **MkDocs configuration and static parity.** Add root `mkdocs.yml` and `overrides/`; convert navigation and search to Material; build Markdown or manifest-backed pages for legacy portal routes; generate root `llms.txt` from the canonical index. Ensure root `site/` is ignored generated output and never committed.
3. **Interactive page-element extraction and air-gap vendoring.** Convert retained lesson/practice/assessment/landscape/project/figure/playground interactions to scoped, idempotent mount/destroy elements. Wire initial and Material `document$` navigation lifecycle. Vendor or remove remote runtime dependencies, then build and serve with network disabled and exercise required widgets.
4. **Downstream `clause` merge readiness.** Reconcile Clause-owned root README, ignore rules, `.github/`, host adapters, and commands. Validate the complete MkDocs build, generated output policy, links/routes, workflow paths, and an actual merge from the intended `ccefs` base into `clause`.

**Approval boundary:** This document records findings and a proposed plan only. No cleanup, relocation, or implementation work has been started.
