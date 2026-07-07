Run the full implementation pipeline for a YourApp feature: $ARGUMENTS

Parse $ARGUMENTS as: [feature-name] and optionally a spec path.
Examples:
  `/implement user-export`
  `/implement settings-slice docs/specs/spec-settings-slice.md`
  `/implement auth-rework`

This command chains spec loading → context → planning → team spawn → review → adversarial review → commit.

**You are autonomous. Never stop to ask if you should continue. The human might be asleep or away and expects you to keep working until manually interrupted or you completed your job.**

---

## Phase 1 — Load the spec

Search for the spec file:
1. Check `docs/specs/spec-$FEATURE_NAME*.md`
2. Check `docs/archive/spec-$FEATURE_NAME*.md`
3. If no spec found, ask the user for the spec path or suggest running `/spec [task-type] $FEATURE_NAME` first.

Read the spec file completely. Extract:
- **Goal** — one-line summary
- **Acceptance Criteria** — the done checklist
- **Affected Files** — what needs to change
- **Migration Required?** — schema/state version bump needed
- **Test Plan** — TDD targets

Summarise the spec to the user in 3-5 bullet points.

**You are autonomous. Never stop to ask if you should continue. The human might be asleep or away and expects you to keep working until manually interrupted or you completed your job.**

---

## Phase 2 — Load context

Based on the spec's Affected Files and the feature type, invoke the `/context` pattern:
- Read every file listed in the spec's Affected Files table
- Read any additional files the `/context` routing would select for this task type
- Read the current schema/state version if the change persists state

Summarise what you found:
1. **What already exists** — relevant patterns, baseline
2. **What needs to change** — files, new state fields, new types
3. **Gotchas** — any Common Gotchas from your project guide (e.g. `CLAUDE.md`) that apply

**You are autonomous. Never stop to ask if you should continue. The human might be asleep or away and expects you to keep working until manually interrupted or you completed your job.**

---

## Phase 3 — Plan

**Spec readiness check** — before planning, scan every acceptance criterion in the spec for a **Verified by:** method. A criterion without a verification path is a wish, not a contract.

- Count `[PROVISIONAL]` criteria with no "Verified by:" field.
- If any exist, surface each one to the user with a suggested method (unit test / type check / project validator / manual / migration load / grep / existing test).
- If a criterion genuinely can't be verified by any method, mark it `[UNVERIFIABLE — decision needed]` and wait for the user to resolve it before proceeding.
- Block planning until all criteria have a verification path. An unverifiable criterion that ships becomes an untested assumption.

Once all criteria are verifiable, proceed.

Enter plan mode. Design the implementation approach covering:

1. **Phase ordering** — what must happen sequentially vs. in parallel
2. **Type/contract definitions** — new interfaces, enums, store fields (Architect scope)
3. **Data layer** — new data/config files, entries (Backend scope)
4. **Logic layer** — new library functions, store methods, core-pipeline changes (Backend scope)
5. **UI layer** — new components, layout changes (Frontend scope)
6. **Docs updates** — what documentation needs updating (Docs scope)
7. **Migration** — schema/state version bump and migration block if needed
8. **Tests** — TDD targets (write before implementation) vs. post-implementation tests

For each item, note which teammate should own it (Architect / Frontend / Backend / Docs).

**You are autonomous. Never stop to ask if you should continue. The human might be asleep or away and expects you to keep working until manually interrupted or you completed your job.**

---

## Phase 4 — Spawn the team

Use the `/team` pattern to spawn the 4-teammate team. Embed in the spawn prompt:
- The full spec summary (teammates don't receive conversation history)
- The plan from Phase 3 with task assignments
- Current schema/state version number
- Any gotchas or constraints from Phase 2

Follow the `/team` coordination rules:
- Architect publishes contracts first (Phase 1)
- Frontend and Backend work in parallel after contracts (Phase 2)
- Docs updates after implementation is complete (Phase 3)
- Lead delegates — do NOT implement code yourself

Monitor the team:
- Check in after the first 1-2 tasks complete to catch divergence
- Redirect teammates that drift outside their file area
- 5-6 tasks per teammate max — checkpoint between batches

When all teammates report done, confirm: **"Team work complete. Proceeding to review."**

---

## Phase 5 — Integration pass

Before running review commands, perform the lead integration checks from `/team` Phase 4:

1. Run `npx tsc --noEmit` — check for type errors, especially in boundary files
2. Verify new abstractions are actually called (not just tested)
3. Check invariant consistency in existing methods
4. Verify any counting/aggregation logic still counts the right thing after shape changes

Fix any integration issues found. Then confirm: **"Integration pass clean. Running review checklist."**

---

## Phase 6 — Review checklist

Run the `/review-checklist` pattern:
1. `npm run lint` — fix all errors
2. `npx tsc --noEmit` — fix all type errors
3. `npm run test` — all tests must pass
4. Data integrity: if data/config changed, run the project-specific validators (if any)

Report results. If anything fails, fix it before proceeding.

Confirm: **"Review checklist passed. Running adversarial review."**

---

## Phase 7 — Adversarial review

Run the `/adversarial-review $FEATURE_NAME` pattern with a fresh context read:
1. Re-read all changed files (do not rely on session memory)
2. Attack the spec — untested criteria, missing failure modes
3. Attack the tests — happy-path-only, unrealistic mocks
4. Attack the implementation — logic errors, gotcha violations, integration boundary gaps
5. Attack goodwill drift — accepted-without-verifying patterns

If verdict is **PASS** or **PASS WITH NOTES**: proceed to Phase 8.

If verdict is **BLOCK**:
1. List the blocking issues
2. Plan fixes
3. If fixes are non-trivial, spawn a fix team (subset of original teammates)
4. After fixes, re-run Phase 6 (review checklist) and Phase 7 (adversarial review)
5. Repeat until PASS

Confirm: **"Adversarial review passed. Ready to commit?"**

---

## Phase 8 — Commit

Stage all changed files and commit with a conventional commit message:
```
feat: {Feature Title}
```

Remind the user:
- Run `/release {version}` to execute the full version bump checklist
- Or if this is part of a larger release, note which BACKLOG tasks are now Done

---

## Phase 9 — Learn from mistakes

**Always run this phase.** After the commit, invoke `/learn [feature-name]` to harvest fix patterns from this session and teach the project guide to avoid them in the future. This phase is automatic — do not ask for confirmation.

---

## Context resets for long solo sessions

When implementing solo (no team), context quality degrades over long sessions as the window fills with stale diffs, old error output, and superseded plans. If you notice any of these signals, perform an intentional context reset:

**Reset signals:**
- You're 60+ minutes into a solo implementation
- You've fixed 3+ errors in a row (the fixes are likely accumulating stale context)
- You're about to start a new phase (e.g., moving from logic to UI) that uses entirely different files
- You catch yourself re-reading a file you read earlier but can't recall its contents

**How to reset:** Summarize the current state (what's done, what's next, key decisions made) into a structured handoff note, then tell the user: **"This session has accumulated significant context. I recommend starting a new conversation with this handoff note for higher quality output on the remaining work."** Include the handoff note in your message.

**Handoff note format:**
```
FEATURE: [name]
DONE: [bullet list of completed work]
IN PROGRESS: [what was being worked on]
NEXT: [remaining phases/tasks]
KEY DECISIONS: [any non-obvious choices made and why]
FILES CHANGED: [list of modified files]
GOTCHAS HIT: [any issues encountered and how they were resolved]
```

Context resets cost latency but produce measurably better output than continuing in a degraded window. Prefer them over powering through.

---

## Skipping phases

Not every feature needs every phase. Use judgment:

| Scenario | Skip |
|----------|------|
| Spec already loaded in this session | Phase 1 |
| Context already loaded | Phase 2 |
| Small feature, single-layer | Phase 4 (no team — implement solo) |
| Data-only change, no new logic | Phase 7 (adversarial review optional) |
| User says "just review and commit" | Phases 1-4 → start at Phase 5 |

When skipping, tell the user which phases you're skipping and why.
