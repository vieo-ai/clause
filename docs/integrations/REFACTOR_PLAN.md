# Refactoring Report & Execution Plan

**Repository:** `rohitg00/ai-engineering-from-scratch`  
**Local fork/worktree:** `C:\Users\Studio\Downloads\aiefs`  
**Purpose:** Baseline refactor before adding courses or MkDocs configuration  
**Mode:** Read-only forensic inspection; no repository files were moved, modified, or deleted.

## 1. Executive findings

- The repository is currently on `main`, tracking `origin/main`, with three pre-existing untracked report/plan files:
  - `CLAUSE_INTEGRATION_REPORT.md`
  - `FORK_REPORT.md`
  - `NOGIT_PLAN.md`
- The worktree is otherwise clean (`git status --short --branch` shows only those three untracked files).
- The content migration is broad: the largest root content areas are `phases/` (4,044 tracked files), `projects/` (2,681), `manuals/` (6,797), `certifications/` (1,895), `interviews/` (943), and `practice/` (711).
- `docs/` is currently only:
  - `docs/i18n.md`
  - `docs/portfolio-writing-sync.md`
- `site/` is highly flat: 1,761 tracked files, including 294 root-level files, 1,336 files under `logos/`, 1224 PNGs, 330 JavaScript files, and 27 HTML/CSS files. It mixes source pages, build scripts, runtime modules, tests, assets, and generated state.
- The largest `site/` generated source collision is between source and generated data; `.gitignore` already excludes many generated files, but source and output still share `site/`.
- `skills/` and `.claude/skills/` are exact duplicate trees: 77 files each and the same relative paths. The canonical location should be one of them, not both.

## 2. Root inventory and migration map

### 2.1 Move into `docs/`

| Root entry | Destination | Classification / action |
| --- | --- | --- |
| `phases/` | `docs/phases/` | Course lesson content, code, tests, outputs |
| `projects/` | `docs/projects/` | Projects and staged solutions |
| `manuals/` | `docs/manuals/` | Long-form manuals, captures, figures, sources |
| `cheatsheets/` | `docs/cheatsheets/` | Markdown cheat-sheet content |
| `glossary/` | `docs/glossary/` | Canonical glossary content |
| `certifications/` | `docs/certifications/` | Certification tracks and lessons |
| `interviews/` | `docs/interviews/` | Interview questions/scenarios |
| `landscape/` | `docs/landscape/` | Landscape content/data |
| `learning-paths/` | `docs/learning-paths/` | Learning path content |
| `practice/` | `docs/practice/` | Practice exercises, harnesses, metadata |
| `book/` | `docs/book/` | Book sources and build assets; still a tooling build source but documentation-domain content |
| `research/` | `docs/research/` | Research JSON/content |
| `compare/` | `docs/compare/` | Comparison pages/data |
| `credits/` | `docs/credits/` | Credits page source/data |
| `i18n/` | `docs/i18n/` | Localized content; merges with `docs/i18n.md` via `docs/i18n/index.md` |
| `outputs/` | `docs/outputs/` | Reusable lesson outputs/artifacts |
| `assets/` | `docs/assets/` | Readme/media assets |

### 2.2 Keep at root

| Root entry | Reason |
| --- | --- |
| `.github/` | CI/workflow/configuration tooling |
| `.gitignore`, `.coderabbit.yaml` | Repository governance/configuration |
| `AGENTS.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `FORKING.md`, `LICENSE`, `BACKERS.md`, `SPONSORS.md`, `CHANGELOG.md` | Repository governance/project metadata |
| `LESSON_TEMPLATE.md` | Authoring template/tooling; optionally mirror into `docs/contributing/lesson-template.md` later, but do not move it in the baseline pass |
| `README.md`, `ROADMAP.md` | GitHub-facing repository entry points; keep them root to avoid breaking GitHub and inbound links |
| `scripts/`, `skills/`, `.claude/`, `api/`, `lib/`, `web/`, `package.json`, `requirements.txt`, `vercel.json`, `languages.json` | Tooling/runtime/configuration |

### 2.3 Consolidate / retire

- **Consolidate `.claude/skills/` and `skills/`.** They contain the same 77 relative files. Select `skills/` as the canonical tree, then retire `.claude/skills/` or replace it with a compatibility mechanism (for example, symlinks if supported, but first confirm the host/CI treats them correctly). If both product surfaces require wrappers, keep wrapper metadata only in `.claude/` and canonical SKILL files in `skills/`.
- **Do not move `README.md` or `ROADMAP.md` in the first pass.** They are repository-facing governance/docs entry points, not course content folders.
- **Do not commit the three existing untracked reports.** Review whether `FORK_REPORT.md` and `NOGIT_PLAN.md` are intended changes or stale local artifacts; `CLAUSE_INTEGRATION_REPORT.md` is likewise unrelated unless a contributor explicitly adopts it.

### 2.4 Collisions and naming decisions

- `docs/i18n.md` plus root `i18n/` do not need to collide. After the moves:
  - `git mv i18n docs/i18n`
  - `git mv docs/i18n.md docs/i18n/index.md`
  - This makes `docs/i18n/` a directory with `index.md` plus locale directories.
- `docs/portfolio-writing-sync.md` has no collision and can remain at `docs/portfolio-writing-sync.md`, or later move to `docs/governance/portfolio-writing-sync.md`.
- `README.md`: keep at root. Add a new `docs/index.md` later as a curated MkDocs landing page or keep generated from README, but do not overwrite it with `git mv README.md`.
- `ROADMAP.md`: keep at root. Add `docs/roadmap.md` only if a MkDocs-specific page is desired.
- `LESSON_TEMPLATE.md`: keep at root because author tooling and inbound PR-template references expect it there.
- `docs/README.md` is not required in this baseline; `docs/index.md` is the safer MkDocs future entry point.

## 3. Exact Git history-preserving move sequence

Run only after a clean baseline/branch is recorded. This sequence preserves paths as renames and is staged only, not committed until reviewed.

```bash
git mv phases docs/phases
git mv projects docs/projects
git mv manuals docs/manuals
git mv cheatsheets docs/cheatsheets
git mv glossary docs/glossary
git mv certifications docs/certifications
git mv interviews docs/interviews
git mv landscape docs/landscape
git mv learning-paths docs/learning-paths
git mv practice docs/practice
git mv book docs/book
git mv research docs/research
git mv compare docs/compare
git mv credits docs/credits
git mv i18n docs/i18n
git mv outputs docs/outputs
git mv assets docs/assets

# Resolve existing docs/i18n.md into the moved i18n directory
git mv docs/i18n.md docs/i18n/index.md
```

Keep these un-moved:

```text
README.md
ROADMAP.md
LESSON_TEMPLATE.md
.github/
scripts/
skills/
.claude/
api/
lib/
web/
package.json
requirements.txt
vercel.json
```

Duplicate skill follow-up, to execute only after determining canonical ownership:

```bash
git rm -r .claude/skills
```

Do not move `docs/portfolio-writing-sync.md` in this pass.

## 4. Impacted files and path-rewrite inventory

### 4.1 Workflows

| File | Current path assumptions | Required change |
| --- | --- | --- |
| `.github/workflows/curriculum.yml` | `phases/**`, `certifications/**`, `landscape/categories.json`, `assets/**`, `compare/**`, `credits/**`, `i18n/*/README.md`, `i18n/readme-source.sha256`, `glossary/**`, and audit/find/git-grep commands | Prefix all content paths with `docs/`; update `find certifications/*/lessons` to `find docs/certifications/*/lessons`; update `git grep ... -- 'phases/*/code/*.go'` and the i18n comments/paths; verify every script path remains root-level |
| `.github/workflows/build-book.yml` | `phases/**`, `book/**`; output `dist/book/**` | `docs/phases/**`, `docs/book/**`; no change to generated `dist/` |
| `.github/workflows/cheatsheets.yml` | `cheatsheets/**`, `phases/**`, `projects/**`, `manuals/**`; shell reads `cheatsheets/AUTHORING.md` | Prefix content paths with `docs/`; update print input/output script behavior only if script resolves content through repo root |
| `.github/workflows/cheatsheets-generate.yml` | Input/output branch logic contains `cheatsheets/` in content context | Update branch generation/checks only if it writes into `docs/cheatsheets/`; keep `cheatsheets/auto-*` branch names unchanged unless intentionally renaming |
| `.github/workflows/manuals.yml` | `manuals/**` | `docs/manuals/**`; update any scripts that read `manuals/` directly |
| `.github/workflows/interviews.yml`, `.github/workflows/interviews-generate.yml` | `interviews/**`, `manuals/**`, `learning-paths/**` | `docs/interviews/**`, `docs/manuals/**`, `docs/learning-paths/**`; retain scripts under `scripts/` |
| `.github/workflows/landscape.yml` | `landscape/**` | `docs/landscape/**` |
| `.github/workflows/playground.yml` | `phases/**/code/**`, `phases/**/outputs/**` | `docs/phases/**/code/**`, `docs/phases/**/outputs/**` |
| `.github/workflows/lesson-figures.yml` | `phases/**/docs/en.md`, `certifications/**/docs/en.md` | `docs/phases/**/docs/en.md`, `docs/certifications/**/docs/en.md` |
| `.github/workflows/translate.yml` | likely `i18n/**`, `phases/**`, `languages.json` | `docs/i18n/**`, `docs/phases/**`; keep `languages.json` root unless explicitly migrated |

Additional workflow scan is required for each workflow using content names; the exact repository grep list is 14 workflow files under `.github/workflows/` with 135 matches.

### 4.2 Audits, generators, and scripts

| File and key line(s) | Current hardcoded path | Exact change |
| --- | --- | --- |
| `scripts/audit_lessons.py:23` | `ROOT / "phases"` | `ROOT / "docs" / "phases"` |
| `scripts/build_catalog.py:69` | `ROOT / "phases"` | `ROOT / "docs" / "phases"` and emit public paths as `phases/...` if URL shape remains unchanged, or `docs/phases/...` if internal storage is public in manifests |
| `scripts/audit_certifications.py:510` | `ROOT / "certifications" / slug` | `ROOT / "docs" / "certifications" / slug` |
| `scripts/audit_certifications.py:1371` | `ROOT.glob("certifications/*/program.json")` | `ROOT.glob("docs/certifications/*/program.json")` |
| `scripts/audit_certifications.py:1238,1251,1255,1260,1264` | certification/track path literals | Prefix source storage paths with `docs/`; keep public URL paths unchanged unless intentionally redesigning URLs |
| `scripts/build_book.py:29-33` | `ROOT / "phases"`, `ROOT / "book"`, `ROOT / "book" / "_build"` | `ROOT / "docs" / "phases"`, `ROOT / "docs" / "book"`; keep output `_build` outside content, preferably `dist/book/_build` |
| `scripts/build_book.py:105,107` | translated lesson paths under `i18n/` | `docs/i18n/<lang>/phases/...` only if translated files are physically moved with the i18n tree; otherwise retain the translations branch mapping separately |
| `scripts/check_readme_counts.py:40-41` | `ROOT / "book" / "volumes.json"`, `ROOT / "book" / "README.md"` | `ROOT / "docs" / "book" / "volumes.json"` and `ROOT / "docs" / "book" / "README.md"` |
| `scripts/audit_readme_locales.py:21,130,478` | `ROOT / "i18n"` | `ROOT / "docs" / "i18n"` |
| `scripts/build_readme_i18n.py:22` | `ROOT / "i18n"` | `ROOT / "docs" / "i18n"` |
| `scripts/translate_lessons.py:34-35` | `ROOT / "phases"`, `ROOT / "i18n"` | `ROOT / "docs" / "phases"`, `ROOT / "docs" / "i18n"` |
| `scripts/readme_translations.py` | imports/reads root README/i18n layout | Update any source/locale root constants discovered by tests; keep `README.md` at root unless link generation is deliberately changed |
| `scripts/backfill_certification_references.py:17` | `ROOT / "certifications" / "claude" / "tracks"` | `ROOT / "docs" / "certifications" / "claude" / "tracks"` |
| `scripts/check_mcpa_wire.py:16` | `ROOT / "certifications" / "mcpa" / "lessons"` | `ROOT / "docs" / "certifications" / "mcpa" / "lessons"` |
| `scripts/debias_certification_questions.py:29` | `ROOT / "certifications"` | `ROOT / "docs" / "certifications"` |
| `scripts/debias_quizzes.py`, `scripts/check_quiz_bias.py`, `scripts/rebalance_quiz_lengths.py` | recursive lesson/quiz discovery | Their root discovery must resolve `docs/phases/` and `docs/certifications/`; public lesson paths should remain `phases/...` in JSON/URLs unless changed in a separate migration |
| `scripts/install_skills.py:51` | `ROOT / "phases"` | `ROOT / "docs" / "phases"` |
| `scripts/lesson_run.py:43` | `ROOT / "phases"` | `ROOT / "docs" / "phases"` |
| `scripts/run_lesson_tests.py:25` | `ROOT / "phases"` | `ROOT / "docs" / "phases"` |
| `scripts/find_plain_math.py:93,108` | `ROOT / "phases"` and relative phase extraction | `ROOT / "docs" / "phases"`; keep phase number parsing unchanged |
| `scripts/practice/run.py:7`, `scripts/practice/validate.py:11,93,116` | `practice/`, `cheatsheets/`, `research/` | `docs/practice/`, `docs/cheatsheets/`, `docs/research/` |
| `scripts/decompiler-machine/capture.py:11` | `ROOT / "phases" / "13-tools-and-protocols"` | `ROOT / "docs" / "phases" / "13-tools-and-protocols"` |
| `scripts/audit_manuals.js` | walk/imports manual roots | Replace `ROOT/manuals` and relative sources with `ROOT/docs/manuals`; preserve source paths inside manual JSON only if the migration rewrites them to `docs/manuals/...` |
| `scripts/audit_lesson_figures.js:65` | scans `phases`, `certifications` | `docs/phases`, `docs/certifications` |
| `scripts/interviews/validate.js` and `scripts/interviews/generate.js/report.js` | bank and source references under `interviews/`, `manuals/`, `practice/`, `phases/` | Prefix content roots with `docs/`; decide whether emitted source URLs are storage paths or public paths |
| `scripts/cheatsheets/generate.js/report.js/test_generate.js` | cheatsheet/project/manual/lesson discovery | Prefix with `docs/cheatsheets`, `docs/projects`, `docs/manuals`, `docs/phases` |
| `scripts/link_check.py:34+` | walks repo but excludes `outputs/` only | Update examples/options and `--phase` handling to include `docs/phases/`; change `EXCLUDE_DIRS` to exclude `docs/outputs/` if that is the intended generated-output exclusion; keep `node_modules`/`.git` exclusions |

### 4.3 Site builders/loaders

| File | Current assumption | Required change |
| --- | --- | --- |
| `site/build.js:29-44` | README/ROADMAP, glossary, certifications, and generated files in flat `site/` | Keep README/ROADMAP root; set `GLOSSARY_PATH` to `docs/glossary/terms.md`, `CERTIFICATIONS_PATH` to `docs/certifications`; public route construction remains `phases/...` or `certifications/...`; move only generated output in a later organization step |
| `site/build-lessons.js:18-22` | scans `phases/` and `certifications/` | scan `docs/phases/` and `docs/certifications/` |
| `site/build-projects.js:91+` | reads `projects/` | reads `docs/projects/`; public project URLs remain `/projects/...` |
| `site/build-manuals.js` | reads `manuals/` and writes `site/manuals-data.js` | reads `docs/manuals/`; keep generated output in the compiled-output directory under `dist/site/` in the clean layout |
| `site/build-cheatsheets.js:43,674,683,952,978,986,1256` | reads `projects/`, `manuals/`, `phases/` and source-path regexes | set source root constants to `docs/projects`, `docs/manuals`, `docs/phases`; update source regexes to accept optional `docs/` only if source strings are storage-relative rather than public |
| `site/build-practice.js:36+` | reads practice and Pyodide assets | source under `docs/practice/`; CDN and asset behavior is runtime policy, not path migration |
| `site/build-playground.js:227+` | module/lesson discovery under `phases/` | reads `docs/phases/`; `node_modules/` imports remain tooling state |
| `site/build-interviews.js:54-74` | regexes `phases/`, `manuals/`, `interviews/` | add `docs/` as storage prefix while preserving public routes `/interviews/...`, `/practice/...`, `/cheatsheets/...` |
| `site/build-compare.js:17,222,228,602` | reads `compare/`, `phases/`, `glossary/` | `docs/compare/`, `docs/phases/`, `docs/glossary/` |
| `site/build-credits.js:475+` | reads `credits/programs.json` | `docs/credits/programs.json` |
| `site/build-landscape.js:20+` | reads `landscape/categories.json` | `docs/landscape/categories.json` |
| `site/build-hubs.js:150,194,621,851` | reads `phases/README.md`, scans phase URLs, glossary | storage prefixes `docs/phases/`, `docs/glossary/`; public routes unchanged |
| `site/build-dates.js:7` | glob `phases/*/*/docs/en.md`, `certifications/*/lessons/*/docs/en.md` | `docs/phases/*/*/docs/en.md`, `docs/certifications/*/lessons/*/docs/en.md` |
| `site/build-agents.js:91-96` | reads `projects/` | `docs/projects/` |
| `site/build-discovery.js` | recursive HTML/data discovery | update source roots but keep output discovery directory outside content |
| `site/content-source.js`, `site/portfolio-source.js`, `site/writing-mirror.js` | remote portfolio/blog runtime | not content-root migrations, but pin/centralize constants and test all remote fallbacks |
| `site/playground-loader.js`, `site/playground/*` | lesson/code/asset URL construction | update lesson URL base to map public `phases/...` to `docs/phases/...` in fetch/file APIs, while browsers continue receiving public routes |
| `api/lesson.js:225,532` | regexes/route parsing for `certifications/`, `phases/`, `cheatsheets/` | public route regexes can remain; file-fetch fallbacks must map public route to `docs/<route>/...` on disk |
| `api/certification.js:183` | `certifications/.../lessons/...` route parse | public regex can remain; source lookup maps to `docs/certifications/...` |
| `lib/lesson-translations.js:59` | GitHub translations branch path `i18n/<lang>/...` | Confirm whether translations branch stores `docs/i18n/<lang>/...` or a compatible unprefixed path; update only if the branch layout changes |
| `lib/og-cards.js`, `lib/hub-routes.js` | public routes `/projects`, `/glossary`, etc. | Usually no change; they are public URL mappers and should be decoupled from disk storage paths |

### 4.4 Markdown cross-links and i18n

- Repository-wide Markdown has 1,248 files containing at least one root-content path/reference pattern.
- This includes translated READMEs under `i18n/*/README.md`, lesson docs, manuals, certifications, and source/capture records. The migration must distinguish:
  - repository storage links: `phases/...`, `projects/...`, `manuals/...`, etc. -> `docs/phases/...` only when linking from repo/GitHub and after the move;
  - public site links: `/phases/...`, `/projects/...`, `/glossary/...`, `/certifications/...` -> unchanged;
  - relative lesson links such as `../../assets/...` and `../glossary/...` -> rewrite to use `../../../../assets/...` or a neutral docs-relative path based on final depth; do not globally replace relative links because their meaning changes with nesting.
- `README.md` and `ROADMAP.md` should remain root for GitHub and keep internal links updated to `docs/phases/...` where they point to repository storage.
- The public Markdown renderer may canonicalize Markdown links separately in `api/lesson.js` and `site/lesson-markdown.js`; test both repository-relative and absolute `/...` forms.

## 5. Site directory audit

### 5.1 Scale

Tracked `site/` inventory:

- 294 root-level files
- `agent-skills/`: 3 files
- `anatomy/`: 12 files
- `assets/`: 9 files
- `figures/`: 80 files
- `lib/`: 1 file
- `logos/`: 1,336 files (mostly PNG; heavily logo datasets)
- `playground/`: 26 files
- Extensions: 330 `.js`, 27 `.html`, 27 `.css`, 1224 `.png`, 134 `.svg`, 7 `.json`, 6 `.md`, 3 `.mjs`, 1 `.txt`, 1 `.py`, 1 `.ico`

### 5.2 Build and prebuild scripts

Core orchestration:

- `site/prebuild.js` runs `deepen-history.js`, `fetch-translation-coverage.js`, `fetch-releases.js`.
- `site/build.js` is the main data/page/SEO/asset orchestrator.
- `site/build-*.js` modules include lessons, projects, cheatsheets, manuals, practice, playground, interviews, compare, credits, landscape, hubs, discovery, search, skills, agents, and dates.
- `site/clean-urls.js` rewrites URL shape.
- `site/version-assets.js` adds cache/version hashes.
- `site/fetch-releases.js`, `fetch-translation-coverage.js`, `build-dates.js` are network/prebuild or metadata helpers.
- `site/build-search.js`, `build-discovery.js` build discovery/search outputs.

Exact move target: `site/build/scripts/` or `site/tools/build/`; keep CLI entrypoints at thin wrappers if scripts are invoked by existing workflows.

### 5.3 Templates and static pages

Root static/template pages include:

- `index.html`, `404.html`
- `lesson.html`, `assessment.html`, `certification.html`, `certifications.html`
- `project.html`, `projects.html`
- `blogs.html`, `contact.html`, `privacy.html`, `sponsors.html`, `developer.html`
- `catalog.html`, `glossary.html`, `roadmap.html`, `landscape.html`
- `learning-paths.html`, `interviews.html`, `practice.html`, `playground.html`
- `skills.html`, `highlights.html`, `how-to-learn.html`, `about.html`, `whats-new.html`
- `inside-a-decompiler.html`, `inside-an-ai-agent.html`, `inside-an-llm-serving-gpu.html`

These should move to `site/templates/pages/` if they are source templates, or remain source-only under `site/pages/` in the clean layout. Generated pages must not live in the same directory as source templates.

### 5.4 Interactive client modules and runtimes

Group examples:

- App/navigation: `app.js`, `header.js`, `cmdpalette.js`, `lang-picker.js`, `ui-i18n.js`, `theme-menu.js`.
- Progress/practice: `progress.js`, `practice.js`, `practice-worker.js`, `practice-store.js`, `certification-progress.js`.
- Highlights: `highlights.js`, `highlights-page.js`, `highlights-store.js`, `highlights-anchor.js`.
- Lesson/UI: `lesson-markdown.js`, `lesson-walkthrough.js`, `lesson-figures.js`, `tts.js`, `code-copy.js`, `deepen-history.js`.
- Figures: 80 files across `figures/` and 70+ `figures-*.js` root modules. These belong in `site/runtime/figures/` and one import manifest should own registration order.
- Playground: `playground-loader.js`, `playground.html`, `playground/` runtime and `playground/src/ui/`, `playground/dist/` generated assets.
- Widgets: `star-nudge.js`, `next-step.js`, `placement.js`, `start-guide.js`, `descent.js`, `dither.js`, `webmcp.js`, `home-proof.js`, `skills-demo.js`.

### 5.5 Styles

Root CSS families include:

- Global: `style.css`, `code.css`
- Page/feature: `blogs.css`, `certifications.css`, `cheatsheets.css`, `cheatsheets-print.css`, `compare.css`, `course-home.css`, `credits.css`, `hubs.css`, `highlights.css`, `highlights-page.css`, `interviews.css`, `landing?`, `learning-paths.css`, `lesson-walkthrough.css`, `next-step.css`, `newsletter.css`, `placement.css`, `practice.css`, `projects.css`, `reference.css`, `roadmap.css`, `certification-badges.css`, `intelligence-check.css`.

Move source CSS to `site/styles/` or `site/src/styles/` and keep only final emitted/hashed assets in `dist/site/assets/`.

### 5.6 Generated output and caches already present/ignored

- `site/data.js`
- `site/certification-data.js`
- `site/figure-manifest.js`
- `site/lesson-seo.json`
- `site/certification-seo.json`
- `site/translation-coverage.json`
- `site/og-cards.json`
- `site/projects-data.js`
- `site/manuals-data.js`
- `site/landscape-data.js`
- `site/langs.js`
- `site/playground/dist/`
- `site/pagefind/` and search indexes if present
- `site/llms.txt`
- `site/stats.json`
- `dist/` output

The `.gitignore` confirms most of these are intentionally generated and should not become source modules. Search/data/index builders should emit to a compiled output tree, not `site/` root.

### 5.7 External runtime/build dependencies

- **Google Fonts:** frequent `fonts.googleapis.com`/`fonts.gstatic.com` references and a shared `FONT_LINK` in multiple builders.
- **Vercel Analytics:** `https://va.vercel-scripts.com/v1/script.js` in many static/built pages.
- **KaTeX:** `cdn.jsdelivr.net/npm/katex@0.16.47/dist/katex.min.css` and optional KaTeX rendering in cheat-sheet print builds.
- **Pyodide:** `https://cdn.jsdelivr.net/pyodide/v.../full/` in practice/playground; version is configured in builders and runtime assets are fetched by browser.
- **GitHub raw/tree/blob:** runtime/fallback in `api/lesson.js`, `lib/lesson-translations.js`, and builder source links.
- **Portfolio/blog API:** `api/lesson.js`/`portfolio-source.js` and writing-mirror code fetch remote article data and HTML.
- **GitHub Releases/API:** `fetch-releases.js` and workflow scripts use GitHub services.
- **GitHub Pages/CDN-like assets:** logo and static asset references should be classified case by case; no JSDelivr dependency besides KaTeX/Pyodide was found by the focused scan.

These dependencies are not a reason to change migration behavior, but centralize origins/versions and add offline/build checks in a separate refactor task.

## 6. Proposed clean `site/` layout

```text
site/
  index.html                 # optional thin dev entry or redirect
  templates/
    pages/*.html
    partials/*.html
  styles/
    global/*.css
    pages/*.css
    features/*.css
  runtime/
    app.js
    core/*.js
    features/
      practice/
      highlights/
      playground/
      lessons/
      certifications/
      search/
      progress/
    figures/*.js
  assets/
    icons/
    logos/
    images/
    fonts/
  tools/
    build.js
    prebuild.js
    build/
      build-lessons.js
      build-projects.js
      build-manuals.js
      build-certifications.js
      build-cheatsheets.js
      build-practice.js
      build-playground.js
      build-interviews.js
      build-compare.js
      build-credits.js
      build-landscape.js
      build-hubs.js
      build-search.js
      build-discovery.js
      build-dates.js
    fetch/
      fetch-releases.js
      fetch-translation-coverage.js
      deepen-history.js
    package/
      clean-urls.js
      version-assets.js
  tests/
    *.js
  dist/
    # compiled static output and generated JSON/JS/data
```

**Alternative minimal layout** if preserving all existing relative script references is important:

```text
site/
  pages/
  styles/
  runtime/
  build/
  assets/
  tests/
  dist/
```

Do not move generated output under `docs/`; compiled site files belong in `site/dist/` or a root-level build output ignored by Git.

## 7. Exact site move and import/script update plan

This is an execution plan only; none of the moves is applied.

1. Create `site/build/`, `site/pages/`, `site/runtime/`, `site/styles/`, `site/assets/`, `site/tests/`, `site/dist/`.
2. Move `prebuild.js`, `build.js`, all `build-*.js`, `clean-urls.js`, `version-assets.js`, and `fetch-*.js` to `site/build/`; split the largest `build.js` later if needed.
3. Move static `*.html` source pages to `site/pages/`; keep `404.html`/`index.html` at `site/dist/` if they are emitted rather than source.
4. Move CSS into `site/styles/`; group shared/core CSS from feature/page CSS.
5. Move app/runtime modules into `site/runtime/` by feature; move `figures-*.js` and `figures/` to `site/runtime/figures/`.
6. Move `playground/` to `site/runtime/playground/`; move generated `playground/dist/` to `site/dist/playground/dist/`.
7. Move `assets/`, `logos/`, favicon/OG PNGs/icons to `site/assets/`.
8. Move `test_*.js` and related test fixtures to `site/tests/`.
9. Move generated `data.js`, `*-data.js`, `*-seo.json`, `figure-manifest.js`, `langs.js`, `llms.txt`, `stats.json`, search indexes, and Pagefind output to `site/dist/` or a non-checked-in build output folder.
10. Add a central build root resolver that returns:

- repo root
- content root `docs/`
- public route root `/`
- compiled output root `site/dist/`

 1. Rewrite relative `require(...)`, script `src=`, stylesheet `href=`, image paths, worker URLs, and test fixture paths after every move.
 2. Use public routes for browser-facing strings and storage paths only for build/file APIs.
 3. Update workflow commands from `node site/build.js` to the final `site/build/build.js` entrypoint (or preserve `site/build.js` as a compatibility wrapper).
 4. Preserve existing cache/version naming until behavior is verified, then rename it with the layout refactor.

## 8. Verification gate after execution

Run at repository root with the worktree on the refactor branch:

```bash
python3 scripts/audit_lessons.py
python3 scripts/audit_certifications.py
python3 scripts/check_quiz_bias.py --check
python3 scripts/check_readme_counts.py
python3 scripts/build_catalog.py --stdout > /dev/null
python3 scripts/link_check.py --strict

node scripts/audit_manuals.js
node scripts/interviews/validate.js
node scripts/interviews/validate.js --write --check-readmes

node site/build.js
node --test site/test_*.js

node site/build-cheatsheets.js --check
node site/build-cheatsheets.js --check-quality
node site/build-projects.js --strict
node site/build-manuals.js
node site/version-assets.js

node site/build.js && node --test site/test_*.js
git status --short
```

For the per-repo contract, also run all existing language-specific lesson test suites only after the audit proves discovery paths are correct:

```bash
python3 -m unittest discover -s docs/phases -p 'test_*.py' -t .
find docs/certifications -path '*/code/tests/test_*.py' -print0 | xargs -0 -r -n1 python3
find docs/certifications -path '*/code/main.py' -print0 | xargs -0 -r -n1 python3
```

Suggested regression evidence:

- `git diff --stat` shows only intended rename and path rewrites.
- `git diff --summary` reports Git renames for content directories.
- `python3 scripts/audit_lessons.py` exits 0.
- `python3 scripts/audit_certifications.py` exits 0.
- Quiz bias and internal/external link checks exit 0, or failures are explicitly scoped and pre-existing.
- Manual and interview audits exit 0.
- The site build regenerates without missing source/content files.
- All `site/test_*.js` tests pass.
- Public routes remain `/phases/...`, `/projects/...`, `/manuals/...`, `/certifications/...`, `/practice/...`, `/glossary/...`, `/compare/...`, `/credits/...`, `/i18n/...`, and `/interviews/...` unless the separate URL migration is explicitly in scope.
- No content folder remains at root except the explicitly kept repository entry points and tooling-adjacent directories.
- No new generated files remain in source `site/` unless the repository intentionally keeps a generated file checked in; generated files listed in `.gitignore` must not be manually staged.

## 9. Recommended execution order

1. Create and push a dedicated refactor branch.
2. Snapshot baseline verification results and `git status`.
3. Apply only content directory `git mv` operations.
4. Replace disk-source constants and workflow paths in one mechanical pass.
5. Run audits and fix only migration breakages.
6. Apply `site/` reorganization in a separate logical commit after content migration is green.
7. Consolidate `.claude/skills/` and `skills/` only after compatibility behavior is verified.
8. Do not add MkDocs or new courses until the entire verification gate passes.
