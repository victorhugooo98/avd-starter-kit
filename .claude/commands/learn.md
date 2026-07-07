Learn from mistakes made during this implementation session and teach the project guide to prevent recurrence: $ARGUMENTS

$ARGUMENTS should be the feature name that was just implemented (passed from `/post-implement`).
Example: `/learn user-export` or `/learn auth-rework`

This skill is designed to be called automatically by `/post-implement` after the commit phase, but can also be invoked manually after any session with fix cycles.

> This command writes CODE patterns to your **project guide** — the repo-root instruction file your agent reads every session (commonly `CLAUDE.md`). Substitute your own filename throughout.

---

## Overview

Implementation sessions generate valuable signal: every fix cycle (lint failure, type error, test failure, adversarial BLOCK) reveals a pattern that was gotten wrong. Most of these are one-off typos, but some are **systemic patterns** that will recur in future sessions. This skill extracts the systemic ones and writes them into the project guide so they become permanent guardrails.

**You are autonomous. Complete the full pipeline without asking for confirmation.**

---

## Step 1 — Harvest fix signals from this session

Scan the conversation history for evidence of mistakes that required fixing. Look for these signals:

### 1a. Direct fix evidence
- Lint errors that were fixed (ESLint output → code change)
- Type errors from `npx tsc --noEmit` that were fixed
- Test failures from `npm run test` that were fixed
- Adversarial review BLOCKs and the issues that caused them
- Integration pass issues (dead code, missing wiring, shape mismatches)
- Any instance where code was written, then corrected in the same session

### 1b. Classify each fix

For each fix found, classify it:

| Classification | Description | Action |
|---------------|-------------|--------|
| **TYPO** | Simple misspelling, wrong variable name, copy-paste error | SKIP — not worth a gotcha |
| **ONE-OFF** | Bug specific to this feature's unique logic | SKIP — won't recur |
| **PATTERN** | Mistake that any future implementation could repeat | CANDIDATE for the project guide |
| **KNOWN** | Already covered by an existing Common Gotcha | SKIP — already taught |

Only **PATTERN** classifications proceed to Step 2.

### 1c. Pattern detection heuristics

A fix is a **PATTERN** (not a one-off) if ANY of these are true:
- The same type of mistake was made in 2+ places in this session
- The mistake involves a project convention that isn't obvious from the code alone
- The mistake involves a subtle API difference (e.g., field name A vs field name B)
- The fix required knowledge of how systems interact (cross-cutting concern)
- The mistake is in a category already represented in Common Gotchas (a new instance of a known mistake class)
- The mistake involves forgetting to update a secondary location after changing a primary one (wiring gap)
- A teammate made the same category of mistake that another teammate or the lead made

---

## Step 2 — Deduplicate against existing gotchas

Read the current `## Common Gotchas` section in the project guide (at the repo root).

For each PATTERN candidate from Step 1:
1. Check if an existing gotcha already covers it (even partially)
2. If **fully covered** → SKIP, mark as KNOWN
3. If **partially covered** → flag for STRENGTHENING (amend the existing gotcha with the new specificity)
4. If **not covered** → flag for NEW ENTRY

Also read `.claude/lessons/log.md` if it exists — check if this pattern was already captured in a previous session but never promoted to the project guide.

Also check any design/reference docs (`docs/`) — if the pattern is a design-level learning (e.g., "this system interacts with X in a way we didn't expect"), it may belong in a reference doc's Known Edge Cases or Constraints section rather than as a project-guide gotcha. Design intent → reference doc; implementation footgun → project-guide gotcha.

**Recurrence count protocol**: For each PATTERN candidate, grep the log for its title or description keywords. Count how many prior sessions contain the same pattern.
- **1 prior session**: CANDIDATE — evaluate normally.
- **2+ prior sessions without a gotcha entry**: **HIGH PRIORITY — promote now, regardless of this session's classification**. A pattern that has escaped the filter twice is evidence the filter is failing, not that the pattern is minor. Do not re-classify as KNOWN or ONE-OFF; write the gotcha.

The recurrence threshold is the strongest promotion signal available — it overrides the normal classification rules.

---

## Step 3 — Draft lessons

For each new or strengthened gotcha, draft the entry:

### Format for new entries:
```
N. **[Short title]**: [Concrete instruction — what to do or not do]. [Why — the failure mode if ignored].
```

### Rules for good gotchas:
- **Concrete, not vague**: "Use `getById()` not `RECORD[id]`" beats "Be careful with lookups"
- **Action-oriented**: Start with a verb (Use, Always, Never, Check, Include)
- **Include the WHY**: The failure mode makes it stick — "because X won't include Y" or "because the background path skips this"
- **Reference specific files/functions** when the gotcha is about a specific integration point
- **One gotcha per distinct pattern** — don't merge unrelated lessons into one bullet

### Rules for strengthening existing entries:
- Add specificity without changing the core instruction
- Append a new failure mode if the existing one doesn't cover this case
- Keep the entry concise — if it's getting long, split into two gotchas

---

## Step 4 — Write to the project guide

Edit the `## Common Gotchas` section in the project guide:

- **New entries**: Append after the last numbered item, continuing the numbering
- **Strengthened entries**: Edit the existing numbered item in-place
- **Do NOT reorder or renumber existing entries** — other skills and docs reference them by number

After editing, verify the section still reads cleanly — no duplicate numbers, no broken formatting.

---

## Step 5 — Log to lessons file

Append to `.claude/lessons/log.md` (create if it doesn't exist). This is the audit trail — it captures ALL patterns found, including ones that were already in the project guide.

### Log format:
```markdown
## [DATE] — [feature-name]

### Patterns found: N | New gotchas: N | Strengthened: N | Already known: N

#### New gotchas added:
- **Gotcha #N — [title]**: [one-line summary of the mistake and fix]

#### Strengthened gotchas:
- **Gotcha #N — [title]**: [what was added]

#### Already known (no action):
- **Gotcha #N — [title]**: [the existing gotcha that covered it]

#### Skipped (one-offs / typos):
- [brief description of each skipped fix and why it was classified as non-pattern]
```

---

## Step 6 — Cross-check other teaching surfaces

After updating the project guide, check if the new patterns should ALSO be reflected in:

1. **Adversarial review checklist** (`.claude/commands/adversarial-review.md`) — if the pattern is something the adversarial review should specifically check for, suggest adding a checkbox item to Step 4's checklist. **Do not edit** — just note the suggestion.

2. **Skill-specific commands** (e.g., `/add-*` content commands) — if the pattern is about a specific content type, suggest adding a warning to that skill's `.md`. **Do not edit** — just note the suggestion.

3. **Development docs** (`docs/*.md`) — if the pattern reveals a gap in a guide, note which guide should be updated. **Do not edit** — just note the suggestion.

These suggestions go into the session report (Step 7) for the user to act on if they choose.

**Also append each suggestion as a bullet to `docs/BACKLOG.md`'s `## To add to backlog` section** (a holding area for ideas the user will triage into the main table). One bullet per suggestion. Format:

```
  - [<surface path>] <one-line suggestion> (source: <this session's name>)
```

Rules for the BACKLOG append:
- Surface path goes in `[brackets]` so the user can scan by area at a glance.
- One-line suggestion only — full reasoning lives in the lessons log (Step 5).
- Always include the source session marker so the user can find context if a suggestion is unclear later.
- If `## To add to backlog` doesn't exist yet, create it near the bottom of the backlog file.
- Do NOT add suggestions that have NO surface (e.g., "be more careful about X" — that's a gotcha or feedback entry, not a backlog item).
- Do NOT auto-promote these bullets to numbered BACKLOG rows — the `## To add to backlog` section is a deliberate raw-input buffer between `/learn` and the structured backlog.

This step turns the previously-passive "suggestions for other surfaces" reporting into a durable triage queue, so suggestions don't get lost when the session ends.

---

## Step 7 — Report

Output this format:

```
LEARN: [feature-name]
================================
Fixes harvested:     N total
  Typos:             N (skipped)
  One-offs:          N (skipped)
  Patterns:          N
  Already known:     N

Project-guide changes:
  New gotchas:       N added (#X, #Y, ...)
  Strengthened:      N amended (#X, ...)

Suggestions for other surfaces:
  - [surface]: [suggestion]
  - ...

Lessons log:         .claude/lessons/log.md (updated)
```

If **zero patterns** were found (clean session with no systemic mistakes), report:

```
LEARN: [feature-name]
================================
Clean session — no systemic patterns detected.
N fixes were all typos/one-offs.
No changes to the project guide.
Logged to .claude/lessons/log.md for the record.
```

---

## Design principles

1. **High bar for gotchas**: The project guide is read every session. Every entry must earn its place. A gotcha that fires once in 50 sessions is noise. A gotcha that would fire once in 5 sessions is signal.

2. **Compound over time**: Each session adds 0-3 gotchas. Over weeks, this builds a comprehensive map of project-specific pitfalls that no single developer could maintain manually.

3. **Never remove, only strengthen**: If a gotcha seems wrong, it was probably right when written. Strengthen it with caveats rather than deleting it. Only the user should delete gotchas.

4. **The log is the memory**: `.claude/lessons/log.md` lets future `/learn` invocations see recurrence. A pattern logged twice but not yet in the project guide gets auto-promoted on the third occurrence.

5. **Teach the specific, not the general**: "Always run tests" is useless. "After changing the core pipeline, verify the precedence chain in tests" is actionable.
