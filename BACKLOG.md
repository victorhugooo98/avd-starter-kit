# YourApp — BACKLOG

<!-- TODO(kit): replace YourApp throughout; delete the example rows once you have real ones. -->

## The model

This BACKLOG is the **durable ledger** — the long-tail record of every known task, bug, and
follow-up. It is NOT the worker's queue. The two are deliberately separated:

- **GitHub Issues = the worker queue.** A row becomes worker-actionable only when a human
  promotes it to an Issue (via `.github/ISSUE_TEMPLATE/claude-task.md`), writes the 3-line
  spec stub into the body, and applies `claude-ready` + one `P*` + one `tier:*` label. The
  autonomous worker only ever sees labeled Issues — never this file's rows directly.
- **BACKLOG = durable ledger + interactive-only register.** Rows the worker must NOT touch
  (cross-cutting work, new subsystems, persisted-state migrations, core pipelines, any `P0`,
  and anything voice-owned) live here and are worked only in interactive sessions. If an Issue
  body would need an "INTERACTIVE-ONLY" marker, it should never have been an Issue — keep it
  here.

**Row IDs use the `BL-N` prefix** (e.g. `BL-001`) to keep the ledger's number space separate
from GitHub Issue/PR numbers (`#N`). Allocate the next free number; first-to-land keeps it.

**Labels** (mirror the GitHub label scheme):
`claude-ready` · `claude-implementing` · `claude-blocked` ·
`tier:trivial` | `tier:standard` | `tier:cross-cutting` ·
`P0` | `P1` | `P2` | `P3` · `domain:*`

**Truth-up rule.** Update a row's Status + Updated date + Notes in the SAME commit as the
resolving change. Before any release, scan for `Not Started` rows whose fix maps to touched
files and flip them.

---

## Top of Stack

The 3–6 rows most likely to be worked next, in priority order. This is a curated view — the
full ledger below is the source of truth for row state.

1. **BL-002** — <one-line summary> — `P1` `tier:standard`
2. **BL-003** — <one-line summary> — `P2` `tier:trivial`

<!-- TODO(kit): keep this list short and hand-curated; it mirrors ledger rows by ID. -->

---

## Full ledger

| ID | Title | Priority | Tier | Domain | Status | Updated | Notes |
|----|-------|----------|------|--------|--------|---------|-------|
| BL-001 | Example: extract the AVD starter kit into this repo | P3 | tier:trivial | domain:docs | Done | YYYY-MM-DD | Seed row showing the shape. Problem/Approach/Verification captured in the resolving commit. |
| BL-002 | Example: `<function>` computes the wrong value when `<edge case>` | P1 | tier:standard | domain:core | Not Started | YYYY-MM-DD | Fix shape: add a guard in `<file>`; unit-test the edge case. Worker-safe (single module). |
| BL-003 | Example: persisted-state migration for the new `<field>` | P2 | tier:cross-cutting | domain:state | Not Started | YYYY-MM-DD | INTERACTIVE-ONLY — migration; do not file as a worker Issue. |

<!-- TODO(kit): replace the three example rows with real work. Keep the column set stable so
     grep-based truth-up scans (e.g. `grep -n "Not Started" BACKLOG.md`) stay reliable. -->
