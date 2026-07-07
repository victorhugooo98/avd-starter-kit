# Feedback: INTERACTIVE-ONLY work is a BACKLOG row, never a claude-ready GitHub Issue

**Rule:** When a session surfaces follow-up work that requires an interactive session — shared-pipeline changes, `.github/workflows/*.yml` or other agent-control edits, state/schema migrations, cross-cutting tier, P0, new mechanics, or anything you'd be tempted to mark "INTERACTIVE-ONLY" — file it as a `Not Started` row in `BACKLOG.md`. Do NOT create a GitHub Issue for it, and NEVER apply `claude-ready`. GitHub Issues are the autonomous worker's queue; an Issue whose own body forbids autonomous work is mis-routed by definition.

**Why:** Issues that carried "INTERACTIVE-ONLY — do NOT add `claude-ready`" in their Approach AND the `claude-ready` label sat invisible to interactive sessions (which pull from the BACKLOG Top of Stack, not from Issues) for days. When a Routine run finally picked them up, that run was burned just skipping and relabeling each to `claude-blocked`, and the human had to route them back to BACKLOG manually. The worker's skip-and-relabel behavior is a safety net, not a routing mechanism — every trip through it wastes one run from the shared daily quota.

**How to apply:**

- Filing decision for every follow-up: *could the worker take this end-to-end under its constraints (P1–P3, `tier:trivial`/`tier:standard`, no shared pipeline, no workflow YAML, no migrations, no new mechanics)?* YES → GitHub Issue (via your triage / promote routine, which deliberately omits `claude-ready` for human gating). NO → `BACKLOG.md` row.
- Catch the tell: if you find yourself typing "INTERACTIVE-ONLY" into an Issue body, stop — that sentence IS the routing verdict. Put the content in a BACKLOG row instead.
- When an interactive session later lands such a row, close any stray companion Issue with a comment linking the commit.
