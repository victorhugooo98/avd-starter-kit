# CLAUDE.md — YourApp Development Guide

<!-- TODO(kit): this is a SKELETON. Fill each placeholder, then grow the Common Gotchas
     section organically via /learn. Replace YourApp / your-app / YOUR_ORG throughout. -->

## Project Overview

**YourApp** — <!-- TODO(kit): one-paragraph description: what the product is, its major
subsystems, and where the current version lives (e.g. `src/constants/version.ts`). -->

## Tech Stack

<!-- TODO(kit): list your actual stack. Placeholder assumes a TypeScript + Node project. -->

- **Language:** TypeScript 5 (strict)
- **Build:** Vite 5 *(adjust for your stack)*
- **Tests:** Vitest *(adjust for your stack)*
- **Lint / hooks:** ESLint, commitlint, Husky *(adjust for your stack)*

## Quick Commands

```bash
npm install          # deps + Husky hooks (the prepare script runs husky)
npm run dev          # dev server
npm run build        # type check + build
npm test             # full test suite
npm run lint         # eslint
```

<!-- TODO(kit): replace with your project's real scripts from package.json. -->

## Development Methodology (AVD)

This project follows **Adaptive Verified Development** — spec-first, adversarially reviewed,
with a Learning Loop that compounds project knowledge across sessions. The full methodology
(the seven design decisions, the P0–P3 adversarial tiers, coverage thresholds, the team
model, and the slash-command tables) lives in [AVD.md](AVD.md). Read it once; the short
version is: every change starts with a 3-line spec stub, ceremony scales with change tier
(below), and `/adversarial-review` runs **before commit**, not before release.

### The spec stub (mandatory for ALL tiers)

```
## Problem      — what's wrong, missing, or the user-visible gap
## Approach     — how the diff fixes it (this is the contract; do not exceed it)
## Verification — how we'll know it worked (must be falsifiable)
```

The **Approach** is binding. If the work forces a scope expansion, HALT and ask — do not
silently widen it.

### Tier the work, then match ceremony

| Tier | Trigger condition | Ceremony (spec stub implied at every tier) |
|------|-------------------|--------------------------------------------|
| **Trivial** | < 50 LOC · no new abstraction/data/migration | spec stub → `/adversarial-review` → commit |
| **Standard** | one module or one component · no cross-cutting | + `/context` and `/review-checklist` as needed |
| **Cross-cutting** | new subsystem · migration · new core-pipeline source · spans 3+ modules | full pipeline; `/team` if it spans 3+ layers; interactive only |

### Coverage thresholds (logic layer, e.g. `src/utils/**`)

Statements 80% · Branches 75% · Functions 75% · Lines 80%.
<!-- TODO(kit): point at your logic layer; set to ~2 points below your current baseline. -->

## Autonomous worker

This repo can run an autonomous worker (a scheduled routine or a `claude-code-action`
workflow) that picks GitHub Issues labeled `claude-ready`, implements them on a
`claude/issue-<N>` branch, and opens a PR for human review. Its contract lives at
[`.claude/routines/autonomous-backlog.md`](.claude/routines/autonomous-backlog.md) and the
operating cadence at [PROACTIVE_WORKFLOW.md](PROACTIVE_WORKFLOW.md). The worker only takes
`tier:trivial`/`tier:standard` + `P1`/`P2`/`P3` Issues; cross-cutting, `P0`, migrations, and
new subsystems stay in interactive sessions and are tracked in [BACKLOG.md](BACKLOG.md),
never filed as a worker Issue.

<!-- TODO(kit): delete this section if you are not running an autonomous worker. -->

## Common Gotchas

Project-specific failure modes, grown one entry at a time by `/learn` after fix-heavy
sessions. Keep each entry concrete, verb-first, and paired with its failure mode (the WHY is
what makes it stick). Retire stale entries every ~10 releases (see AVD.md → Gotcha
retirement). The three below are generic exemplars — replace them with your own as they
surface.

1. **After renaming or removing an ID string, grep the raw string everywhere the type system
   can't see it** — config maps, serialized data, tests, docs. A rename that compiles can
   still leave dangling string references that only fail at runtime.
2. **A new state field has no effect until something WRITES it — grep the write site, not
   just the reads.** A field consumed by many readers but only ever set by its default
   initializer is dead: any gate keyed off it fires as a constant.
3. **When adding a field to an interface, update every inline test mock — not just the shared
   factory.** A stale mock produces a false-green test that crashes when the new field is
   read from real state.

<!-- TODO(kit): grow this list via /learn. Do not pre-populate with guesses; every entry
     should cite a real incident (commit / test / bug report). -->

## Version Bump Checklist (REQUIRED at every RELEASE)

> Scope: this is a **release-bundle** action, not per-feature/per-PR. The autonomous worker
> does **not** bump — the interactive session folds merged worker PRs into the next release
> and bumps then. A missing bump on a `claude/issue-*` PR is expected, not a review finding.

<!-- TODO(kit): list the exact files that carry your version string. Common set below. -->

1. **Version constant** (e.g. `src/constants/version.ts`) — increment (patch = fixes,
   minor = features).
2. **`package.json`** — match the version.
3. **Changelog** — add an entry at the TOP.
4. **`README.md`** — update if it references the version.
5. **Persisted-state migration version** (if you added persisted state) — separate from the
   app version above; the worker DOES bump this one when it adds persisted fields.

Before referencing any version string, run `git log --oneline | head -3` — the version
constant reflects the LAST released version, not the next.

## Where to look

- [AVD.md](AVD.md) — the full methodology
- [CONTRIBUTING.md](CONTRIBUTING.md) — how work flows in and out
- [BACKLOG.md](BACKLOG.md) — durable ledger + interactive-only register
- [PROACTIVE_WORKFLOW.md](PROACTIVE_WORKFLOW.md) — autonomous-worker operating cadence
- `.claude/commands/` — slash-command definitions *(adjust for your harness)*
