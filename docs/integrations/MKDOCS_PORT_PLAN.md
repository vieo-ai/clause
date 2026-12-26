# Pure MkDocs Porting Report & Execution Plan

**Repository:** `rohitg00/ai-engineering-from-scratch`  
**Local fork/worktree:** `C:\Users\Studio\Downloads\aiefs`  
**Canonical reference:** `C:\Users\Studio\Downloads\mkdocs-material`  
**Reference implementation inspected:** Material for MkDocs 9.8.3 (confirmed in generated `base.html`)  
**Scope:** Read-only inspection; no files were moved, modified, or deleted in either repository.

## 1. Executive findings

- The AIEFS worktree is on `main` at `origin/main` and has only pre-existing untracked report/plan files plus `REFACTOR_PLAN.md`.
- AIEFS is currently a hand-built Vercel/Node static site, not a documentation-framework baseline:
  - 27 tracked HTML templates/pages under `site/`
  - 27 tracked CSS files
  - 330 JavaScript files in `site/` at repository inventory level
  - large generated and fetched state under `site/`
  - Vercel function/API routing and Pagefind/search code
- Material for MkDocs 9.8.3 was inspected directly. The verified override surface is the standard `base.html`, `main.html`, `404.html`, and partials under `material/templates/partials/`.
- The verified Jinja blocks include:
  - `htmltitle`, `styles`, `libs`, `fonts`, `extrahead`
  - `announce`, `outdated`, `header`, `tabs`, `site_nav`, `hero`, `container`, `content`, `footer`, `scripts`
  - `config`
- `main.html` is `{% extends "base.html" %}` and has no extra layout requirement. Custom pages should normally override `main.html` or individual blocks in `overrides/main.html`, not duplicate `base.html` wholesale.
- Material's 404 override should extend `main.html` and override `{% block content %}`.
- Material provides `document$` as an RxJS-style page-navigation observable. With `navigation.instant`, every custom mount must subscribe to `document$` instead of relying only on `DOMContentLoaded`.
- The reference `mkdocs.yml` enables built-in `search`, not Pagefind. The offline plugin is built in and requires disabling instant loading, analytics, versioning, and other Fetch API features when offline-only builds are enabled.

## 2. Root inventory and docs migration map

### 2.1 Move into `docs/`

| Current root entry | Destination | Notes |
| --- | --- | --- |
| `phases/` | `docs/phases/` | 4,044 files; lesson docs, code, tests, outputs |
| `projects/` | `docs/projects/` | Project stages and solutions |
| `manuals/` | `docs/manuals/` | Manuals, captures, figures, source records |
| `cheatsheets/` | `docs/cheatsheets/` | Markdown content and authoring data |
| `glossary/` | `docs/glossary/` | Canonical glossary |
| `certifications/` | `docs/certifications/` | Certification manifests, tracks, lessons |
| `interviews/` | `docs/interviews/` | Questions, scenarios, generated READMEs |
| `landscape/` | `docs/landscape/` | Tool categories and entries |
| `learning-paths/` | `docs/learning-paths/` | Path manifests |
| `practice/` | `docs/practice/` | Problems and harnesses |
| `book/` | `docs/book/` | Book source/build assets |
| `research/` | `docs/research/` | Research data |
| `compare/` | `docs/compare/` | Comparison Markdown |
| `credits/` | `docs/credits/` | Credits data |
| `i18n/` | `docs/i18n/` | Locale data |
| `outputs/` | `docs/outputs/` | Reusable artifacts |
| `assets/` | `docs/assets/` | Readme/media assets |

### 2.2 Keep at repository root

- `.github/`
- `.gitignore`
- `scripts/`
- `skills/`
- `.claude/`
- `api/` — stage for retirement after no Vercel route remains
- `lib/` — move reusable pure Python/JS content logic only if still needed; otherwise retire
- `web/` — inspect and classify before retirement
- `package.json`, `requirements.txt`, `vercel.json` — legacy tooling/config initially staged for retirement
- `mkdocs.yml`
- `overrides/`
- `languages.json` unless migrated into `docs/` explicitly
- `README.md`, `ROADMAP.md`, `LESSON_TEMPLATE.md`
- `AGENTS.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `FORKING.md`, `LICENSE`, `BACKERS.md`, `SPONSORS.md`, `CHANGELOG.md`
- `.coderabbit.yaml`

### 2.3 Consolidate / retire

- **Skills:** `skills/` and `.claude/skills/` contain the same 77 relative files. Select `skills/` as canonical. Keep `.claude/` only as an integration wrapper or remove the duplicate tree after compatibility testing.
- **Legacy site:** `site/` is not an ongoing source tree in the pure port. It should first be preserved only as a staged legacy reference, then removed from Git and ignored as MkDocs output.
  - Remove/replace `site/prebuild.js`, `site/build*.js`, `site/clean-urls.js`, `site/version-assets.js`
  - Remove Pagefind output and Pagefind loaders
  - Remove flat `data.js`/`*-data.js` generated source assumptions
  - Add `site/` to `.gitignore` as MkDocs build output
- **Node/Vercel:** remove `vercel.json` and `api/` after route parity is replaced by static MkDocs pages or hooks/plugins.
- **Package and generated assets:** keep a package manifest only if an explicitly vendored/playground dependency still requires it; for the pure baseline, favor Python/MkDocs packages plus vendored browser assets.

### 2.4 Collisions and index mapping

- `docs/i18n.md` and root `i18n/` can coexist only if resolved before the move:
  - move `i18n/` to `docs/i18n/`
  - move `docs/i18n.md` to `docs/i18n/index.md`
- `docs/portfolio-writing-sync.md` has no directory collision and can remain as `docs/portfolio-writing-sync.md` unless moved under `docs/contributing/` during later editorial cleanup.
- `README.md` should remain GitHub-facing. A curated `docs/index.md` should be created from it, not produced by `git mv README.md`.
- `ROADMAP.md` should remain root for GitHub; also map or copy its relevant content into `docs/roadmap.md`.
- `LESSON_TEMPLATE.md` should remain root for contributors. A MkDocs-oriented copy should be generated or maintained separately as `docs/authoring/lesson-template.md` only if needed.

## 3. Exact Git move sequence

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

# Existing docs collision resolution
git mv docs/i18n.md docs/i18n/index.md
```

Do not move:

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

Optional skill duplicate cleanup, only after verifying consumers:

```bash
git rm -r .claude/skills
```

Legacy site retirement, after the MkDocs build is green:

```bash
git rm -r site
printf '\nsite/\n' >> .gitignore
```

Do not delete `site/` before interactive parity and strict-build smoke tests pass.

## 4. Path-rewrite inventory

### 4.1 Workflows

| File | Current path assumption | Change |
| --- | --- | --- |
| `.github/workflows/curriculum.yml:7-68,89-150` | `phases/**`, `certifications/**`, `glossary/**`, `compare/**`, `credits/**`, `assets/**`, `landscape/**`, `i18n/**` | Prefix content paths with `docs/`; replace legacy Node build steps with `mkdocs build --strict` and Python audits |
| `.github/workflows/curriculum.yml:190` | `find certifications/*/lessons ...` | `find docs/certifications/*/lessons ...` |
| `.github/workflows/curriculum.yml:244` | `site/test_interviews.js`, `site/build-interviews.js` | Retire or map to Python/MkDocs-hook tests |
| `.github/workflows/curriculum.yml:252` | `node site/build.js` chain, `site/llms.txt` | Replace with canonical index hook, `mkdocs build --strict`, and root `llms.txt` validation |
| `.github/workflows/curriculum.yml:374` | `git grep ... -- 'phases/*/code/*.go'` | `git grep ... -- 'docs/phases/*/code/*.go'` |
| `.github/workflows/curriculum.yml:423` | `i18n/<lang>/README.md` | `docs/i18n/<lang>/README.md` |
| `.github/workflows/build-book.yml:7-8` | `phases/**`, `book/**` | `docs/phases/**`, `docs/book/**` |
| `.github/workflows/cheatsheets.yml:6-10,30-33,85` | `cheatsheets/**`, `phases/**`, `projects/**`, `manuals/**` | Prefix with `docs/` |
| `.github/workflows/manuals.yml:6,15` | `manuals/**` | `docs/manuals/**` |
| `.github/workflows/interviews.yml:6-25,52,93` | `interviews/**`, `manuals/**`, `learning-paths/**` | Prefix with `docs/` |
| `.github/workflows/interviews-generate.yml:114-124` | scripts generate under legacy content paths | Map generated source paths to `docs/interviews/**` |
| `.github/workflows/landscape.yml:6-14,47` | `landscape/**` | `docs/landscape/**` |
| `.github/workflows/playground.yml:6-7,19-20` | `phases/**/code/**`, `phases/**/outputs/**` | `docs/phases/**/code/**`, `docs/phases/**/outputs/**` |
| `.github/workflows/lesson-figures.yml:6-7,18-19` | `phases/**/docs/en.md`, `certifications/**/docs/en.md` | `docs/phases/**/docs/en.md`, `docs/certifications/**/docs/en.md` |
| `.github/workflows/translate.yml` | `phases/**`, `i18n/**` | `docs/phases/**`, `docs/i18n/**`; translations branch mapping must be decided explicitly |

### 4.2 Python and JavaScript tooling

| File | Current hardcoded path | Required change |
| --- | --- | --- |
| `scripts/audit_lessons.py:23,66,68` | `ROOT / "phases"` | `ROOT / "docs" / "phases"` |
| `scripts/build_catalog.py:69,269,271` | `ROOT / "phases"` | `ROOT / "docs" / "phases"`; redesign this script as canonical index/nav/llms hook |
| `scripts/audit_certifications.py:510-516` | `ROOT / "certifications" / slug` | `ROOT / "docs" / "certifications" / slug` |
| `scripts/audit_certifications.py:1371` | `ROOT.glob("certifications/*/program.json")` | `ROOT.glob("docs/certifications/*/program.json")` |
| `scripts/audit_certifications.py:1238,1251,1255,1260,1264` | certification/README/workflow/book path literals | Prefix source storage paths with `docs/`; keep public routes as `/certifications/...` |
| `scripts/build_book.py:29-33,105,107,247,336-379` | `phases/`, `book/`, `i18n/` | `docs/phases/`, `docs/book/`, `docs/i18n/`; output remains `dist/book/` |
| `scripts/check_readme_counts.py:40-41` | `ROOT / "book" / ...` | `ROOT / "docs" / "book" / ...` |
| `scripts/audit_readme_locales.py:21,130,478` | `ROOT / "i18n"` | `ROOT / "docs" / "i18n"` |
| `scripts/build_readme_i18n.py:22` | `ROOT / "i18n"` | `ROOT / "docs" / "i18n"` |
| `scripts/translate_lessons.py:34-35` | `ROOT / "phases"`, `ROOT / "i18n"` | `ROOT / "docs" / "phases"`, `ROOT / "docs" / "i18n"` |
| `scripts/backfill_certification_references.py:17-18` | `certifications/claude/tracks` | `docs/certifications/claude/tracks` |
| `scripts/check_mcpa_wire.py:16` | `certifications/mcpa/lessons` | `docs/certifications/mcpa/lessons` |
| `scripts/debias_certification_questions.py:29,38` | `certifications/*/...` | `docs/certifications/*/...` |
| `scripts/install_skills.py:51,158,160` | `ROOT / "phases"` | `ROOT / "docs" / "phases"` |
| `scripts/lesson_run.py:43,64,66` | `ROOT / "phases"` | `ROOT / "docs" / "phases"` |
| `scripts/run_lesson_tests.py:25` | `ROOT / "phases"` | `ROOT / "docs" / "phases"` |
| `scripts/find_plain_math.py:93,108` | `ROOT / "phases"` | `ROOT / "docs" / "phases"` |
| `scripts/practice/run.py:7`; `scripts/practice/validate.py:11,93,116` | `practice/`, `cheatsheets/`, `research/` | `docs/practice/`, `docs/cheatsheets/`, `docs/research/` |
| `scripts/decompiler-machine/capture.py:11` | `ROOT / "phases" / "13-tools-and-protocols"` | `ROOT / "docs" / "phases" / "13-tools-and-protocols"` |
| `scripts/audit_manuals.js:8-9,333` | `manuals/_shared/...` | `docs/manuals/_shared/...` |
| `scripts/audit_lesson_figures.js:65` | `phases`, `certifications` | `docs/phases`, `docs/certifications` |
| `scripts/check_quiz_bias.py:13` | `phases/*/*/quiz.json` | `docs/phases/*/*/quiz.json` plus certification quiz globs |
| `scripts/debias_quizzes.py`, `rebalance_quiz_lengths.py` | quiz/lesson discovery | Repoint to `docs/phases/` and `docs/certifications/` |
| `scripts/link_check.py` | repo-wide walker; `outputs/` excluded only | Keep repo-wide; add `docs/outputs/` exclusion if artifacts are excluded; update `--phase` handling to `docs/phases/` |
| `scripts/interviews/*`, `scripts/practice/*`, `scripts/cheatsheets/*` | direct content roots | Repoint all source manifests to `docs/...` |

### 4.3 Legacy site and public-route APIs

| File | Assumption | Change |
| --- | --- | --- |
| `site/build.js:34-38,2287-2289` | README/ROADMAP/glossary/certifications at root | README/ROADMAP remain root; glossary/certifications become `docs/glossary/` and `docs/certifications/` |
| `site/build.js:2622-2771` | writes `site/llms.txt` | Replace with canonical MkDocs/Python hook and copy to MkDocs output root |
| `site/build-lessons.js:18-22` | scans `phases/`, `certifications/` | `docs/phases/`, `docs/certifications/` |
| `site/build-projects.js:91-96` | reads `projects/` | `docs/projects/` |
| `site/build-manuals.js:14` | reads `manuals/` | `docs/manuals/` |
| `site/build-cheatsheets.js:1008,1249,1268` | reads `phases/`, `manuals/` | `docs/phases/`, `docs/manuals/` |
| `site/build-practice.js`, `build-playground.js` | reads practice/phase data | `docs/practice/`, `docs/phases/` |
| `site/build-interviews.js:54-74,244` | `interviews/`, `manuals/`, `phases/` regexes | Storage prefix `docs/`; public routes remain `/interviews/...`, `/practice/...` |
| `site/build-compare.js:222,602` | `phases/`, `glossary/` | `docs/phases/`, `docs/glossary/` |
| `site/build-credits.js:17` | `credits/programs.json` | `docs/credits/programs.json` |
| `site/build-landscape.js:15,54` | `landscape/`, `phases/` | `docs/landscape/`, `docs/phases/` |
| `site/build-hubs.js:18,150,851,877` | glossary/phase storage | `docs/glossary/`, `docs/phases/` |
| `site/build-dates.js:7` | root lesson globs | `docs/phases/*/*/docs/en.md`, `docs/certifications/*/lessons/*/docs/en.md` |
| `api/lesson.js:225,532` | route regexes for public paths | Retire route regex implementation or map public route to `docs/phases/...` / `docs/certifications/...` |
| `api/certification.js:183` | `certifications/.../lessons/...` route parse | Retire or map to `docs/certifications/...` |
| `lib/lesson-translations.js:9,59` | translation branch `i18n/<lang>/...` | Decide whether branch layout becomes `docs/i18n/<lang>/...` or a compatibility adapter |

### 4.4 Markdown links

The repository has 542 lesson markdown files and 1,811 other Markdown files matching content-path patterns in the focused scan, plus many i18n/certification/manual files.

Rules:

- Repository-storage links such as `phases/...`, `projects/...`, `manuals/...`, `certifications/...` should be rewritten to `docs/phases/...` in README/GitHub-facing Markdown only after the move.
- Public browser links such as `/phases/...`, `/projects/...`, `/glossary/...`, `/certifications/...` should remain public routes.
- Relative Markdown links must be recalculated after each file's depth changes. Do not perform global string replacement: e.g. a lesson's `../../assets/` link can become `../../../assets/` only after verifying final `docs/phases/<phase>/<lesson>/` nesting and target location.
- `README.md` lesson rows and localized README lesson links must be updated explicitly from `phases/<...>` to `docs/phases/<...>` while `ROADMAP.md` public links remain consciously mapped.
- `audit_readme_locales.py:35,40` contains regexes that may accept old or relative prefixes; these must be updated and fixture-tested.

## 5. Material override and template triage

### 5.1 Verified Material template blocks

Reference files:

- `material/templates/base.html`
- `material/templates/main.html`
- `material/templates/404.html`
- `material/templates/partials/header.html`
- `material/templates/partials/footer.html`
- `material/templates/partials/nav.html`
- `material/templates/partials/tabs.html`
- `material/templates/partials/toc.html`
- `material/templates/partials/content.html`
- `material/templates/partials/javascripts/base.html`
- `material/templates/partials/javascripts/content.html`

Verified blocks from `base.html`:

| Block | Use |
| --- | --- |
| `htmltitle` | Replace title rules only |
| `styles` | Replace/add stylesheets; retain Material base by extending or explicit links |
| `libs` | Third-party head libraries/polyfills |
| `fonts` | Font loading; set `theme.font: false` to prevent Google Fonts when localizing |
| `extrahead` | Metadata, canonical tags, custom head data |
| `announce` | Optional site announcement |
| `outdated` | Version warning; disable for pure offline build |
| `header` | Override/customize header |
| `tabs` | Override navigation tabs |
| `hero` | Optional hero area |
| `site_nav` | Sidebar navigation/TOC |
| `container` | Wrap full content region |
| `content` | Page content |
| `footer` | Replace/customize footer |
| `scripts` | Add `extra_javascript` or custom scripts |

Incompatible old constructs:

- Do not copy the legacy complete `<html>`, `<head>`, `<body>`, header and footer from AIEFS `*.html` into an override as if it were a standalone page.
- Do not add another `<body>` or reload the Material bundle.
- Do not reference legacy `data.js`, `PHASES`, `CERTIFICATIONS`, `data-theme`, or custom theme toggles.
- Do not use `window.onload`/`DOMContentLoaded` only; add `document$.subscribe(...)` for instant navigation.
- Keep the override small and scoped: `overrides/main.html`, `overrides/404.html`, partial overrides only where necessary.

### 5.2 Proposed overrides

```text
overrides/
  main.html
  404.html
  partials/
    header.html       # optional only if exact native header is insufficient
    footer.html       # optional AIEFS footer/chrome
  hooks/
    aiefs_index.py
    aiefs_links.py
  assets/
    stylesheets/aiefs.css
    javascripts/aiefs.js
    javascripts/widgets/*.js
```

Draft `main.html`:

```jinja
{% extends "base.html" %}

{% block extrahead %}
  {{ super() }}
{% endblock %}

{% block scripts %}
  {{ super() }}
  <script src="{{ 'assets/javascripts/aiefs.js' | url }}"></script>
{% endblock %}
```

Draft `404.html`:

```jinja
{% extends "main.html" %}
{% block content %}
  <h1>404 - Not found</h1>
  <p>The page may have moved. Search the curriculum or return to the catalog.</p>
{% endblock %}
```

Only override `header.html` or `footer.html` if native Material navigation/tabs/search cannot preserve required behavior. Prefer native header/search/tabs and use `extra.css` for visual parity.

### 5.3 HTML route mapping

| Legacy AIEFS HTML | MkDocs target |
| --- | --- |
| `index.html` | Generate `docs/index.md` as native landing page; optional custom hero in `overrides/main.html` |
| `404.html` | `overrides/404.html` |
| `lesson.html` | `docs/phases/<phase>/<lesson>/docs/en.md` and certification lesson docs, plus Material content overrides/hooks |
| `catalog.html` / `catalog.js` | Native index page backed by a catalog hook/frontmatter JSON; no hand-built full HTML page |
| `glossary.html` | `docs/glossary/terms.md` plus generated term pages/hook |
| `roadmap.html` | `docs/roadmap.md` |
| `learning-paths.html` | `docs/learning-paths/*.md`/generated index |
| `how-to-learn.html` | `docs/how-to-learn.md` |
| `certifications.html`, `certification.html`, `assessment.html` | Markdown track pages + assessment widgets/generated manifest route |
| `project.html`, `projects.html` | `docs/projects/<project>/index.md` and project stage pages |
| `skills.html` | `docs/skills/index.md` and canonical skill data |
| `highlights.html` | Native article route with highlight widget mounted on `.md-content` |
| `landscape.html` | Native Markdown page plus manifest-backed filter mount |
| `blogs.html` | MkDocs Material blog plugin or a static `docs/blogs.md`/blog index; retain articles only if legally/architecturally appropriate |
| `playground.html` | Custom route/Markdown page or generated iframe-style mount under `docs/playground.md` |
| `practice.html`/practice routes | `docs/practice/**/*.md` plus scoped runner mount |
| `about.html`, `contact.html`, `developer.html`, `privacy.html`, `sponsors.html`, `whats-new.html`, `inside-*.html` | Native Markdown pages under `docs/` |
| `interviews.html` | `docs/interviews/**/*.md` generated or maintained routes |
| `cheatsheets.html`/print routes | `docs/cheatsheets/**/*.md` with native print/css |
| `catalog.html`, `assessment.html`, `placement` | Custom JS mounts, but not standalone HTML shells |

### 5.4 CSS and visual parity

Audit source families:

- `style.css`: global variables, font, body dot-grid, heading typography, cards, headers, buttons, dark theme.
- `lesson-walkthrough.css`: split walkthrough/dock/figure behavior.
- `code.css`: custom code framing, copy controls, syntax palette.
- `playground.css`: editor/split-screen layout; Material may use `.md-content` only outside the custom route.
- `practice.css`: problem runner/editor/results/hints.
- `certifications.css`: track cards, badges, assessment UI.
- `highlights.css`: highlighting toolbar/store UI.
- `landscape.css`: filter and category cards.
- `projects.css`: project cards, stages, status, certificates.
- `skills.css`: skill catalog.
- Additional `blogs.css`, `cheatsheets*.css`, `compare.css`, `course-home.css`, `credits.css`, `hubs.css`, `interviews.css`, `learning-paths.css`, `placement.css`, `reference.css`, `roadmap.css`, `newsletter.css`, `intelligence-check.css`, `next-step.css`, `certification-badges.css`, and print CSS map to `extra_css` feature layers.

Use verified Material variables rather than replacing Material wholesale:

```css
:root {
  --aiefs-bg: #fafaf5;
  --aiefs-surface: #f3f1e8;
  --aiefs-ink: #1a1a1a;
  --aiefs-ink-soft: #4a4a4a;
  --aiefs-blueprint: #3553ff;
  --aiefs-code-bg: #efece0;
  --aiefs-font-display: 'VT323', monospace;
  --aiefs-font-body: 'Source Serif 4', Georgia, serif;
  --aiefs-font-mono: 'JetBrains Mono', monospace;
}

[data-md-color-scheme="default"] {
  --md-default-bg-color: var(--aiefs-bg);
  --md-default-fg-color: var(--aiefs-ink);
  --md-default-fg-color--light: var(--aiefs-ink-soft);
  --md-primary-fg-color: var(--aiefs-ink);
  --md-accent-fg-color: var(--aiefs-blueprint);
  --md-code-bg-color: var(--aiefs-code-bg);
  --md-text-font-family: var(--aiefs-font-body);
  --md-code-font-family: var(--aiefs-font-mono);
}

[data-md-color-scheme="slate"] {
  --aiefs-bg: #0a0d1a;
  --aiefs-surface: #131830;
  --aiefs-ink: #e8e6dc;
  --aiefs-ink-soft: #a8a6a0;
  --aiefs-blueprint: #6b8eff;
  --aiefs-code-bg: #131830;
}
```

Exact variable names should be validated in the target Material package rather than assumed beyond the reference palette. The reference palette defines `--md-default-bg-color`, `--md-default-fg-color`, `--md-code-bg-color`, `--md-accent-fg-color`, `--md-text-font-family`, `--md-code-font-family`, and `--md-shadow-z1/z2/z3`.

Map Material typography as:

- `theme.font: false` in MkDocs
- vendor VT323, Source Serif 4, and JetBrains Mono locally
- set `--md-text-font-family` to Source Serif 4
- set `--md-code-font-family` to JetBrains Mono
- apply VT323 to `.md-typeset h1/h2/h3` with AIEFS text-transform/spacing

Dark/light parity should use Material's `data-md-color-scheme="default|slate"`, not AIEFS's legacy `data-theme="dark|light"`.

## 6. Interactive widget audit and document$ lifecycle

### 6.1 Instant navigation breakages

- `site/app.js:4` and inline page initialization hooks use `DOMContentLoaded`; migrate to `document$.subscribe(...)`.
- `about.html:197`, `catalog.html:1182`, `blogs.js:84`, `certifications.js:1170`, `practice.js:754`, `landscape.js:534` use ready-state/DOMContentLoaded mounts.
- `catalog.html:1590` listens to `popstate`; Material instant navigation should use `document$` and Material route state, not browser full reload assumptions.
- Many widgets directly query `document` and assume one page shell. Split mounts should require an explicit root element and return a destroy callback.
- Legacy theme listeners in `theme-menu.js`, `header.js`, `build-*.js` THEME_SCRIPT strings duplicate Material palette controls and must retire or adapt.
- Inline scripts in `lesson.html`, `playground.html`, `catalog.html`, and generated `build-*.js` pages must become `extra_javascript` modules or MkDocs hook-generated scoped mounts.

### 6.2 Widget classification

| Widget/module | Classification | Port action |
| --- | --- | --- |
| Material header/search/tabs/palette | Replace with native | Remove legacy header, `header.js`, `cmdpalette.js`, `theme-menu.js`, `lang-picker.js` where native features suffice |
| Built-in search | Replace with native | Use MkDocs built-in `search` plugin; retire Pagefind and `build-search.js` |
| Footer/back-to-top/navigation tabs | Replace with native | Use Material `navigation.footer`, `navigation.top`, native tabs |
| Code copy | Replace with native | Enable `content.code.copy`, `content.code.select`, `content.code.annotate` |
| TOC | Replace with native | Use `toc.follow`; optionally `navigation.indexes` |
| `progress.js` / `AIFSProgress` | Extract mount/destroy | Retain localStorage progress API; mount into lesson-specific selectors via `document$.subscribe`; persist `aifs:progress:v2` |
| `next-step.js` | Extract mount/destroy | Mount on lesson completion/footer elements and destroy on navigation |
| Highlights modules | Extract mount/destroy | Scope to `.md-content__inner`; remove document-global event leaks; support instant navigation |
| `lesson-walkthrough.js` | Extract mount/destroy | Mount against lesson article and figure containers; preserve split/dock |
| `lesson-figures.js`, `figures*.js` | Extract mount/destroy | Central registry in `overrides/assets/javascripts/figures.js`; mount `[data-figure]` |
| Mermaid | Replace/retain native | Use pymdownx superfences Mermaid support or Material's registered Mermaid runtime; no legacy figure dependency if native syntax suffices |
| Quiz renderer / inline lesson quiz | Extract mount/destroy | Parse `quiz.json` hook output or frontmatter/Markdown generated data; mount scoped quiz forms |
| Practice runner and worker | Extract mount/destroy | Keep Web Worker/Pyodide but scope mount; worker URLs and state cleanup are required |
| Playground loader/runtime | Extract mount/destroy | Preserve lesson code map, editor, run state; vendor dependencies; add worker/asset cleanup |
| `certifications.js` / `certification-progress.js` | Extract mount/destroy | Build native certification Markdown pages plus scoped assessment/checkpoint components |
| `catalog.js` / catalog page | Extract or generate | Prefer generated Markdown/index or one catalog mount fed by a hook-generated JSON manifest |
| `landscape.js` | Extract mount/destroy | Manifest-backed `.md` page and scoped filters/search |
| `projects.js` | Extract mount/destroy | Native project pages + scoped project filter/stage interactions |
| `interviews.js` | Extract mount/destroy | Markdown pages and native details/admonitions for folded answers |
| `blogs.js` | Replace or extract | Prefer Material blog plugin; otherwise explicit static data mount |
| `skills-demo.js` | Extract mount/destroy | Mount on skill catalog/demo route |
| `placement.js`, `start-guide.js`, `intelligence-check.js` | Extract mount/destroy | Scope each to explicit route containers |
| `tts.js` | Extract mount/destroy | Integrate only with article content and stop speech on navigation |
| `dither.js`, `star-nudge.js`, `newsletter.js` | Retire or extract | Retain only if part of intentional AIEFS visual language; otherwise retire |
| `deepen-history.js`, `fetch-translation-coverage.js`, `fetch-releases.js` | Retire as legacy build/prebuild | Replace with build hooks or remove remote build-time fetches |

### 6.3 Lifecycle adapter contract

All custom JavaScript should be loaded once and use:

```javascript
(function () {
  const mounted = new WeakMap();

  function destroyScoped(root) {
    const state = mounted.get(root);
    if (state && typeof state.destroy === "function") state.destroy();
    mounted.delete(root);
  }

  function mountPage() {
    document.querySelectorAll("[data-aiefs-widget]").forEach((root) => {
      if (mounted.has(root)) return;
      const state = mountWidget(root);
      mounted.set(root, state);
    });
  }

  document$.subscribe(() => {
    mountPage();
  });
})();
```

The implementation must:

- unsubscribe/remove `window` and `document` listeners on `destroy()`
- clear timers, observers, workers, TTS, intervals, and event delegation
- avoid global state keyed only to `document.readyState`
- pass explicit route selectors and not assume `body`/`main` IDs
- preserve localStorage progress across instant navigations
- suppress mount work on pages without matching `[data-aiefs-widget]`

### 6.4 External dependencies

| Dependency | Current use | Port action |
| --- | --- | --- |
| Google Fonts | Every legacy page/builder `FONT_LINK` | Set `theme.font: false`, vendor VT323/Source Serif 4/JetBrains Mono under `docs/assets/fonts/`, remove remote preconnect and font CSS |
| Vercel analytics | `va.vercel-scripts.com/v1/script.js` | Remove; Material analytics optional and must not be configured for private/offline builds |
| jsDelivr KaTeX | print/render code | Replace print KaTeX with Python/pymdownx output or local vendored assets |
| jsDelivr Pyodide | practice/playground runtime | Vendor a pinned Pyodide release or use a documented first-party package mirror; no unpinned runtime CDN fallback |
| GitHub API/raw/blob | lesson translation/content fallback, landscape stars, source links | Keep read-only source links or build locally; remove runtime API fetches and remote raw fallback |
| Portfolio API | blog feed/article mirror | Replace with Material blog source or remove the dynamic reader; do not retain Vercel fetch/caching behavior |
| GitHub Releases | build metadata | Remove build-time runtime fetch or generate a static snapshot in an explicitly reviewed data file |
| Pagefind | search | Retire; use Material built-in search plugin |
| Vercel routing/functions | `vercel.json`, `api/` | Retire after static routes are verified |

## 7. Canonical index, nav, and llms.txt

### 7.1 One canonical source of truth

Retire the split between:

- `scripts/build_catalog.py`
- `site/build.js`
- generated `site/data.js`, `certification-catalog.js`, search maps, and SEO JSON

Create one Python catalog/index module, for example:

```text
scripts/aiefs_catalog.py
scripts/aiefs_mkdocs_hook.py
```

Responsibilities:

1. Scan `docs/phases/*/*/docs/en.md`.
2. Scan `docs/certifications/*/lessons/*/docs/en.md`.
3. Scan project/manual/cheat-sheet/interview/practice/glossary/compare/learning-path manifests.
4. Parse lesson metadata and quiz JSON.
5. Generate `mkdocs.yml.nav` entries.
6. Generate `/llms.txt` content from a canonical ordered list.
7. Generate hook data for catalog, catalog filters, and landscape/project indexes.
8. Optionally emit a JSON manifest for custom widgets under `site/aiefs-data.json` at build time, outside source control.

Do not maintain a second hand-written nav plus a generated nav. MkDocs `nav:` should be generated by the hook or a pre-build script immediately before `mkdocs build`.

A hook is preferred for build-time nav/data because MkDocs hooks can mutate config/pages and copy output artifacts. Keep curriculum audits as independent repository tools, not as the MkDocs renderer.

### 7.2 Root llms.txt

The legacy `site/llms.txt` must become a build artifact or repository source under a controlled location:

- Generator source: `scripts/aiefs_catalog.py`
- Canonical output: `llms.txt` at the repository root
- MkDocs build hook: copy it to `site/llms.txt`
- Validation: exactly one discovery section and no duplicate headings

Do not let `scripts/build_catalog.py` and `site/build.js` each write separate llms files.

### 7.3 Frontmatter migration

The lesson template currently uses bold Markdown metadata, not YAML:

```markdown
**Type:** Learn
**Languages:** Python, TypeScript
**Prerequisites:** None
**Time:** ~30 minutes
```

Recommended approach:

- **Preserve upstream compatibility:** keep the bold fields in `docs/en.md` for audits/templates.
- **Add optional YAML frontmatter** for MkDocs-specific metadata:

```yaml
---
title: Lesson Title
description: One-line hook
type: Learn
languages:
  - Python
  - TypeScript
prerequisites:
  - phases/00-setup-and-tooling/01-dev-environment
estimated_minutes: 30
hide:
  - navigation
---
```

- Use a MkDocs hook to parse both frontmatter and bold fields and expose normalized metadata.
- In a later migration, bold fields can remain a generated compatibility block and YAML becomes canonical for MkDocs, but do not rewrite every 542 lessons in a first port.
- Quiz JSON should remain separate unless a formal frontmatter migration is explicitly approved. It already has the schema expected by the curriculum audits.

### 7.4 Draft mkdocs.yml

```yaml
site_name: AI Engineering from Scratch
site_url: https://aiengineeringfromscratch.com/
repo_url: https://github.com/rohitg00/ai-engineering-from-scratch
repo_name: rohitg00/ai-engineering-from-scratch
edit_uri: edit/main/docs/
docs_dir: docs
site_dir: site
use_directory_urls: true

theme:
  name: material
  custom_dir: overrides
  language: en
  font: false
  favicon: assets/favicon.png
  icon:
    repo: fontawesome/brands/github
  features:
    - announce.dismiss
    - content.code.annotate
    - content.code.copy
    - content.code.select
    - content.tabs.link
    - content.tooltips
    - navigation.footer
    - navigation.indexes
    - navigation.instant
    - navigation.instant.prefetch
    - navigation.instant.progress
    - navigation.sections
    - navigation.tabs
    - navigation.top
    - search.highlight
    - search.share
    - search.suggest
    - toc.follow
  palette:
    - media: "(prefers-color-scheme)"
      toggle:
        icon: material/brightness-auto
        name: Use system theme
    - media: "(prefers-color-scheme: light)"
      scheme: default
      primary: indigo
      accent: indigo
      toggle:
        icon: material/weather-night
        name: Switch to dark mode
    - media: "(prefers-color-scheme: dark)"
      scheme: slate
      primary: indigo
      accent: indigo
      toggle:
        icon: material/weather-sunny
        name: Switch to system theme

plugins:
  - search:
      separator: '[\s\u200b\-,_:!=\[\]()"`/]+|(?!\b)(?=[A-Z][a-z])'
  # Add offline only in a separate OFFLINE build; it is incompatible with
  # navigation.instant and should not be enabled together with it.

markdown_extensions:
  - abbr
  - admonition
  - attr_list
  - def_list
  - footnotes
  - md_in_html
  - tables
  - toc:
      permalink: true
  - pymdownx.arithmatex:
      generic: true
  - pymdownx.betterem:
      smart_enable: all
  - pymdownx.details
  - pymdownx.emoji:
      emoji_index: !!python/name:material.extensions.emoji.twemoji
      emoji_generator: !!python/name:material.extensions.emoji.to_svg
  - pymdownx.highlight:
      anchor_linenums: true
      line_spans: __span
      pygments_lang_class: true
  - pymdownx.inlinehilite
  - pymdownx.keys
  - pymdownx.magiclink:
      normalize_issue_symbols: true
  - pymdownx.snippets
  - pymdownx.superfences:
      custom_fences:
        - name: mermaid
          class: mermaid
          format: !!python/name:pymdownx.superfences.fence_code_format

hooks:
  - scripts/aiefs_mkdocs_hook.py

extra_css:
  - assets/stylesheets/aiefs.css
  - assets/stylesheets/aiefs-code.css
  - assets/stylesheets/aiefs-widgets.css

extra_javascript:
  - assets/javascripts/aiefs.js

extra:
  social:
    - icon: fontawesome/brands/github
      link: https://github.com/rohitg00/ai-engineering-from-scratch

validation:
  omitted_files: warn
  absolute_links: warn
  unrecognized_links: warn
  anchors: warn

nav:
  - Home: index.md
  - Catalog: catalog.md
  - Roadmap: roadmap.md
  - Projects: projects/index.md
  - Glossary: glossary/index.md
  - Certifications: certifications/index.md
  - Practice: practice/index.md
  - Interviews: interviews/index.md
  - Manuals: manuals/index.md
  - About: about.md
```

Replace only the illustrative `nav` with generated nav entries in the canonical catalog pass. Preserve public URL paths via directory URLs.

## 8. Execution plan

### Phase 1 - Baseline and dependency inventory

1. Create a refactor branch.
2. Record baseline audit/build results in a local scratch file outside Git.
3. Pin the target `mkdocs-material` and MkDocs versions in `requirements.txt`.
4. Verify that all referenced Material features and blocks exist in the pinned version.

### Phase 2 - Content migration

1. Execute the `git mv` sequence.
2. Convert existing `docs/i18n.md` collision.
3. Update script/workflow/discovery paths.
4. Recalculate relative Markdown links and validate against MkDocs strict build.
5. Keep public route names stable.

### Phase 3 - Scaffold pure MkDocs

1. Add root `mkdocs.yml` and `overrides/`.
2. Create native Markdown landing and route pages.
3. Add only required Material partial overrides.
4. Add `extra_css` and `extra_javascript`.
5. Add an offline build profile only as a separate environment/CI job.

### Phase 4 - Widget adaptation

1. Replace header/search/theme/TOC/code-copy with native Material features.
2. Extract stateful widgets behind `mount(el)`/`destroy()`.
3. Replace ready-state hooks with `document$.subscribe`.
4. Vendor fonts/Pyodide/KaTeX assets.
5. Remove analytics and remote runtime APIs.
6. Create smoke tests for instant navigation.

### Phase 5 - Canonical indexing

1. Consolidate catalog, nav, llms, and site metadata generation.
2. Generate `llms.txt` once.
3. Update frontmatter compatibility parsing.
4. Remove old `site/build*.js` and Pagefind assumptions.

### Phase 6 - Legacy retirement

1. Verify MkDocs routes and widgets.
2. Remove `api/`, `vercel.json`, legacy `site/` source, Node build scripts, and Pagefind.
3. Add `site/` to `.gitignore`.
4. Commit in logical refactor stages, not one destructive commit.

## 9. Verification gate

### 9.1 Strict build

```bash
python3 -m mkdocs build --strict
python3 -m mkdocs build --strict --clean --dirty=false
```

Or, if the executable is on `PATH`:

```bash
mkdocs build --strict
mkdocs build --strict --clean
```

### 9.2 Curriculum audits

```bash
python3 scripts/audit_lessons.py
python3 scripts/audit_certifications.py
python3 scripts/check_quiz_bias.py --check
python3 scripts/link_check.py --strict
node scripts/audit_manuals.js
node scripts/interviews/validate.js
node scripts/check_readme_counts.py
```

### 9.3 llms.txt

```bash
python3 scripts/aiefs_catalog.py --llms llms.txt
python3 scripts/aiefs_catalog.py --verify
mkdocs build --strict
test -f site/llms.txt
test "$(grep -c '^## ' llms.txt)" -ge 1
test "$(grep -c '^# AI Engineering from Scratch' llms.txt)" -eq 1
python3 -m unittest scripts.test_link_check
```

A stricter validator should assert:

- exactly one curriculum summary heading
- no duplicate route headings
- every lesson/public route exists in `docs/` or is an intentional generated route
- no legacy `site/build*.js` references
- no Pagefind references
- no Vercel/API route assumptions

### 9.4 Interactive smoke tests

Run via Playwright or browser automation:

1. Load home, catalog, a lesson, project, practice, playground, certification, landscape, and 404.
2. Navigate through at least five Material instant-navigation transitions.
3. Verify no duplicate mount occurs after each transition.
4. Toggle light/dark and verify palette state persists.
5. Run a quiz: pre/check/post questions update without a full reload.
6. Set and clear progress checkpoints.
7. Scroll/highlight text and leave/re-enter the page.
8. Open and close the walkthrough dock/figure dock.
9. Run a practice problem and confirm Web Worker cleanup.
10. Run a playground example and confirm run progress and code state cleanup.
11. Verify built-in search and search navigation.
12. Use browser history/back/forward and ensure no stale widget DOM remains.
13. Verify catalog/landscape/project filters remount after instant navigation.
14. Disable JavaScript and verify native Markdown content remains readable.

Suggested automated command structure:

```bash
mkdocs build --strict
python3 scripts/smoke_mkdocs.py --base-url http://127.0.0.1:8000
python3 -m http.server 8000 --directory site
```

### 9.5 Regression acceptance criteria

- No content remains in root content folders after migration.
- `site/` contains only MkDocs build output and is absent from Git.
- No legacy Node Vercel build is required for `mkdocs build`.
- Built-in Material search works and Pagefind is gone.
- `navigation.instant` works with scoped, destroyable widgets.
- Material header/tabs/footer/theme/search are native or intentionally overridden through verified blocks.
- Fonts and interactive dependencies are local or explicitly pinned.
- No Vercel analytics, remote GitHub API, or remote raw fallback executes in the browser.
- `llms.txt` is generated once and is present at both repository root source and `site/llms.txt` output.
- Public curriculum routes remain stable or redirects are explicitly listed.
- Curriculum, certification, manual, quiz, link, README, and interview audits pass.
