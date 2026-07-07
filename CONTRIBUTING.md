# Contributing to YourApp

YourApp is built with **AVD (Adaptive Verified Development)** — a spec-driven,
adversarially-reviewed methodology run by one maintainer with AI assistance. This file is
the short version; the full contract lives in [CLAUDE.md](CLAUDE.md) and the methodology in
[AVD.md](AVD.md).

<!-- TODO(kit): replace YourApp / YOUR_ORG / your-app throughout. -->

## How work flows

Two execution modes, one methodology. **There is no `develop` branch and no Git-Flow.**

- **Interactive sessions** commit directly to `main`, after a mandatory pre-commit
  adversarial review.
- **The autonomous worker** picks GitHub Issues labeled `claude-ready`, implements them on
  a `claude/issue-<N>` branch, and opens a PR that a human reviews and merges. See
  [`.claude/routines/autonomous-backlog.md`](.claude/routines/autonomous-backlog.md).

**Routing.** Isolated, low-risk, well-specified fixes go to the worker as a `claude-ready`
Issue. Cross-cutting work, new subsystems, persisted-state migrations, core pipelines, and
any `P0` stay in an interactive session and are tracked in [BACKLOG.md](BACKLOG.md) — never
filed as a worker Issue.

## Before any change: the spec stub

Every change, at every tier, starts with a 3-line spec stub:

```
## Problem      — what's wrong, missing, or the user-visible gap
## Approach     — how the diff fixes it (this is the contract; do not exceed it)
## Verification — how we'll know it worked (must be falsifiable)
```

The **Approach** is binding: if the work forces a scope expansion, halt and ask rather than
silently widening it. For a worker Issue, the human writes the stub into the Issue body (the
[`claude-task`](.github/ISSUE_TEMPLATE/claude-task.md) template enforces it).

## Tier the work, then match ceremony

| Tier | Trigger | Ceremony |
|------|---------|----------|
| **Trivial** | < 50 LOC · no new abstraction/data/migration | spec stub → adversarial review → commit |
| **Standard** | one module or one component | + `/context` and `/review-checklist` as needed |
| **Cross-cutting** | new subsystem · migration · new core-pipeline source · 3+ modules | full pipeline; interactive only |

## Adversarial review is mandatory pre-commit

Logic changes get a fresh-context `/adversarial-review` — a **separate agent** that re-reads
the diff from scratch and tries to refute it, not confirm it — **before** the commit, not
before release. Findings are tagged P0–P3; any P0 blocks, and two or more P1 block.

## Local gates (Husky)

Hooks install automatically with `npm install` (the `prepare` script runs `husky`):

- **pre-commit** — `npm run lint` → `tsc --noEmit` → `vitest run --changed`
- **pre-push** — `npm test` (the full suite)
- **commit-msg** — `commitlint`

*(Adjust these to your stack.)* Coverage thresholds apply to your logic layer (e.g.
`src/utils/**`): **80%** statements, **75%** branches, **75%** functions, **80%** lines.

## Commit messages (Conventional Commits)

```
<type>(<scope>): <subject>
```

- **Allowed types:** `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `chore`,
  `revert`, `wip`. (No `ci`, no `build`, no hyphenated types.)
- **Header ≤ 100 chars.** Body and footer lines ≤ 100 chars each.
- Keep issue refs (`#123`) out of body bullets — put them in a prose paragraph or use
  "row N" wording (a commitlint footer-parser quirk).

Examples:

```
feat(parser): support trailing commas
fix(cache): evict stale entries on write
chore(deps): bump vitest to 1.6.0
```

## Local development

```bash
npm install          # deps + Husky hooks
npm run dev          # dev server
npm run build        # type check + build
npm test             # full test suite
npm run lint         # eslint
```

<!-- TODO(kit): replace with your project's real scripts and stack description. -->

## Where to look

- [CLAUDE.md](CLAUDE.md) — the development contract (architecture, gotchas, conventions)
- [AVD.md](AVD.md) — the methodology in full
- `.claude/SKILLS.md` — the slash-command index *(create for your harness)*
