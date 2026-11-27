# Adaptive Verified Development (AVD)

## What Is AVD?

**Adaptive Verified Development** is the development methodology used in YourApp. It is a pragmatic adaptation of [Verified Spec-Driven Development (VSDD)](https://gist.github.com/dollspace-gay/d8d3bc3ecf4188df049d7a4726bb2a00), trimmed to fit real-world delivery pressure on a solo or small-team project where correctness still matters but heavyweight process overhead does not.

In one sentence: **AVD keeps spec discipline and adversarial review from VSDD, drops formal verification, and adds a Learning Loop that compounds knowledge across sessions — so the methodology gets sharper every sprint.**

<!-- TODO(kit): replace "YourApp" throughout with your project's display name. -->

---

## Where AVD Comes From: VSDD in Brief

VSDD defines a six-phase pipeline orchestrated between a human Architect, an AI Builder, and a hyper-critical AI Adversary:

| Phase | VSDD Name | Description |
|-------|-----------|-------------|
| 1 | Spec Crystallization | Behavioral specs, interface definitions, edge case catalog, Purity Boundary Map |
| 2 | Test-First Implementation | Strict Red → Green → Refactor TDD for all code |
| 3 | Adversarial Refinement | Fresh-context AI review attacking specs, tests, and code |
| 4 | Feedback Integration | Loop back through earlier phases on discovered issues |
| 5 | Formal Hardening | Kani / Dafny / TLA+ proofs on the pure deterministic core |
| 6 | Convergence | Methodology ends when the adversary invents non-existent problems |

VSDD's genuine innovations:
- **Context-reset adversarial review** directly counters AI "goodwill drift" — the tendency of an AI with a long context to accept code that merely *looks* right because it has been in the conversation too long.
- **Four-dimensional exit criteria** (specs + tests + implementation + proofs) are more rigorous than traditional "tests pass" or "code review approved" signals.
- **Convergence criterion**: you are done when the adversarial reviewer is reduced to inventing problems that don't exist.

VSDD's acknowledged limitations (from critics with 40+ years of experience):
- **Implementation is a discovery process.** Pre-implementation spec completeness is waterfall's core assumption and waterfall's core failure. Edge case catalogs are always incomplete until you've built the thing.
- **Purity Boundary Maps are optimistic** before you know the system's shape.
- **Formal verification realistically covers 5–10% of a typical codebase**, yet VSDD presents it as universal.
- **Feedback loops back to Phase 1** can create unsustainable ceremony under delivery pressure.

---

## AVD's Design Decisions

AVD answers each VSDD limitation with a concrete adaptation. The methodology has seven design decisions.

### 1. Specs are contracts, not gates

> *"Fill in `/spec` in ~5 minutes, then start coding. Update it inline as implementation reveals gaps. A spec that evolved with the code is more valuable than a perfect upfront spec that was never challenged."*

The spec's job is to force you to think before you type, not to be complete before you type. Write a quick first draft to surface obvious ambiguities, then let implementation refine it.

**The "Verified by:" contract.** Each acceptance criterion must declare how it will be verified before implementation begins. A criterion without a verification path is a wish, not a contract.

| Verification method | When to use |
|---------------------|-------------|
| `unit test` | New function in your logic layer (e.g. `src/utils/`) or method with real logic |
| `type check` | New type, interface, or enum — `npx tsc --noEmit` catches misuse |
| `/validate-data` | New data records / config IDs (adjust to your project's data-audit command) |
| `manual` | UI-only — describe what to check in the running app |
| `migration load` | Persisted-state migration — load an old snapshot and confirm it upgrades |
| `grep` | Wiring check — grep for the function name to confirm it's actually called |
| `existing test` | Already covered by an existing test (cite which one) |

<!-- TODO(kit): tune the verification-method rows to your stack's actual audit/validation commands. -->

**Spec readiness check.** Before planning begins, all `[PROVISIONAL]` criteria must have a "Verified by:" method. If a criterion genuinely can't be verified, mark it `[UNVERIFIABLE — decision needed]` and resolve it with the maintainer before implementation starts. An unverifiable criterion that ships becomes an untested assumption.

### 2. TDD is scoped to logic code only

VSDD mandates TDD for all code. AVD narrows this to where it pays off:

**Write failing tests first for:**
- New pure functions in your logic layer (calculation helpers, transforms, parsers)
- New methods that compute derived values
- New branches in code where regressions are silent

**Do not apply TDD to:**
- Pure data / config definitions — the type system plus a data-integrity audit are the verification layer
- UI components — verify manually in the running app; testing component rendering has low ROI here
- Persisted-state migrations — verify by loading an old snapshot

The rationale: TDD's value is highest where logic is complex, branches are numerous, and regressions are silent. Pure data definitions and UI components don't have this profile.

### 3. Adversarial review with priority tiers

This is the VSDD innovation with the highest ROI and lowest overhead. The `/adversarial-review` command resets AI context (re-reads all changed files from scratch) and attacks the implementation with fresh eyes. It runs before every commit that involves logic changes and is the primary quality gate before shipping.

Findings are tagged by priority so attention is proportional to actual risk:

| Tier | Category | Review time | Auto-block? |
|------|----------|-------------|-------------|
| **P0** | Silent data corruption or persisted-state breakage | 40% | Yes — any P0 finding blocks the commit |
| **P1** | Incorrect behavior (user-visible) | 30% | ≥2 P1 findings block the commit |
| **P2** | UI/UX issues | 20% | Non-blocking |
| **P3** | Code quality | 10% | Non-blocking |

P0 examples: a data-transform ordering bug, a persisted-state migration missing a field, a test-mock left stale after an interface change.
P1 examples: a new function implemented but never wired into the code path that should call it, a computed value diverging between two code paths that should agree.

<!-- TODO(kit): swap the P0/P1 examples for failure modes specific to your domain. -->

The adversarial review ends when its verdict is **PASS** or **PASS WITH NOTES**. VSDD's convergence criterion applies informally: when the adversary is reduced to nitpicking things that genuinely don't matter, you are done.

### 4. Formal verification is dropped

Formal proofs (Kani, Dafny, TLA+) are not used. The reasoning:
- This project's correctness domain does not require machine-checked proofs. A bug here is undesirable but not safety-critical.
- The combination of a typed language (TypeScript strict mode), unit tests with coverage thresholds, and adversarial review provides sufficient confidence for this domain.

If this project were a financial settlement engine or medical device controller, this decision would be revisited.

### 5. Tooling is slash-command-native

AVD is designed around the AI-assisted development loop. Each phase has a dedicated slash command that automates the ritual and routes to the right context. The tables below are the reference set — adapt the command names to whatever you define under `.claude/commands/`.

<!-- TODO(kit): the commands below are a suggested set. Keep the ones you implement; delete the rest. -->

**Spec and planning:**

| Command | Purpose | Required? |
|---------|---------|-----------|
| `/spec [task-type] [feature]` | Draft spec with "Verified by:" criteria | **Required** for non-trivial changes |
| `/mechanic-spec [name] [desc]` | Design a new subsystem end-to-end (see Decision 7) | **Required** for new systems |
| `/context [task-type]` | Pre-load relevant files | Recommended |

**Implementation:**

| Command | Purpose | Required? |
|---------|---------|-----------|
| `/implement [feature]` | Multi-phase pipeline orchestrator | Recommended for features |
| `/team [task]` | Spawn a parallel teammate team | For multi-domain changes |
| `/post-implement [feature]` | Review + commit + learn (solo, no team) | Alternative to `/implement` |

**Review and validation:**

| Command | Purpose | Required? |
|---------|---------|-----------|
| `/review-checklist` | lint + type check + tests | **Required** every commit |
| `/validate-data` | Data integrity audit | **Required** for data changes |
| `/validate-all` | All validators in parallel | Convenience alias |
| `/adversarial-review [feature]` | Fresh-context attack | **Required** for logic changes |

**Release and learning:**

| Command | Purpose | Required? |
|---------|---------|-----------|
| `/release [version]` | Version bump + changelog | Every release |
| `/learn [feature]` | Extract gotchas, update CLAUDE.md | **Required** after fix-heavy sessions |
| `/friction-learn` | Extract communication patterns, update memory | After sessions with friction |

### 6. The Learning Loop

The Learning Loop is AVD's operationalization of VSDD's convergence criterion. Rather than defining convergence as a formal phase exit, AVD treats it as a feedback system that compounds across sessions: each sprint the gotchas list gets sharper, each session the adversarial reviewer finds fewer systemic issues, until sessions are clean.

**Two distinct loops:**

**Code pattern memory** (`/learn` → `CLAUDE.md`):
After every session with fix cycles, `/learn` scans the conversation for mistakes, classifies each as typo / one-off / systemic pattern / already known, and writes systemic patterns as numbered entries into `CLAUDE.md`'s Common Gotchas section. Each entry includes the concrete instruction, the failure mode if ignored, and specific file/function references.

Rules for a high-signal gotcha list:
- Concrete: "Use the combined-source count helper, not the raw dictionary lookup" beats "be careful with data access"
- Action-oriented: starts with a verb (Use, Always, Never, Check, Include)
- Includes the WHY: the failure mode makes it stick
- One gotcha per distinct pattern — don't merge unrelated lessons

The lessons audit trail lives in `.claude/lessons/log.md`. When a pattern appears in 2+ prior sessions without a corresponding gotcha entry, `/learn` auto-promotes it on the next occurrence regardless of this session's classification. Recurrence is evidence the filter is failing, not that the pattern is minor.

**Outcomes per gotcha** (`.claude/lessons/gotcha-outcomes.md`): a mistake an existing gotcha already covered is a *miss* for that gotcha, recorded under its section, never skipped as "already known". Two misses mean the prose has failed: the rule gets a writer (test, hook, command step) or is closed with a reason. New gotchas also record **Predicts** (what should stop happening) and **Kind** (project-fact / harness-behavior / model-behavior); after a model change, re-test the model-behavior ones. Adapted from Self-Improvement Memory (arXiv 2611.18856).

**Communication pattern memory** (`/friction-learn` → feedback memories):
After sessions with back-and-forth friction (wrong assumptions acted on, scope redirections, annotation dumps processed as task lists), `/friction-learn` extracts the communication pattern and writes a feedback memory. These govern a pre-flight checklist — conditions checked before acting on any request that matches a known friction pattern.

**Why this matters:**
The Learning Loop is how AVD compounds over time. After enough sessions, the AI's "effective error rate" for this project drops because institutional knowledge has accumulated — not because the model became generically smarter, but because project-specific failure modes are now explicitly mapped. This is the closest AVD gets to VSDD's convergence criterion.

**Gotcha retirement:**
Gotchas are only useful if the list remains readable. At ~30–40 entries, each entry gets appropriate attention. Past ~50–60, attention dilutes. Every ~10 releases, run a retirement audit:

1. Read all Common Gotchas entries.
2. For each, read its section in `.claude/lessons/gotcha-outcomes.md` (misses, Kind) and scan `.claude/lessons/log.md` for its last appearance. A gotcha with recent misses is firing, not stale.
3. Entries that haven't fired in 10+ releases AND guard against code patterns that no longer exist in the codebase are candidates for removal or consolidation.
4. Surface candidates to the maintainer. Only the maintainer removes gotchas — the AI proposes, the human decides.

### 7. Team Coordination Model

For multi-domain features (a new subsystem, a large refactor spanning many layers), AVD uses a parallel teammate team spawned via `/team` or orchestrated by `/implement`.

**Team roles (a representative split — adapt to your layers):**

| Teammate | Domain |
|----------|--------|
| **Architect** | Types, state contracts, core pipelines, migrations |
| **Frontend** | UI components, views, styling |
| **Backend** | Data files, utilities, service/slice methods, tests |
| **Docs** | Reference docs, formatters, cross-references |

<!-- TODO(kit): set per-role model assignments if your harness supports them (e.g. a stronger model for the Architect). -->

**Coordination rules:**
1. Architect publishes type contracts first — Frontend and Backend wait.
2. Frontend and Backend work in parallel after contracts are published.
3. Docs update after implementation is complete.
4. Lead delegates — never implements code directly during team sprints.
5. 5–6 tasks per teammate max — checkpoint between batches.
6. Teammates don't receive conversation history — embed full context in every spawn prompt.

**Post-team adversarial review is mandatory.** Teams create integration boundary blind spots — each teammate only sees their assigned files. The adversarial reviewer reads across all boundaries with fresh context. This is a non-negotiable step after every `/team` sprint.

---

## The Domain-Feel Coverage Gap

AVD's quality gates (lint, type check, tests, adversarial review) all verify *correctness* — does the code do what it says? None of them verify *fitness for purpose* — does the feature feel/behave right for the product? A subjective-quality mistake (an awkward flow, a dead zone in a progression, an exploitable combination) can be as user-visible as a code bug but bypasses every AVD gate.

A dedicated "product-sense" review command fills this gap: it analyzes the change from a product/design perspective rather than a correctness one. Make it Recommended (not Required) because its overhead is too high for every commit, but run it:
- Before releasing any new user-facing subsystem
- When the adversarial review produces a PASS but the product feel seems wrong
- When a holistic design principle is relevant (e.g. a new subsystem should expand the design space along ≥2 axes rather than concentrating power on one)

<!-- TODO(kit): if your product has a subjective "feel" dimension, define a review command here; otherwise delete this section. -->

Its findings are not blockers by default — subjective quality is often intentionally deferred — but they should produce BACKLOG items rather than being silently ignored.

---

## The AVD Loop in Practice

### For a new subsystem (new module, new mechanic, new system):

```
1. /mechanic-spec [name] [description]
   → Holistic design: behavioral intent + design-space hooks
   → Balance/interaction hooks, integration points

2. /spec [task-type] [feature-name]
   → Acceptance criteria, each with a "Verified by:" method
   → Edge case checklist from Common Gotchas

3. /implement [feature-name]
   → Multi-phase pipeline: load spec → context → plan → team → integration
     → review checklist → adversarial review → commit → learn
   → /implement is the orchestrator for complex features
```

### For a logic-heavy feature (new computed value, core-module rework, engine change):

```
1. /spec [task-type] [feature-name]
   → 5 min — acceptance criteria with "Verified by:" on every criterion

2. /implement [feature-name]
   → Chains the full pipeline autonomously

   OR manually:
   /context [task-type] → implement → /post-implement [feature-name]
```

### For a data-only change (new config record, new data entry):

```
1. /context [add-record / etc.]
   → Load relevant files

2. Add data (the type system enforces shape)

3. /validate-data
   → Integrity audit: orphaned IDs, missing required fields, etc.

4. /review-checklist
   → lint + type check (no unit test failures expected here)

5. /release [version]
```

No spec, no adversarial review. The type system and data audit are the verification layer.

### Context resets for long sessions

Context quality degrades over sessions longer than ~60 minutes as the window fills with stale diffs, old error output, and superseded plans. Reset signals: 60+ minutes elapsed, 3+ consecutive fix cycles, crossing a phase boundary (e.g., logic complete, moving to UI), re-reading a file without recalling its contents. When a reset signal fires, summarize the current state into a handoff note (FEATURE / DONE / IN PROGRESS / NEXT / KEY DECISIONS / FILES CHANGED / GOTCHAS HIT) and start a new conversation. Context resets cost latency but produce measurably better output than continuing in a degraded window.

---

## Coverage Thresholds

Coverage is measured for your logic layer (e.g. `src/utils/**`) — where AVD's TDD requirement applies. Thresholds are enforced in your test config (e.g. `vitest.config.ts`):

- **Statements:** 80%
- **Branches:** 75%
- **Functions:** 75%
- **Lines:** 80%

These sit ~2 points below the empirical baseline to prevent regression without demanding 100% coverage of rarely-executed data-lookup paths. The goal is a safety net, not a coverage trophy.

<!-- TODO(kit): point the coverage glob at your actual logic layer and set thresholds to ~2 points below your current baseline. -->

---

## Harness Hygiene

Every ~5 releases, or after a model upgrade, evaluate whether each Required phase is still earning its keep. The test: skip the phase for one cycle and check if the adversarial review catches anything that wouldn't have been caught without it. If the adversary catches nothing extra, demote the phase from Required to Recommended.

| Command | Current status | Assumption |
|---------|----------------|------------|
| `/spec` | **Required** | Model won't track acceptance criteria without an explicit spec |
| `/context` | Recommended | May miss the right files without routing |
| `/review-checklist` | **Required** | Lint/type/test errors slip through |
| `/adversarial-review` | **Required** | Self-evaluation bias is real and measurable |
| `/validate-data` | **Required** for data changes | Cross-reference integrity not caught by type check |
| `/learn` | **Required** | Patterns recur without explicit capture |

---

## The Key Insight AVD Inherits From VSDD

> *"The adversary is forced to invent problems that don't exist."*

VSDD's convergence criterion is the most elegant idea in the methodology. AVD operationalizes it through two mechanisms: the adversarial review (immediate) and the Learning Loop (compounding). As the gotchas list matures, each adversarial review session starts from a higher baseline — fewer systemic issues slip through because the AI already knows to check for them. Sessions become cleaner not because the code got simpler, but because institutional knowledge accumulated.

When a session produces zero new gotchas and the adversarial reviewer finds only P3 issues — you are converging. That's the signal AVD inherits from VSDD: done is not "checklist complete," it's "no real objections remain."

---

## Summary: VSDD vs. AVD

| Dimension | VSDD | AVD |
|-----------|------|-----|
| Spec timing | Gate: must be complete before coding | Hypothesis: draft in 5 min, evolve during coding |
| Spec acceptance criteria | Behavioral assertions | Each criterion requires a **Verified by:** method |
| TDD scope | Universal (all code) | Scoped (logic-layer utils and methods only) |
| Adversarial review | Phase 3, formalized | `/adversarial-review` before every logic commit; P0/P1/P2/P3 priority tiers |
| Formal verification | Phase 5, required | Dropped — TypeScript strict + tests + adversarial review suffice |
| Convergence criterion | Formal phase exit: adversary invents non-existent problems | Operationalized as Learning Loop: gotchas compound until sessions become clean |
| Learning | Not addressed | `/learn` (code patterns → CLAUDE.md) + `/friction-learn` (communication patterns → memory) |
| Team model | Abstract roles: Architect, Builder, Adversary | Concrete teammate team: Architect → Frontend/Backend (parallel) → Docs |
| Fitness coverage | Not addressed | A "product-sense" review as a Recommended gate for new subsystems |
| Feedback loops | Structured re-entry to earlier phases | Organic: fix issues, re-run checklist, plus periodic Harness Hygiene audit |
| Gotcha maintenance | Not addressed | Retirement sprint every ~10 releases to prune stale entries |
| Tooling | Abstract roles | Concrete slash commands integrated into the AI dev loop |
| Target domain | High-assurance (finance, medical, infrastructure) | Production software under delivery pressure |
