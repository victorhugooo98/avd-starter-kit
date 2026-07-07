Run an adversarial review of a recently implemented feature in YourApp: $ARGUMENTS

$ARGUMENTS should be the feature name or short description of what was just implemented.
Example: `/adversarial-review user-export background job`

This is a FRESH CONTEXT review. Do not rely on implementation decisions made in the current session.
Your job is to attack the code, not defend it.

> **This review MUST be a separate agent invocation, not self-attestation.** The whole value of adversarial review comes from independence: a fresh agent that did NOT write the code, reading the changed files cold. "I reviewed my own work and it's fine" does not count and cannot be marked done. Verify: (a) a fresh agent/context ran it, (b) findings are tagged P0–P3 with file:line refs, (c) any P0/P1 finding is fixed before commit. This gate survives every model upgrade — it is about independence, not capability.

### Priority Tiers (weight your attention accordingly)

Not all bugs are equal. Focus your attack time proportional to where bugs actually cluster in this project:

**P0 — These cause silent data corruption or persistence breakage (spend 40% of review time here):**
- Core-pipeline correctness (the shared calculation/derivation modules) — wrong ordering/precedence, missing source, background/foreground parity drift
- State/schema migration safety — missing fields crash on old persisted-state load
- Mock maintenance gaps — new fields missing from test mocks cause false-green tests
- Precedence/priority chain order — reordering conditional blocks silently changes outputs

**P1 — These cause incorrect behavior but are user-visible (spend 30% here):**
- Integration boundary gaps — new function implemented but never wired into the runtime path
- Counting/aggregation logic after shape changes
- Background/offline path divergence from the foreground path
- Cross-module interactions (shared guards, concurrency limits, feature flags)

**P2 — These cause UI/UX issues (spend 20% here):**
- Display layer missing or mislabeling a value the compute layer produces
- Docs/reference surfaces not updated for new mechanics
- Component state not reset on the right prop change

**P3 — Code quality (spend 10% here):**
- Naming, style, dead code, unnecessary complexity
- Reference-doc staleness — did this change require a `docs/` update that wasn't made?

When reporting findings, tag each with its priority tier: `[P0]`, `[P1]`, `[P2]`, `[P3]`. Any P0 finding automatically triggers a BLOCK verdict.

---

## Step 1 — Re-read the implementation

Identify the files changed by this feature (use $ARGUMENTS + `git diff main...HEAD --stat` if needed).
Re-read every changed file now — do not rely on memory from this session.

Always include:
- The primary library function or store method that changed
- The corresponding test file
- Any data/config file modified

---

## Step 1.5 — Verify diff matches the Approach in the spec stub (mandatory)

Every implementation has a 3-line spec stub (Problem / Approach / Verification) authored before code touched. Sources, in priority order:

- For issue-driven work: the issue body (e.g. `gh issue view <N> --json body`).
- For interactive work: the bundle/proposal message in this session's transcript.
- For PRs: the PR template's three sections.

Read the **Approach** line. Then read the actual diff (`git diff main...HEAD --stat` + spot-check the touched files). Ask:

1. **Scope match** — does the diff touch only files / behaviors implied by the Approach? Any extra file == scope drift.
2. **Approach is achievable** — does the diff actually implement the Approach, or does it implement an adjacent thing that LOOKS like the Approach? (Common shape: Approach says "fix X by Y" but the diff fixes X by a different mechanism — sometimes the new mechanism is fine, sometimes it sidesteps a constraint that mattered.)
3. **Verification is met** — run the Verification line literally. If Verification says "npm test passes", run it. If Verification says "row #N flips to Done", confirm it in the backlog. If Verification is vaguer than the format permits, that's a SPEC GAP P3.

Report each mismatch as: `[APPROACH DRIFT] [P0/P1/P2/P3] <description>`. APPROACH DRIFT is its own finding category — usually P1 or P2 (the diff may still ship, but the spec stub must be updated to reflect what was actually built, or the diff narrowed to match the stated Approach).

---

## Step 2 — Attack the spec

If a `/spec` was drafted (cross-cutting tier), read the Acceptance Criteria. For Trivial/Standard tier, the spec stub IS the spec — Step 1.5 already verified it.

For each acceptance criterion ask:
- Is it actually tested, or only assumed to work?
- Is the criterion falsifiable? ("works correctly" is not a criterion)
- Is there a missing criterion for an obvious failure mode?

Report each issue as: `[SPEC GAP] [P0/P1/P2/P3] <description>`

---

## Step 3 — Attack the tests

Read the test file(s) for this feature. For each test ask:
- Does it test behavior or implementation detail? (Behavior = good; implementation = brittle)
- Does it cover the edge cases from the spec?
- Are there happy-path-only tests with no boundary/error/zero cases?
- Is the mock setup realistic? (Does the test still cover real behavior if the shared mock factory's defaults change?)

**Test-pin quality — apply to every NEW test or assertion in the diff:**
- [ ] **Falsifiability** — for each new test/pin, name the specific regression it guards and confirm it would FAIL under that regression. Run the broken form when cheap (revert the fix, watch the assertion go RED); reason it through explicitly when re-running is costly. A pin that still passes with the fix reverted is vacuous coverage (false-green that ships silently). Known vacuous shapes: `.toBeDefined()` instead of a value pin; mock-signature drift poisoning BOTH sides of a parity comparison; determinism pins whose outputs are insensitive to the randomness; expected values that coincide with structural tokens; negative pins on a variant the fixture can never emit. Fix: pin the MECHANISM (`expect(spy).not.toHaveBeenCalled()`), not output equality alone, when the output can't distinguish fixed from broken.
- [ ] **Capture-comment mechanism** — for each comment that explains WHY a pinned literal holds (a specific count, a ratio, an id), verify the mechanism was TRACED to its consumer, not inferred from a nearby plausible feature. A fresh capture proves the VALUE, never the WHY. Grep the consumer chain (reader → calculator → data source) before trusting the explanation; sibling fixtures in the same file that contradict the claimed cause are the tell.

**Project-specific checks:**
- [ ] Core-pipeline changes — is the ordering/precedence chain tested in order?
- [ ] State/schema migration — is there a test that old persisted state gains the correct default value for new fields? Does the migration test have a block for the new version with at least 4 scenarios: (a) new fields initialized from old data, (b) empty-state defaults, (c) existing values not overwritten, (d) block does not re-run at the new version+?
  - [ ] **Transforming migration** — if the migration TRANSFORMS existing data (filter/clamp/remap/purge) rather than only initializing a new field, the four scenarios above are INSUFFICIENT: they typically run against fresh/empty inputs, so the transform never fires and they pass vacuously. Add a case that builds a POPULATED input which actually triggers the transform, runs the migration, and asserts the output is transformed PLUS an idempotency re-run and a version-guard ("doesn't fire at the new version").
- [ ] Display parity — is there a test that a zero-value source does NOT appear in display output (if the display filters zero values)?
- [ ] Formulas — are boundary values tested (min, max, zero)?
- [ ] Shared-lookup usage — does the feature read data through the canonical helper rather than raw field access?
- [ ] Background/offline parity (side effects) — does the foreground handler call any method beyond the primary write (e.g., incrementing a counter, updating related state)? If so, is the equivalent call present in the background/offline path?
- [ ] Cross-module test harnesses — when a module adds a new cross-module call, does every test harness that can reach that code path expose that method as a mock? Missing it crashes unrelated tests with "method is not a function".

Report each issue as: `[TEST GAP] [P0/P1/P2/P3] <description>`

---

## Step 4 — Attack the implementation

Read the implementation. Check for:

**Logic errors:**
- Off-by-one in thresholds or milestone checks
- Multiplicative vs additive applied in the wrong order
- Missing rounding/`Math.floor()` on values that must be integers
- A change applied in the foreground path but not in the background/offline path (or vice versa)

**Integration boundary gaps** (especially after team work):
- [ ] New data shape (e.g., flat → wrapped) — are ALL consumers updated? Check every file that reads from the changed state, not just the ones teammates were assigned.
- [ ] New abstraction implemented but never called — grep for every new function in `src/lib/`. If it's only imported in tests, it's dead code. Check that the runtime path actually invokes it.
- [ ] New invariants not enforced in existing methods — when a new rule is introduced (e.g., "locked items must be singletons"), check every pre-existing method that touches that state. Methods like `toggleLock`, `move`, `transfer` won't know about new invariants unless explicitly updated.
- [ ] Store interface not updated — new store methods added in a slice must be declared in the store's public interface, or TypeScript won't catch misuse. Look for `as any` casts in consumers as a smell.
- [ ] Counting after shape changes — `.length` on a record counts containers, not items. After wrapping (e.g., `Record<id, Item>` → `Record<id, { item, count }>`), counting logic must sum `.count` fields.
- [ ] Migration flag sequencing — in migration blocks, is the prevent-re-run flag set INSIDE the innermost success guard, not outside it? Setting the flag in an outer `if` while the action is in an inner `if` permanently suppresses the feature when the inner condition silently fails.
- [ ] **UI preview values vs method signature** — does any UI affordance preview values scaled by user input (e.g., a count selector previewing cost × N)? If so, grep BOTH the interface AND the implementation to confirm the parameter is (a) declared, (b) used, (c) validated before assignment. TypeScript's `?` makes optional params silent — UI shows previewed values the method ignores.

**Sentinel & boundary patterns:**
- [ ] **Sentinel return values reaching consumers** — does any function return a `number` whose value carries non-numeric meaning (`-1` = refused, `NaN` = invalid, `Infinity` = uncapped)? If so, grep every consumer: each MUST translate the sentinel to a typed boolean at the boundary (e.g., `isRefused: boolean`) AND substitute a safe display value. A raw sentinel reaching a formatter or a comparison renders garbage or silently re-enables the action.
- [ ] **String-union extension** — did this session extend a string-literal union? If yes, grep for the LAST value of the original union as a literal. Every match that's not the canonical definition is a potential inline duplication that needs updating. Prefer importing the canonical union type over inline copies.
- [ ] **`useMemo` dep `?? {}` / `?? []` fallbacks** — does any `useMemo` dep array include a `?? {}` or `?? []` expression rather than a raw reference? This creates a new object every render when the field is `undefined`, causing the memo to recompute constantly. Separate the raw ref (stable, use as dep) from the fallback (use only in the body).
- [ ] **Numeric accumulator cap — display-layer clamp** — if any numeric accumulator gained a `Math.min(cap, ...)` guard this session, does the display component also clamp with `Math.min(cap, storedValue)` independently? Persisted state may hold pre-fix inflated values.
- [ ] **Simulation/display filter parity** — when compute logic applies a filter (excluding some inputs), verify every display selector that estimates the same value applies the same exclusion. Otherwise the UI shows values that don't match actual behavior.
- [ ] **Dead props** — if a prop was removed from a component's render body, verify it is also removed from the interface/type definition and all call sites. TypeScript does not error on unused interface fields or unconsumed props.

**Project guide gotcha violations:**
- [ ] Canonical helpers used (e.g., `getById(id)`) instead of raw record/array access
- [ ] No nested `set()` in the store — deferred if needed
- [ ] Any shared precedence/priority chain order is not changed
- [ ] Nullable fields typed as nullable (e.g., `Record<string, string | null>` where slots can be empty) — TypeScript won't catch a too-narrow type passed as a wider one
- [ ] Import group blank lines intact after any import deletion (the `import/order` rule can push over the `--max-warnings` budget)

<!-- TODO(kit): as /learn accumulates project-specific gotchas, add the recurrent ones here as checklist items so the adversarial review actively hunts for them. -->

**Uncovered branches:**
- [ ] Are there `if` blocks in the changed code with no corresponding test case?

**Verification rigor (self-evaluation):**
- [ ] **Failure path actually exercised** — for fixes: did the *original* failing repro get re-run after the fix, or did verification only re-confirm the path the implementer authored? For new features: was the user's failure mode (wrong inputs, edge cases, the regression a user would report) exercised, not just the happy path? Self-confirmation via the success path you built is reward-hacking-shaped self-evaluation; "tests pass" is weak evidence when the test checks the path you just authored.

Report each issue as: `[IMPL FLAW] [P0/P1/P2/P3] <description>` or `[GOTCHA] [P0/P1/P2/P3] <description>`

---

## Step 5 — Attack goodwill drift

"Goodwill drift" = accepting code that looks right without verifying it.

Answer YES or NO and explain:
1. Does the new code share a pattern with existing code that has a known bug history? (Check the project guide's Common Gotchas.)
2. Was any tunable value (threshold, interval, multiplier) eyeballed rather than derived from a reference table?
3. Is the feature correctly visible in all relevant surfaces (the compute path, the display path, and any summary/log surface)?

---

## Step 5b — Consensus discipline

If Steps 1–5 found 0 P0 and 0 P1 issues, **do NOT auto-PASS**.

Naive consensus across reasoners is dominated by structured deliberation. When a `/team` produced this change, all teammates may share the same blind spot at integration boundaries.

Re-derive: pick the single most-likely failure mode that none of Steps 1–5 named. Reach for these high-recurrence patterns first:
- **Silent default param** — new optional param defaults to neutral; caller omits it; feature never activates
- **UI / method signature mismatch** — UI passes a value the method ignores via `?` optional param
- **Dead abstraction** — new utility / store method / UI primitive never called from production

If after this re-derivation Steps 1–5 still hold, write `Step 5b: re-derived [<failure mode>], confirmed not present` in the Summary report and proceed to PASS.

---

## Step 6 — Summary report

Output this exact format:

```
ADVERSARIAL REVIEW: [feature name]
=====================================
SPEC GAPS ([N] found):
  [SPEC GAP] [Px] ...

TEST GAPS ([N] found):
  [TEST GAP] [Px] ...

IMPLEMENTATION FLAWS ([N] found):
  [IMPL FLAW] [Px] ...
  [GOTCHA] [Px] ...

GOODWILL DRIFT ([N] found):
  ...

PRIORITY SUMMARY:
  P0 (data corruption / persistence breakage): N findings
  P1 (incorrect behavior):                     N findings
  P2 (UI/UX issues):                           N findings
  P3 (code quality):                           N findings

VERDICT:
  PASS            — no P0/P1 issues, safe to proceed to /release
  PASS WITH NOTES — P2/P3 issues noted, non-blocking, address in next patch
  BLOCK           — any P0 finding, or ≥2 P1 findings → [list specific blocking issues]
```

If verdict is BLOCK:
1. Fix each blocking issue
2. Re-run `/review-checklist`
3. Re-run `/adversarial-review [feature-name]`

---

## Step 7 — Backlog every finding (REQUIRED, not optional)

The verdict is **NOT delivered** until every finding has its own row in `docs/BACKLOG.md`. This step is the gate between the Summary report (Step 6) and considering the review closed. Skipping it makes the review incomplete regardless of how the verdict reads.

### Why per-finding rows, not "captured in the release row"

Rolling findings into a single release-row paragraph fails in three ways:

1. **P2/P3 deferrals get buried** in the release row's notes and never re-surface — the row reads "Done" because the release shipped, even though follow-up work was promised.
2. **No row-level visibility** into open follow-ups — re-checking what was deferred requires scanning every recent release row's prose.
3. **Curation creep** — "non-blocking" gets re-interpreted as "skippable forever".

Per-finding rows fix all three: each finding is independently trackable, prioritizable, and closable in a future bundle.

### Procedure (mandatory)

1. **Read the highest existing ID across ALL sections** of `docs/BACKLOG.md`. Use a single scan to find the next-free ID regardless of section:

   ```sh
   awk -F'|' '/^\|[[:space:]]*[0-9]+/ { gsub(/[[:space:]]/, "", $2); print $2 }' docs/BACKLOG.md | sort -n | tail -1
   ```

   Call the result `N`. The first new row uses `N+1`; subsequent rows use `N+2, N+3, …` in order of finding priority (P0 first, then P1, P2, P3). Do NOT pick "the highest in the section I'm appending to" — colliding with an older row in another section is the failure mode this rule prevents.

2. **Add one row per finding** — including every P3, every "non-blocking", every "nice-to-have", every "deferred polish". **Curation framing is FORBIDDEN.** If the adversarial review surfaced it, it gets a row. These phrasings are banned in the close-out reasoning:
   - "top N findings" / "the most important ones"
   - "recommended fixes" / "should-fix" curation
   - "non-blocking and skippable" / "low-priority, can be deferred"
   - "selected for this release" (implies the others got de-selected)

   If a finding is genuinely not actionable (duplicate of an existing row, or a wrong premise the report itself acknowledges), close it inline in the report as `[Px-N] WITHDRAWN — {one-line rationale}` and skip the row for that finding only. Use sparingly.

   **Cosmetic-suppression list** (do NOT file as separate rows; fold into a single "polish notes" P3 row if present at all): pure class-string brittleness suggestions, selector-vs-`data-testid` swaps without a behavior contract, naming-only "could be renamed to X" suggestions where neither name carries semantic weight. The signal: if the finding can be paraphrased as "this string literal could be a different string literal", suppress.

3. **Merge findings only when ONE FIX literally addresses multiple findings.**
   - Valid merge: `P2-1 (chip copy says X) + P3-2 (tooltip mirror says X)` → one row if both fix via the same string update.
   - Invalid merge: `P2-1 (chip copy) + P3-2 (test gap for chip)` → SEPARATE rows; the code fix and the test addition are independent units of work.
   - Invalid merge: `P2-1 (surface A) + P2-2 (surface B)` → SEPARATE rows even when the concept is the same; two surfaces means two edits.

   When merging, the merged row's Notes column lists all original tier labels (e.g. `[Adversarial v{X.Y.Z}] [P2-1 + P3-2] {description}.`).

4. **Each row's Notes column** starts with the canonical prefix `[Adversarial v{X.Y.Z}] [Px-N] {finding description}.` Include:
   - The file:line reference from the report (e.g. `src/lib/foo.ts:42-58`).
   - The recommended fix shape (one or two sentences).
   - Status: `Done` if fixed pre-commit in the same diff; `Not Started` if deferred.
   - When deferred, include a fix-shape sentence so a future bundle can pick it up cold.

5. **Commit the BACKLOG rows.** Two valid patterns:
   - **Bundled** (preferred for ≤4 findings): include the row additions in the release commit.
   - **Pre-release split** (preferred for ≥5 findings): land a separate commit first — `docs(backlog): {feature-name} adversarial review — {N} follow-up rows`. Then the release commit picks up the changes already on disk.

   What is NOT valid: delivering the verdict without the rows existing in `docs/BACKLOG.md`.

6. **The release row's adversarial summary points to the finding rows**, not replaces them:
   > `Adversarial review (fresh agent): {VERDICT} — {N} P0 + {N} P1 + {N} P2 + {N} P3 = {T} findings (rows #{first}–#{last}). Pre-commit fixes: rows #X, #Y. Deferred: rows #Z.`

### Concrete check before declaring `/adversarial-review` complete

Run `grep -E "\[Adversarial v{X.Y.Z}\]" docs/BACKLOG.md` — **substitute the real version for `{X.Y.Z}`** (running with the literal placeholder gives false positives from this procedure's own text).

The match count must equal Step 6's PRIORITY SUMMARY total, with these exceptions:
- **Fewer matches** are allowed ONLY if merges per rule 3 were applied, with the merge tally cited in the release row's pointer summary.
- **Exactly 1 match** is allowed when the verdict is PASS with 0 findings — that single row is the audit-trail row (see below).

If the count does NOT match (outside those two exceptions): the review is incomplete. Re-open Step 7, write the missing rows, then re-run the check. Do NOT close the work or commit the release until the count matches.

### Abbreviated form for the no-findings case

When the verdict is **PASS with 0 findings**, write a single row at `N+1` to memorialize that the review ran:

> `| {N+1} | [Adversarial v{X.Y.Z}] PASS — 0 findings. Fresh-agent pass; nothing surfaced. | Done | Low | {today} | {today} | Recorded for audit trail (the review running matters even when it returns clean). |`

The release row's adversarial summary line is still required, abbreviated: `Adversarial review (fresh agent): PASS — 0 findings (row #{N+1}).`
