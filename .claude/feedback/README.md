# Working Preferences & Project Context (repo-shared)

This directory holds **durable behavioral rules** that govern how Claude (interactive or autonomous) works on YourApp. They typically start life as per-developer local memory (per-machine, invisible to CI) and get ported into the repo so scheduled Routines, GitHub-Actions agents, and any teammate's local Claude session inherit the same discipline.

**Treat this as authoritative.** When a rule here conflicts with general Claude defaults, the rule here wins.

**Read these before any non-trivial work.** They are a continuation of `CLAUDE.md`, not optional background.

Maintenance: rules evolve via PR. When a `/learn` (or equivalent retrospective) pass surfaces a new behavioral rule, propose a new file or strengthen an existing one **in the same PR that introduces the change** — the rule and the code that motivated it land together.

## The evidence rule (anti-collapse hygiene)

Every rule file MUST cite a specific, human-anchored incident in its **Why:** line — a commit SHA, a version/release name, a gotcha number, a user quote, a failed test, or an external report. Pure-reasoning rules with no concrete incident behind them are forbidden: they are how a memory store drifts into self-reinforcing noise. If you cannot name the incident that motivated a rule, it is not yet a rule.

---

## Feedback rules (durable work-style guidance)

These are corrections + confirmations the team has accumulated over many sessions. Read them before touching any non-trivial logic.

<!-- TODO(kit): list your project's rule files here as you add them. The four shipped with this kit: -->
- [feedback_adversarial_review_discipline.md](feedback_adversarial_review_discipline.md) — Run an independent adversarial review before committing logic-heavy work; verify wiring; log every finding (no curation).
- [feedback_self_verification_rigor.md](feedback_self_verification_rigor.md) — Verify along the USER's failure path, not the path you just built; re-run the original repro after a fix.
- [feedback_audit_completeness.md](feedback_audit_completeness.md) — Cross-cutting cleanup must enumerate every subdirectory and every operator/render form before declaring done.
- [feedback_interactive_only_filing.md](feedback_interactive_only_filing.md) — Interactive-only work is a BACKLOG row, never a `claude-ready` GitHub Issue (Issues are the worker's queue).

---

## How CI / Routine agents use this directory

1. **First file read every run**: `CLAUDE.md` (this directory's parent's parent — repo root).
2. **Second**: all `.claude/feedback/*.md` files (this directory). Treat them as a continuation of CLAUDE.md.
3. **Then**: the task spec stub (from the GitHub Issue body for the autonomous Routine; from the user message for interactive sessions).

The autonomous Routine prompt at `.claude/routines/autonomous-backlog.md` codifies step 1 + step 2 as a mandatory preamble before any code change.
