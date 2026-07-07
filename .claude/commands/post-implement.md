Run the post-implementation review pipeline for a completed YourApp feature: $ARGUMENTS

Parse $ARGUMENTS as: [feature-name]
Examples:
  `/post-implement user-export`
  `/post-implement auth-rework`

Use this when implementation is done but the review pipeline hasn't run yet. Chains: integration pass → review checklist → adversarial review → fix cycle → commit.

---

## Phase 1 — Integration pass

Perform the lead integration checks:

1. Run `npx tsc --noEmit` — check for type errors, especially in boundary files:
   - The store's public interface (new methods declared?)
   - Modules that consume changed state via new abstractions
   - Aggregation/counting logic (correct after shape changes?)
   - Old vs. new shape handling in any duck-typed reader

2. Verify new abstractions are actually called — grep for every new function in `src/lib/`. If a function is only imported in test files, it's dead code.

3. Check invariant consistency — when new rules were introduced, verify every existing method that touches that state respects them.

4. Verify counting/aggregation — after data shape changes, `.length` vs `.reduce()` must count the right thing.

Fix any issues found before proceeding.

---

## Phase 2 — Review checklist

Run the `/review-checklist` pattern:
1. `npm run lint` — fix all errors and warnings
2. `npx tsc --noEmit` — fix all type errors
3. `npm run test` — all tests must pass
4. If data/config changed → run the project-specific validators (if any)

Report results. Fix failures before proceeding.

---

## Phase 3 — Adversarial review

**Decide if adversarial review is needed:**
- Logic-heavy change (new library functions, store methods, core-pipeline changes, formulas) → **MANDATORY**
- Data-only change (new config entries) → **OPTIONAL** — skip if project validators passed and types compile

If mandatory, run the `/adversarial-review $FEATURE_NAME` pattern:
1. Re-read all changed files with fresh eyes
2. Attack spec, tests, implementation, and goodwill drift
3. Report verdict: PASS / PASS WITH NOTES / BLOCK

If **BLOCK**:
1. Fix each blocking issue
2. Re-run Phase 2 (review checklist)
3. Re-run Phase 3 (adversarial review)
4. Repeat until PASS

---

## Phase 3.5 — Reference doc update

Check which reference/design docs this feature touches (listed in the spec's "Reference Docs" section, or infer from changed systems).

For each affected doc in `docs/`:
1. **Key Decisions** — Add any new design decisions made during this implementation
2. **Changelog** — Add a version row for this release
3. **Deferred Work** — Mark resolved items as done; add any newly deferred work
4. **Constraints/Invariants** — Update if new invariants were introduced

Skip this phase if the change was pure data addition that didn't alter any system's design or behavior.

---

## Phase 4 — Commit

Stage all changed files and commit with a conventional commit message:
```
feat: {Feature Title}
```

Remind the user:
- Run `/release {version}` for the full version bump checklist
- Or note which BACKLOG tasks are now Done

---

## Phase 5 — Learn from mistakes (code + communication)

**Always run BOTH halves of this phase.** After the commit, harvest patterns from this session into the two complementary skills.

### 5a. `/learn [feature-name]` — harvest CODE patterns

Adds new CODE patterns to your project guide's Common Gotchas section:

1. Scans fix cycles from Phases 1-3 (type errors, lint failures, test failures, adversarial BLOCKs)
2. Classifies each fix as typo, one-off, or systemic pattern
3. Adds new patterns to the project guide's Common Gotchas section
4. Logs everything to `.claude/lessons/log.md` for recurrence tracking

### 5b. `/friction-learn` — harvest COMMUNICATION patterns

Adds new COMMUNICATION patterns to your feedback-memory files (user-memory side):

1. Scans for scope assumptions, mixed-concerns dumps, language gaps
2. Updates the pre-flight checklist embedded in the friction-learn skill

Both halves are required: `/learn` covers code drift, `/friction-learn` covers communication drift. Skipping either lets cross-session patterns recur.

Even clean sessions (zero fix cycles, zero friction) should run both — clean results are useful signal for pattern recurrence analysis.

---

## Summary

After completion, report:
```
POST-IMPLEMENT: [feature name]
================================
Integration pass:    ✅ / ❌ (N issues fixed)
Lint:                ✅ / ❌
Type check:          ✅ / ❌
Tests:               ✅ (N passed) / ❌ (N failed)
Data validation:     ✅ / skipped
Adversarial review:  PASS / PASS WITH NOTES / BLOCK → PASS (N fix cycles)
Commit:              ✅ [hash]
Learn:               N patterns → N new gotchas, N strengthened
```
