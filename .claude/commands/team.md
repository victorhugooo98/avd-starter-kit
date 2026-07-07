Spawn a pre-configured agent team for YourApp: $ARGUMENTS

---

## When to use a team vs. solo

**Use a team** when the task is parallel by nature — different domains can progress independently or need to challenge each other:
- Cross-layer features: state design + UI + logic changing simultaneously (new subsystem, new module)
- Parallel code review: security, performance, test coverage investigated independently to prevent confirmation bias
- Competing hypotheses: debugging with multiple theories assigned to separate agents to prevent evidence contamination

**Skip teams** when:
- Tasks heavily depend on each other (sequential work — do solo instead)
- Work touches the same file from multiple angles (file conflicts waste tokens)
- A single slash command covers it: `/review-checklist`, `/adversarial-review`, etc.
- The task is a single-layer fix (one bug, one component, one data entry)

---

## Teammate index

The four canonical roles live as agent definition files under `.claude/agents/`. Each file owns its description, tool allowlist, model, and per-role notes — `/team` references them by name via `subagent_type`, so this command does not duplicate role detail.

| Teammate | File | Model | Owned scope |
|----------|------|-------|-------------|
| **Architect** | `.claude/agents/architect.md` | (higher-capability model) | Store, types, core pipeline, migrations |
| **Frontend** | `.claude/agents/frontend.md` | (higher-capability model) | Components, hooks, styling |
| **Backend** | `.claude/agents/backend.md` | (throughput model) | Data, library functions, store slices, tests |
| **Docs** | `.claude/agents/docs.md` | (throughput model) | Documentation, reference tables, cross-refs, `docs/` |

<!-- TODO(kit): create these four agent definition files under .claude/agents/, and fill in the model column with your chosen models. Use a higher-capability model for Architect/Frontend (type-safety + UI complexity) and a throughput-oriented model for Backend/Docs. Each agent's body is appended to its spawn prompt as additional instructions — keep this template focused on coordination, not role definition. -->

---

## Spawn prompt for cross-layer features

Use this template when spawning a full feature team. The agent files supply the role rules; the template below supplies the coordination contract.

```
Create an agent team for this task: [describe the task in full detail]

IMPORTANT CONTEXT (teammates do not receive conversation history — embed all relevant context here):
- Project: YourApp — TypeScript + Node + Vite app
- Schema/state version: verify the current number before quoting it. Increment version + add a migration block when adding new persisted state fields.
- Core pipeline: [name the shared calculation/derivation path and its ordering invariant]. Do not reorder its precedence chain.
- Key pattern files: your project guide (e.g. CLAUDE.md), the store maintenance guide, the component development guide

PHASE 1 — spawn architect (subagent_type: "architect"):
- Prompt: full task description + the context block above
- Architect's role body (.claude/agents/architect.md) supplies the Phase 1 mandate: TS interfaces, store fields, method signatures, migration block, core-pipeline wiring
- Architect MUST publish contracts as a clear message to the lead before Phase 2 starts

PHASE 2 — spawn frontend AND backend in parallel (subagent_type: "frontend" / "backend"):
- Each spawn embeds: (a) Architect's published contracts, (b) their portion of the task, (c) the context block above
- Frontend implements against contracts only; if a store method is missing, message lead — do NOT define it
- Backend writes failing tests first for new library functions (TDD), runs project validators before done
- Per-role notes are baked into each agent file — no need to re-list them here

PHASE 3 — spawn docs (subagent_type: "docs") AFTER Phase 2 completes:
- Prompt: summary of new content/systems shipped + reference to the final state in src/
- Docs updates reference tables, cross-refs, docs/, runs any doc validators before done

COORDINATION RULES:
- Lead: do NOT start implementing yourself — delegate all code changes to teammates. If you catch yourself writing code, stop and assign a task via the appropriate subagent_type.
- No teammate edits files outside the scope declared in its agent file
- Docs spawn waits for Frontend + Backend to signal done
- Track progress with the shared task list
- All teammates report to lead for integration review when done
```

---

## Spawn prompt for parallel code review

Use this template for pre-release audits or PR reviews. Note this is a **concern split** (security / performance / tests) — semantically diverse reviewers on the same code, NOT the four domain roles above. Parallel agents on the same question with different ANGLES outperform same-prompt-different-domain.

```
Create an agent team to review [feature/PR/area]. Deploy 3 parallel reviewers — start with read-only investigation to eliminate file conflicts:

Reviewer 1 — Security & Correctness (use throughput model)
- Audit for off-by-one errors, state mutation bugs, incorrect math, and edge cases
- Focus on: src/lib/, src/core/, src/store/
- Do NOT edit files in this phase — report findings only

Reviewer 2 — Performance & Architecture (use throughput model)
- Audit for unnecessary re-renders, selector granularity, expensive computations in hot paths
- Focus on: core loop, background/offline paths, component selectors
- Do NOT edit files in this phase — report findings only

Reviewer 3 — Tests & Coverage (use throughput model)
- Audit test coverage gaps, missing edge cases, and tests that would pass even if the logic is wrong
- Focus on: test/
- Do NOT edit files in this phase — report findings only

After all 3 report findings: lead synthesizes, prioritizes, then assigns fixes back to the appropriate reviewer.
```

---

## Spawn prompt for competing hypotheses (debugging)

Use when the root cause of a bug is unclear. This is a **theory split** — separate hypotheses to separate agents to prevent evidence contamination.

```
Create an agent team to debug [bug description]. Assign separate theories to separate agents to prevent evidence contamination:

Hypothesis Agent 1 (use throughput model)
- Theory: [your first hypothesis about root cause]
- Investigate only this theory. Read code, trace call paths, write a minimal repro if needed.
- Report: confirmed/refuted + evidence. Do NOT fix anything yet.

Hypothesis Agent 2 (use throughput model)
- Theory: [your second hypothesis about root cause]
- Investigate only this theory. Do not read the other agent's findings until you report.
- Report: confirmed/refuted + evidence. Do NOT fix anything yet.

Lead: after both report, compare evidence, pick the winning theory, then assign the fix.
```

---

## Monitoring and steering

- **View shared task list** at any time to see what each teammate is working on
- **Redirect a drifting agent**: message them directly with corrective instructions (e.g., "Stop implementing — you're outside your file area. Hand this off to Frontend.")
- **Tell the lead to wait**: if the lead starts writing code itself, send: "Do not implement — delegate this to a teammate via the task list."
- **Monitor early**: check in after the first 1-2 tasks complete to catch divergence before it wastes tokens
- **Clean up through the lead**: always shut down the team via the lead session to avoid state leaks

---

## After the team finishes

### Phase 4 — Lead integration pass (MANDATORY)

Teams create blind spots at integration boundaries — files that fall between teammate scopes. Before running any review commands, the lead MUST:

1. **Scan for boundary gaps**: Run `npx tsc --noEmit` and check for type errors in files *outside* any teammate's scope. Common gap files:
   - The store's public interface (new methods may not be declared)
   - Modules that read from changed state but weren't in any teammate's file list
   - Aggregation/counting logic after a data shape change

2. **Verify new abstractions are actually called**: `grep` for every new function the Backend implemented. If a function exists in `src/lib/` but is only imported in test files, it's dead code. Common pattern: Backend implements a helper, nobody wires it into the runtime path.

3. **Check invariant consistency in existing methods**: When the Architect defines new invariants (e.g., "locked items must be singletons"), grep for every existing method that touches the affected state. Existing methods won't know about new invariants unless explicitly updated.

4. **Verify counting/aggregation after shape changes**: After any data shape change (e.g., flat record → wrapped), check that counting logic (`.length`, `.reduce()`) still counts the right thing (items vs. containers).

### Phase 5 — Review checklist + adversarial review

5. Run `/review-checklist` to verify lint + types + tests pass.

6. **Adversarial review gate** (decide which applies):
   - **Logic-heavy change** (new library functions, store methods, core-pipeline changes, data shape changes, migrations) → **MANDATORY**: Run `/adversarial-review [feature]`. Teams inherently miss cross-boundary bugs that only a fresh-context full-codebase read can catch.
   - **Data-only change** (new config entries with no new logic) → **Optional**: Skip if project validators passed and types compile cleanly.

**Shortcut:** Run `/post-implement [feature-name]` to chain Phases 4-6 (integration pass → review checklist → adversarial review → commit) in one command.
