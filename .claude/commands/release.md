Execute the full release checklist for YourApp: $ARGUMENTS

The argument should be the new version number (e.g. `1.4.0`) and optionally a short release title (e.g. `1.4.0 "Export Update"`).

This is the reusable skeleton of a release: **bump the version everywhere it lives, write the changelog once and mirror it, mark the shipped work Done, then publish.** Adapt the file paths and the publish step to your project.

## Before starting

Confirm:
- All features for this release are implemented and tested
- `/review-checklist` has been run and passed (lint + tsc + tests)
- The user has provided the version number in $ARGUMENTS

**Batch-Read the bump targets first.** The Edit/Write tools reject any path not Read this conversation, and the bump touches several files — a naive release burns a Read→retry round-trip per file. In ONE parallel call at release start, `Read` every file you will edit:
- `src/version.ts` (or wherever `APP_VERSION` lives)
- `package.json`
- `CHANGELOG.md` (or your in-app changelog data file)
- `README.md`
- `docs/BACKLOG.md`
- any publish/marketing page you maintain

<!-- TODO(kit): list your project's actual version-bump file set here. -->

Parse the version number from $ARGUMENTS. If no version is provided, ask the user for it before continuing.

---

## Step 1 — Bump the version constant

Change `APP_VERSION` (in `src/version.ts` or equivalent) to the new version string.

## Step 2 — Update `package.json`

Change `"version"` to match the new version string exactly.

## Step 3 — Write the changelog entry

**REQUIRED — style gate.** If your project has a voice/style doc for player- or user-facing copy, your FIRST tool calls in this step MUST be to `Read` it (and any matching tier template). Referencing the path is not enough — open the file. Drafting from training defaults silently regresses the artifact. <!-- TODO(kit): point this at your style doc, or delete this gate if you have none. -->

**Mechanic-verify gate.** Before authoring any bullet that names how a feature behaves, grep the source to confirm the claim is true today. Common drift sources:
- "X requires you to be in state Y" → grep the guard in the relevant module.
- "X costs Y" → grep the cost definition AND any wrapper-level deduction.
- "X is gated by Z" → grep the requirement check.
- "X persists across [reset]" → grep the reset logic.
- "X works in the background" → grep the background/offline path.
- The release-notes title MUST mirror the canonical title in the changelog for the same version — don't carry a working title forward.

Add a new entry at the **TOP** of the changelog. Keep bullets tight (a per-bullet word cap and plain language beat an engineering monologue). Group as Highlights (4-5 max) / Added / Changed / Fixed.

Ask the user what to put in each section. Fill them in based on the user's input.

## Step 4 — Mirror to the human-readable changelog

If you keep a separate `CHANGELOG.md`, **mirror the entry from Step 3 verbatim** — same headlines, same bullets, same word counts. No second drafting pass.

```markdown
## vX.Y.Z — Title (YYYY-MM-DD)

### Added
- ...

### Changed
- ...

### Fixed
- ...
```

## Step 5 — Update `docs/BACKLOG.md`

Ask the user: "Which BACKLOG.md tasks should be marked Done for this release?" Then update those rows.

### Release-row template (keep it tight, target ≤ 800 chars)

Each release ships its own roll-up row. The goal is "what shipped + verdict + commit ref", not a re-derivation of the bundle's reasoning. The bundle's per-finding rows (the adversarial follow-ups) carry the detail.

**Template:**
```
| {N} | v{X.Y.Z} — {Title} (closes {row list}) | Done | {Priority} | {today} | {today} | **✅ Shipped v{X.Y.Z}.** {1-sentence theme}. **Closes {M} rows**: {row id + 1-line shape} × M. {Optional "Deferred:" line.} **Adversarial review**: {verdict}. {test count} tests pass, tsc clean, lint {N} warnings. |
```

**What to cut:** file-changed paths (the commit body has them), the row's original audit pre-text, the adversarial review's per-finding rationale (link the finding rows instead), the commit body.

**What to keep:** verdict + commit ref, row IDs closed, the 1-sentence adversarial summary, final tests/tsc/lint state.

## Step 6 — Update `README.md`

Update the version reference and any counts/stats that drift.

## Step 7 — Publish / release notes

<!-- TODO(kit): replace this step with your actual distribution channel (npm publish, GitHub Release, App Store, container registry, internal deploy, etc.). The reusable shape is below. -->

1. **Classify scope** (patch / minor / major) and write it explicitly, with a 1-sentence justification. Default to the tightest tier that fits.
2. **Draft release notes** into your channel's format, holding the tier's paragraph/bullet/word caps. Read the banned-patterns list in your style doc first (common traps: engineering interior monologue, architecture explanations on patches, measurement specifics, internal data-structure mechanics).
3. **Skim test + cut test** before declaring done:
   - Skim test: in 5 seconds of skimming, can a user tell what changed?
   - Cut test: remove every "why I built this" / "how it works internally" sentence — is the result still complete?
   If either fails, drop a tier or trim. Do not raise the cap.
4. **Build + publish** per your channel's process.

---

## After all steps complete

Summarize what was updated:
```
✅ src/version.ts             → X.Y.Z
✅ package.json               → X.Y.Z
✅ CHANGELOG (in-app)         → new entry at top
✅ CHANGELOG.md               → new section at top
✅ docs/BACKLOG.md            → tasks marked Done
✅ README.md                  → version + counts updated
✅ release notes              → drafted (scope: <tier>)
```

Remind the user to:
- Commit with a conventional message: `feat: vX.Y.Z — <title>` — subject ≤ 100 chars; type must be one of `feat | fix | docs | style | refactor | perf | test | build | ci | chore | revert`. `chore(release): vX.Y.Z — <title>` is the conventional pattern for release-bundle commits.
- For multi-paragraph commit bodies (typical for releases): write the message to a scratch file OUTSIDE the repo first, hard-wrap every line ≤ 100 chars, then `git commit -F <file>`. This avoids commitlint `body-max-line-length` errors and the `footer-leading-blank` warning. Keep issue references (`#NNN`) OUT of body bullets — the changelog parser grabs them as an issue-references section and trips the warning; use "row N" wording in bullets, or move the `#NNN` to a prose paragraph. The subject line is fine to keep `#NNN`. Verify line lengths before committing with `awk '{print length}' <file> | sort -rn | head -1`.
- Never pipe `git commit` through `tail` / `head` / length filters — the pipe filter's exit code masks a failed pre-commit hook. Redirect to a log file instead, then confirm via `git log --oneline | head -3` after.
- Publish the release notes and refresh any distribution page that needs it.

> **Note on pre-commit time:** if your version/changelog/type files are widely imported, the pre-commit hook may run the full test suite (not a changed-file subset). Give release commits a generous timeout and confirm the commit landed with `git log --oneline -1` afterward.
