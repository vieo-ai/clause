# Clause Integration Cross-Audit

**Scope:** Cross-audit of [`FORK_REPORT.md`](FORK_REPORT.md) against the live `M:\cx\os` ClauseOS checkout for a future `aiefs` → `ccefs` → `clause` → `vieo` integration.

**Mode:** Read-only audit. The only file created by this task is this report in the current ccefs root. No files were modified, moved, staged, committed, or deleted in either repository.

**Checkout caution:** `M:\cx\os` is on `main` tracking `origin/main`, but its worktree is dirty: `TASK-v3.md`, three alternate docs/ccefs versions, one audit, and an image are untracked. Those files were treated as evidence only and were not touched. See the `git status --short` observation recorded in this audit.

**Reference convention:** AIEFS findings point to line-numbered sections of [`FORK_REPORT.md`](FORK_REPORT.md). Clause references use absolute paths under `M:\cx\os`; filesystem inventories, Git refs, and package-cache presence are command observations and do not have source-file line numbers.

## 1. Root and Directory Collision Validation

### Clause root inventory

The tracked root files in the current Clause checkout are:

```text
.clause.toml
.gitattributes
.gitignore
.mise.000-paths.toml
.mise.010-bootstrap.toml
.mise.020-sdk.toml
.mise.030-agents.toml
.mise.040-ade.toml
.mise.050-cloud.toml
.mise.990-env.toml
.mise.toml
apm.yml
CHANGELOG.md
cx.bat
cx.ps1
cx.sh
LICENSE
README.md
TASK.md
```

These entries came from `git ls-files` at `M:\cx\os`. The physical filesystem additionally has `.mise.060-net.toml` through `.mise.140-backoffice.toml`; those nine files are ignored/untracked in the current checkout, not part of its tracked root contract. The tracked root inventory therefore differs from the fuller filesystem list in the original inspection prompt.

The specified Clause top-level directories are all present and tracked: `.apm/`, `.github/`, `.mise/`, `config/`, `docs/`, `ops/`, `packages/`, `projects/`, `resources/`, `scripts/`, `site/`, and `tests/`. The filesystem also contains `.archive/` and `.ground/`; `.home/` exists but is ignored/local state. The Clause `.gitignore` explicitly ignores `.home/`, `.ground/`, and `.archive/` ([`M:\cx\os\.gitignore:4-6`](M:/cx/os/.gitignore#L4)).

The ccefs filesystem inventory and proposed relocations are in [`FORK_REPORT.md:11-34`](FORK_REPORT.md#L11) and [`FORK_REPORT.md:52-97`](FORK_REPORT.md#L52).

### Collision matrix

| Path / scope | Clause state | ccefs current or proposed state | Finding |
| --- | --- | --- | --- |
| `README.md` | Tracked root file | Current AIEFS root README; planned move to `docs/aiefs/README.md` | Exact current collision. The proposed relocation is correct; do not merge the AIEFS README over Clause’s root README. |
| `LICENSE` | Tracked root file | Current AIEFS root license; planned move to `docs/aiefs/LICENSE` | Exact current collision, cleanly avoided by the proposed destination. Clause should retain root license ownership. |
| `CHANGELOG.md` | Tracked root file | Current AIEFS root changelog; planned move under `docs/aiefs/` | Exact current collision, avoided if relocated. |
| `.gitignore` | Tracked root file | Current AIEFS root ignore policy; deliberately omitted from the `git mv` list | Exact hidden-file collision. Merge only required AIEFS patterns into Clause’s ignore file; do not replace it. |
| `.github/` | Tracked root directory | Current AIEFS workflows and issue forms; report says not to move wholesale | Exact collision. Merge/adapt selected workflows and forms into Clause’s directory, with all source paths rewritten. |
| `projects/` | Tracked root directory | Current AIEFS project curriculum; proposed `docs/aiefs/projects/` | Exact current collision; proposed namespace removes the root collision. |
| `scripts/` | Tracked root directory | Current AIEFS scripts; proposed `docs/aiefs/scripts/` | Exact current collision; proposed namespace removes it only after every caller/workflow is updated. |
| `site/` | Tracked output-contract directory; contains tracked `site/README.md` | Current AIEFS site has HTML, CSS, and JS source; proposed `docs/aiefs/site-legacy/` | Exact current collision and high-risk build seam. AIEFS source must leave root `site/`. Clause’s tracked `site/README.md` itself conflicts with the directory’s stated generated-output contract (see Area 2). |
| `docs/` | Tracked Clause documentation root | ccefs already has `docs/`; proposed curriculum roots are `docs/aiefs/` and `docs/tracks/` | Shared parent is intentional. `docs/aiefs/` and `docs/tracks/` are absent in Clause today, so those destinations are clear. Do not place bulk curriculum at the top level of Clause’s existing `docs/ccefs/`. |
| `docs/ccefs/` | 25 tracked Clause CCEFS documents named `00`–`23` and `n10` | The proposed four-track description also assigns Track 1 the path `docs/ccefs/` | Same semantic namespace and likely future filename collision. Keep existing Clause specs intact; create any new lesson route in a dedicated child such as `docs/ccefs/curriculum/`, or reconcile individual documents by reviewed PR instead of overlaying files. |
| `docs/adr/` | 13 tracked ADRs (`adr_001`–`adr_013`) | AIEFS curriculum move maps its own glossary, manuals, etc. under `docs/aiefs/`; it does not need Clause’s ADR directory | No exact path collision under the current mapping. Clause ADRs remain Clause-owned and should not be copied or renamed. |
| `docs/tracks/` | Absent | Report identifies this as the desired destination for Track 2 | Clear destination in current Clause checkout. Use stable subdirectories per track. |
| `mkdocs.yml`, `overrides/`, root `llms.txt` | Absent | Proposed Clause portal configuration/output index | No existing exact path collision. Keep `mkdocs.yml` and `overrides/` Clause-owned root integration files; generate `llms.txt` from the unified index. |
| `package.json` | No tracked or physical Clause root `package.json` found | ccefs root has `package.json`, planned to move to `docs/aiefs/package.json` | No current root-file collision; the proposed nested location avoids one. Do not introduce a competing Clause root package manifest just to build the curriculum. |
| `requirements.txt`, `vercel.json`, `.coderabbit.yaml`, `AGENTS.md` | Not present as tracked Clause root files in the audited tree | Present in the ccefs inventory; planned relocation under `docs/aiefs/` (with `.coderabbit.yaml` under metadata) | No current same-name root collision, but the relocated tooling must use namespaced paths and must not assume root ownership. |
| `.mise*.toml`, `cx.*`, `apm.yml`, `TASK.md` | Clause-owned tracked root files | Not listed as ccefs root files | No current same-path ccefs item. Preserve Clause toolchain, entrypoint, and task files. |
| `.claude/` | No Clause root `.claude/` directory found | ccefs currently has `.claude/`, proposed under `docs/aiefs/.claude/` | No exact path collision, but relocating it breaks default host discovery. Keep a Clause-owned root adapter that points to canonical AIEFS skills rather than duplicating skill sources. |

This validates the major collisions listed in [`FORK_REPORT.md:37-50`](FORK_REPORT.md#L37), and tightens its Track 1 placement: the report maps AIEFS to `docs/aiefs/` correctly, but its proposed Track 1 label at [`FORK_REPORT.md:213`](FORK_REPORT.md#L213) overlaps the already-populated Clause docs/ccefs namespace.

## 2. `docs/` and `site/` SSOT Architecture Validation

### Current docs ownership

[`M:\cx\os\docs\README.md:1-13`](M:/cx/os/docs/README.md#L1) defines `docs/` as the technical documentation, ADR, and CCEFS SSOT root; it says:

* `docs/adr/` contains ADRs `adr_001` through `adr_013` (line 11).
* `docs/ccefs/` contains the master specs `00`–`24` and `n10`, plus research governance records (line 12).
* `docs/audits/` contains repository audit records (line 13).

Tracked inventory confirms 25 files in `docs/ccefs/`, 13 ADRs, two tracked audit files, and one tracked diff file. The checkout also has untracked alternatives `docs/ccefs/05-source-bundle-audit-report-v2.md`, `docs/ccefs/21-github-issues-batch3-defect-remediation-v3.md`, and `docs/ccefs/n10-clause-os-agile-reconstruction-v5.md`; these are current local work and must not be overwritten or accidentally treated as tracked baseline.

The actual Clause `docs/ccefs/01-ccefs-30-modules-v4.3.md` already describes Track 2A/2B/2C for Claude Code, OpenClaw, and Hermes (lines 30–43 and 135 onward); `docs/ccefs/04-vieo-ai-curriculum-portal.md` describes the four-track architecture and Track 2 (lines 27 and 50–84). This is more developed than the original AIEFS report could see. The current Clause docs search found OpenClaw, Claude Code, and Hermes references but no authored Odin lesson route or exact ShareAI track entry. “ShareAI” and Odin therefore remain integration-content requirements, not confirmed existing files.

Recommended safe layout:

```text
docs/
  adr/                      # Clause-owned ADRs; unchanged
  audits/                   # Clause-owned audit records; unchanged
  ccefs/                    # Existing Clause CCEFS specs; preserve names 00–23, n10
    curriculum/             # Optional new, separately versioned lesson route
  tracks/
    shareai/                # If/when authored
    openclaw/               # New practical route referencing existing specs
    hermes/                 # New practical route referencing existing specs
    bonus/
      claude-code-in-clause/
      odin/
  aiefs/                    # Relocated AIEFS reference encyclopedia and assets
```

The parent directory names are not enough to guarantee safety: do not copy AIEFS numbered `00`–`24`/`n10` specs into the top level of `docs/ccefs/`. The namespaced `docs/aiefs/` destination proposed in [`FORK_REPORT.md:52-97`](FORK_REPORT.md#L52) is absent and clean. `docs/tracks/` is also absent. The current `docs/ccefs/` root is not empty and must remain intact.

### MkDocs and root `llms.txt`

No Clause root `mkdocs.yml`, `mkdocs.yaml`, `overrides/`, or `llms.txt` exists. [`M:\cx\os\site\README.md:1-21`](M:/cx/os/site/README.md#L1) says `site/` is generated documentation output and names `mkdocs build` as the producer (lines 5, 11, and 18–20). That contract matches the requested site role, but the tracked file `M:\cx\os\site\README.md` is physically inside the output directory. MkDocs may clean or overwrite that directory during build. Relocate the explanatory README to `docs/` or otherwise remove it from the generated output tree before making `/site/` transient.

Clause’s `.gitignore` currently ignores `.home/`, `.ground/`, `.archive/`, and `.cache/` (lines 4–10) but has no `site/`, `node_modules/`, `.venv/`, Python cache, or MkDocs cache rule; this file is 53 lines and the full-file search confirmed those patterns are absent. Add root-anchored output/cache ignores after preserving/moving the tracked `site/README.md`, for example `/site/`, `**/node_modules/`, `**/.venv/`, `__pycache__/`, and `.pytest_cache/` as needed. Avoid an overly broad docs ignore.

## 3. `cx bundle` and Hermetic Substrate Impact

### Bundle behavior

[`M:\cx\os\scripts\cli\nu\commands\bundle.nu:1-11`](M:/cx/os/scripts/cli/nu/commands/bundle.nu#L1) documents `cx bundle`, the output path for `06-clauseos-source-bundle.md`, and a `--include-docs` switch whose comment says “default: true.”

The implementation does **not** use the `include_docs` value after the signature. It gathers `git ls-files` at lines 29–36, then excludes only `.home/` and known binary/lock extensions at lines 41–58. There is no `docs/` or curriculum-prefix filter. Consequently:

1. The flag is currently inert (and its comment does not describe executable behavior).
2. Tracked Markdown under any future `docs/aiefs/` or `docs/tracks/` path will be included in the bundle by the current source-file filter.
3. Moving AIEFS content into `docs/` without a filter risks a very large `06-clauseos-source-bundle.md`, despite the output being generated under `.ground/hermetics/`.

Recommended exact rule in `bundle.nu`:

```text
bulk_curriculum =
  rel starts with "docs/aiefs/"
  OR rel starts with "docs/tracks/"
  OR rel starts with "docs/ccefs/curriculum/"
```

Exclude `bulk_curriculum` from the default source bundle even when Clause documentation is included. Add an explicit, clearly named opt-in (for example `--include-curriculum`) if a full curriculum archive is genuinely needed. Keep Clause system specs in `docs/ccefs/` and ADRs in `docs/adr/` eligible for the normal bundle. Normalize separators to `/` before testing prefixes, as the existing code already does at line 50.

The existing `--include-docs` switch should be made meaningful or removed. Do not simply rely on its misleading comment: define and test its default, document which docs are included, and test that the prefixes above remain excluded from the normal Clause bundle. This behavior is a prerequisite to the CCEFS docs sync.

### Hermetic environment and tools

The tracked SDK manifest [`M:\cx\os\.mise.020-sdk.toml:5-18`](M:/cx/os/.mise.020-sdk.toml#L5) pins:

* Node `26.15.1` (line 13)
* Python `3.12.9` (line 14)
* pnpm `12.4.2` (line 17)
* uv `0.13.17` (line 18)

No Bun, MkDocs, or Material tool is pinned in the audited SDK manifests/config. The current Windows `.home` contains mise install directories for `node`, `python`, `pnpm`, and `uv`, matching the pinned SDK tool categories. The install directories alone do not prove the binaries’ active versions, package registries, or all transitive packages are cached. No Bun install directory was observed.

`M:\cx\os\config\env\20-toolchains.toml:7-19` directs mise data/cache/state/config/install locations into Clause home and sets `MISE_NOT_FOUND_AUTO_INSTALL = "0"` (line 18). `M:\cx\os\config\env\00-core.toml:8-22,28-50,53-76` defines `.home/`, XDG/cache locations, and platform paths. The five tracked `config/env/*.toml` files are `00-core.toml`, `10-identity.toml`, `20-toolchains.toml`, `30-shell.toml`, and `40-ml-hub.toml`.

This is filesystem/toolchain confinement, not proof of network isolation. The inspected `cx.ps1` explicitly describes host-Mise hygiene and filesystem confinement in lines 179–186, and `cx.sh` does likewise in lines 191–200; neither establishes an egress-deny policy. An air-gap must be provided by the actual sandbox/network policy or by running without network, not inferred from `CLAUSE_HOME`.

## 4. Air-Gap and Portal Build Validation

### What happens inside the current `.home` model

* Node and Python runtimes, pnpm, and uv are pinned and their mise installation directories exist in this Windows checkout.
* MkDocs/Material are not pinned; there is no root Python docs dependency lock/manifest or `mkdocs.yml`. Therefore a proposed `cx docs:build` cannot be assumed to run today. Unless the command installs or dispatches a configured MkDocs environment, `mkdocs` will be unavailable. With auto-install disabled (`config/env/20-toolchains.toml:16-19`), a missing mise tool is not silently installed.
* Even after adding MkDocs, the packages and transitive dependencies need to be present in `.home`’s cache or a checked-in/offline wheelhouse. An air-gapped package installation with no cache will fail. Pin and hash dependencies; build/test from a clean cache in an isolated no-network run.
* `cx docs:serve` likewise requires the MkDocs package to be installed locally. It can serve loopback once installed and once all theme/widget assets are local; a remote font, CDN, Pyodide, or API call will not work in an actual air gap.
* ccefs has browser-build dependencies in its `package.json` described in [`FORK_REPORT.md:112-147`](FORK_REPORT.md#L112): CodeMirror packages, `@lezer/highlight`, `@pierre/diffs`, esbuild, Pagefind, Pyodide, and Shiki packages. If retained, pin/lock and pre-cache all required npm tarballs/transitive dependencies in the `.home` pnpm store, or vendor the final first-party bundles/runtime assets. Clause currently has no root `package.json`; do not create one as an unreviewed side effect.
* If Pagefind is replaced with Material search as planned in [`FORK_REPORT.md:126`](FORK_REPORT.md#L126), do not carry Pagefind’s package and generated index into the new portal.

### External dependencies identified in the original audit

The ccefs findings at [`FORK_REPORT.md:135-144`](FORK_REPORT.md#L135) identify these concrete offline blockers:

| Dependency | Required treatment |
| --- | --- |
| Google Fonts (`fonts.googleapis.com`, `fonts.gstatic.com`) | Vendor the required licensed font files into local assets or use system font stacks. |
| Pyodide/WASM and package assets from jsDelivr | Vendor the exact Pyodide runtime and required packages into local site assets/cache; confirm worker URLs and MIME/static-serving behavior. Otherwise disable browser execution with a clear explanation offline. |
| KaTeX CDN from jsDelivr | Vendor CSS, fonts, and JS or eliminate the CDN and use local rendering. |
| Vercel analytics script | Omit from the offline portal. |
| GitHub/releases/translation-coverage/repository APIs | Do not call during normal build/serve. Use checked-in snapshots, or a separate optional online refresh workflow. |
| GitHub raw/tree source fallback in playground | Make local docs/lesson assets the source of truth; do not fall back to the network in air-gap mode. |
| Pagefind | Either bundle its generated JS/WASM/index locally or replace it with Material’s locally bundled search. |

Also remove online asset URLs from generated HTML, not merely authored templates: old generators emitted Google Fonts and analytics. Use a final offline-build audit that fails on any external script, stylesheet, font, worker, WASM, or `fetch()` URL required for core behavior. External hyperlinks in explanatory prose are fine; runtime dependencies are not.

Recommended vendoring/cache contract:

1. A pinned, hash-checked MkDocs/Material Python dependency set stored in `.home`’s uv cache or an offline wheelhouse. Avoid custom Python plugins; use native Material features or a minimal hook.
2. A pinned pnpm lockfile for any retained page-element bundles, with package tarballs preloaded into Clause’s `.home` pnpm store. Cache alone should be reproducible from the lockfile, not dependent on a developer’s global state.
3. Locally served fonts, KaTeX if retained, Pyodide runtime/package artifacts if browser execution remains, and all generated worker/chunk assets.
4. A build/test mode that sets offline package-manager behavior and blocks network access, followed by `cx docs:build`, link checks, and `cx docs:serve` smoke tests.

## 5. Merge and Upstream Sync Strategy

### Live Git evidence

Read-only Git inspection of `M:\cx\os` found:

* Current branch: `main`, tracking `origin/main`; current HEAD `b63d231` dated 2026-12-21. Only one local branch exists; remote-tracking refs include `origin/main` and symbolic `origin/HEAD`.
* Only configured remote: `origin`, `git@github.com:vieo-ai/clause.git`; no `ccefs` or `aiefs` remote/ref is present.
* 20 tags were listed, including milestone and `v0.8`/`v0.9` development tags.
* The Clause worktree is dirty with the untracked files noted at the top of this report.
* The ccefs checkout used for `FORK_REPORT.md` has no usable Git metadata, so no merge base, source branch, remote, or upstream history relationship can be verified here.
* [`M:\cx\os\.gitattributes:1-15`](M:/cx/os/.gitattributes#L1) only defines text normalization and EOL rules. It contains no path ownership or `merge=ours` rule.
* The remote and `main` branch settings are in `M:\cx\os\.git\config:7-12`; branch/tag inventory above came from read-only `git branch -a -vv`, `git tag --list`, and `git remote -v`.

### Recommendation

Do **not** merge the whole ccefs root into Clause with `git merge ccefs/main --allow-unrelated-histories` as the normal integration/sync method. It brings root `README.md`, `.gitignore`, `LICENSE`, `.github/`, `scripts/`, `projects/`, and `site/` into a repository that already owns those paths. `--allow-unrelated-histories` permits the merge graph; it does not solve path ownership, preserve Clause content automatically, or guarantee future clean pulls.

Prefer a stable subtree boundary and explicit ownership:

1. In ccefs, finish a tracked, validated `docs/aiefs/` subtree and publish it as a split/export ref using `git subtree split --prefix=docs/aiefs`. If Track 2 is upstream-maintained, publish `docs/tracks/` as its own split ref too. Include no root manifests or shared Clause paths in these exported refs.
2. In Clause, add a named `ccefs` remote only after confirming its canonical URL/branch. Add each exported subtree at its owned destination once; use subsequent `git subtree pull --prefix=docs/aiefs ccefs <aiefs-split-ref>` (and a separate prefix/ref for `docs/tracks/`) for deliberate upstream sync.
3. Keep Clause root `README.md`, `LICENSE`, `CHANGELOG.md`, `.gitignore`, `.github/`, `scripts/`, `projects/`, and the MkDocs shell under Clause ownership. ccefs export refs should not contain these paths.
4. Treat `docs/ccefs/` and `docs/adr/` as Clause-owned existing documentation unless an explicit, file-by-file ownership agreement changes that. Sync only a dedicated new curriculum child if needed.
5. Reconcile `.gitignore` changes in a Clause PR; never rely on an upstream whole-file replacement. Keep `.gitattributes` for normalization only. Do **not** use a blanket `merge=ours` for shared files: it can silently discard legitimate upstream changes and masks unresolved ownership. Path exclusion in the ccefs export is safer and reviewable.

Subtree split/pull preserves a reviewable upstream lineage for the selected prefix and limits syncs to the destination. It still requires stable prefixes and a clean, reviewed source tree; it does not replace validation or the initial layout agreement. If the Clause team instead wants the curriculum as a one-time import with no ongoing upstream sync, a curated orphan/clean export branch is also safer than importing ccefs’s whole root, but it provides weaker ongoing provenance.

## 6. Validated Action Plan (Report Only)

### Part A — Changes to make in ccefs first

* [ ] Re-establish ccefs in a real Git worktree; inspect tracked/untracked state and upstream remotes before applying the move map in [`FORK_REPORT.md:52-97`](FORK_REPORT.md#L52).
* [ ] Treat Clause’s root files and directories as reserved. Keep ccefs `README.md`, `LICENSE`, `CHANGELOG.md`, `package.json`, `requirements.txt`, `vercel.json`, scripts, projects, and skills beneath `docs/aiefs/`; never export an AIEFS root README/LICENSE/.gitignore over Clause.
* [ ] Move the AIEFS encyclopedia and its dependent sources to `docs/aiefs/`, preserving relative paths and systematically rewriting root-relative references, workflows, script roots, and hosted links.
* [ ] Align track placement with the live Clause tree: keep existing `docs/ccefs/00`–`23` and `n10` unchanged; reserve `docs/aiefs/` for AIEFS; put new ShareAI/OpenClaw/Hermes routes and Odin/bonus material under stable `docs/tracks/<track>/` paths, or agree on a dedicated new `docs/ccefs/curriculum/` subdirectory. Do not generate competing `00`–`24`/`n10` files at the existing CCEFS root.
* [ ] Publish a path-scoped subtree export for each agreed ccefs-owned directory; exclude root files, `.github/`, and all Clause-owned paths.
* [ ] Finish MkDocs static parity with root `mkdocs.yml` and MiniJinja-safe `overrides/`; use a single validated content/track index to derive navigation and `llms.txt`.
* [ ] Port only required validators and CDD index generation; retire HTML stitching after parity. Do not carry the old Vercel build chain as the Clause portal’s build system.
* [ ] Vendor or remove browser runtime network dependencies identified in Area 4; add mount/destroy lifecycle support for retained widgets.
* [ ] Provide locked and hash-verified offline Python/Node dependencies; test a no-network build and serve from Clause’s `.home`-configured environment.
* [ ] Run lesson/certification/manual audits, link and route checks, track-index validation, generated-output checks, and offline asset scans on the final ccefs export before sharing its refs.

### Part B — Changes to make in `M:\cx\os` (Clause)

* [ ] Preserve the current dirty worktree files; review/commit or otherwise resolve them separately before any integration. In particular, do not overwrite untracked `docs/ccefs/*-v2`/`*-v3`/`*-v5` files.
* [ ] Move the tracked `site/README.md` contract document into `docs/` (or another source-controlled documentation location) before using root `site/` as MkDocs output.
* [ ] Add root-anchored `.gitignore` rules for generated `/site/`, local `node_modules/`, Python virtualenvs, and test/linter caches. Keep the existing `.home/`, `.ground/`, and `.archive/` rules. Do not ignore source `docs/`.
* [ ] Update `bundle.nu`: make `--include-docs` semantics real and testable; exclude `docs/aiefs/`, `docs/tracks/`, and any new `docs/ccefs/curriculum/` subtree from the normal bundle; keep Clause `docs/ccefs/` specifications and `docs/adr/` eligible; add explicit opt-in only if a curriculum-inclusive archive is required.
* [ ] Add `cx docs:build` and `cx docs:serve` as Clause command-router entries. They should use the pinned Clause runtime, explicit local MkDocs environment, offline package mode, and deterministic output; do not install packages as an implicit boot side effect.
* [ ] Pin MkDocs/Material dependencies and pre-populate a verified uv wheel cache/wheelhouse under `.home`; pin and cache any retained pnpm assets in `.home`. Add Bun only if a demonstrated build requirement needs it.
* [ ] Decide ownership for `docs/ccefs/curriculum/`, `docs/tracks/`, and `docs/aiefs/` with the ccefs maintainers; document those path rules and use split subtree refs for ccefs-owned content.
* [ ] Add `ccefs` as a remote only after the correct repository/ref is confirmed; do not use a whole-root unrelated-history merge. Initialize the agreed subtree prefix(es), then keep future updates to explicit `git subtree pull` operations and reviewed PRs.
* [ ] Keep Clause root `README.md`, `LICENSE`, `CHANGELOG.md`, `.gitignore`, `.github/`, `scripts/`, `projects/`, and portal config Clause-owned. Do not add `merge=ours` as a substitute for this boundary.
* [ ] Test `cx bundle`, `cx docs:build`, and `cx docs:serve` in a genuinely network-blocked environment. Verify search, fonts, workers, WASM, and all retained page widgets work without external requests.
* [ ] Validate the final Clause merge in a clean worktree after the existing untracked state is resolved: path collision scan, no generated HTML tracked under `site/`, no ccefs root files overwriting Clause, CDD schema checks, link checks, and an upstream subtree update rehearsal.

## Top blockers and recommendations

1. **Do not import ccefs at repository root.** Clause already owns the exact AIEFS conflict points; integrate only path-scoped curriculum subtrees.
2. **Do not overwrite `docs/ccefs/`.** It already contains 25 tracked specifications and local untracked revisions. AIEFS belongs at `docs/aiefs/`; new course routes belong under `docs/tracks/` or a dedicated `docs/ccefs/curriculum/`.
3. **Fix the bundle gate before adding bulk docs.** The `--include-docs` flag is currently unused, and tracked Markdown is not excluded; add explicit curriculum-prefix exclusions.
4. **MkDocs cannot be assumed to run offline yet.** Python/Node runtimes are pinned and local install directories exist, but MkDocs, Material, and transitive caches are not configured or proven; the Clause wrappers confine home state but do not prove network denial.
5. **Resolve the `site/` contract.** `site/README.md` is tracked inside the directory that Clause documents as transient output; relocate it before using MkDocs.
6. **Use a subtree export/sync boundary, not `--allow-unrelated-histories` at root.** Keep root files out of ccefs exports and keep `.gitattributes` normalization-only rather than hiding conflicts with `merge=ours`.
