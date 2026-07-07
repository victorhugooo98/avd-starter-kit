Draft a lightweight feature spec for YourApp before implementation begins: $ARGUMENTS

Parse $ARGUMENTS as: [task-type] [feature-name]
Examples: `spec add-endpoint UserExport`, `spec fix auth-token-refresh`, `spec store settings-slice`

This spec is a living hypothesis — update it as you learn during implementation.
Do NOT treat it as a gate. Fill it in ~5 minutes, then move to /context and code.

<!-- TODO(kit): adjust the examples above to your project's task vocabulary. -->

---

## Spec: [Feature Name]

### Goal
One sentence: what does this change accomplish for the user or the codebase?

### Reference Docs
Which design/architecture doc(s) does this spec touch? (e.g. `docs/`)
Link them here. After implementation, update their Key Decisions and Changelog sections.

### Acceptance Criteria
Bullet list of concrete, testable "done" conditions. Each must be falsifiable.
Mark each as `[CONFIRMED]` (you are certain) or `[PROVISIONAL]` (may change).
Each criterion MUST include a **Verified by:** field — this turns the spec into a contract.

**Verification method vocabulary:**
| Method | When to use |
|--------|-------------|
| `unit test` | New function in `src/lib/` or store method with logic |
| `type check` | New type, interface, or enum — `npx tsc --noEmit` catches misuse |
| `project validator` | Project-specific validators (if any) for data/config integrity |
| `manual` | UI-only — verify in the running app (describe what to check) |
| `migration load` | State/schema migration — load an old persisted state |
| `grep` | Wiring check — grep for function name to confirm it's called |
| `existing test` | Already covered by an existing test (cite which one) |

Examples:
- [ ] [PROVISIONAL] Export runs in the background and never blocks the request thread — **Verified by:** unit test
- [ ] [CONFIRMED] Existing persisted state loads without errors after the migration — **Verified by:** migration load
- [ ] [PROVISIONAL] The settings panel shows the new toggle with the correct default — **Verified by:** manual (open Settings, confirm default is off)

### Naming Convention

Production names describe purpose, not iteration. Spec-internal labels (`V1`/`V2`, `Phase A`/`Phase B`, `panelV5`/`panelV6`) must be translated to descriptive names that name the *purpose* before any file is created or any identifier is committed.

Examples:
- ❌ `SettingsPanelV5` → ✅ `SettingsPanel` (or `SettingsPanelStacked` if a stacked layout is the differentiator)
- ❌ `Phase B variant` → ✅ name the variant by what it *does* (e.g., `ExportComposer`)

Translate at first authorship — once an iteration label ships in a filename or import, every consumer carries the leaking abstraction.

### Edge Cases
Use the project's known gotchas as a checklist — check all that apply to this change:

- [ ] **Core calculation path** — Does this touch a shared calculation/derivation module? Verify its ordering/precedence rules are undisturbed.
- [ ] **Persisted state** — Does this add new state fields? A migration block + version bump is required.
- [ ] **Data / config IDs** — Does this add a new data or config entry? Run the project-specific validators (if any) after implementation.
- [ ] **Derived/display parity** — Does this add a value that is both computed and displayed? The display layer must read the same source of truth as the compute layer.
- [ ] **Background / offline parity** — Does this affect logic that also runs in a background/offline path? That path must mirror the foreground logic.
- [ ] **Shared lookups** — Does this interact with data through a helper (e.g. `getById()`)? Use the helper, not raw field access.

<!-- TODO(kit): replace these generic edge-case buckets with your project's real recurring footguns as they accumulate via /learn. -->

### Affected Files
List files most likely to change.

| File | Change type |
|------|-------------|
| src/... | Add / Modify / New |

### Migration Required?
- [ ] No new persisted state
- [ ] Yes — will add a migration block (check the current version number in the store/schema)

### Test Plan
TDD applies when the change involves a new function in `src/lib/` or a new store method with logic.

**Write tests BEFORE implementation (TDD):**
- [ ] `[function name]` in `[file]` — what property/behavior to assert

**Write tests AFTER (or skip for data-only changes):**
- Pure data/config additions — TypeScript + project validators cover these
- UI-only changes — verify manually in the running app
- State migrations — verify manually (old persisted state loads cleanly)

---

## Before Moving On

1. Read back the Acceptance Criteria. Does every criterion have a **Verified by:** field? If not, add one — a criterion without a verification method is a wish, not a contract.
2. Run `/context [task-type] [feature-name]` to pre-load the relevant files.
3. If "Write tests BEFORE implementation" is non-empty above, write those failing tests now — before touching any implementation file.

**Next step:** Run `/implement [feature-name]` to chain the full pipeline (context → plan → team → review → commit), or `/context [task-type] [feature-name]` to load files and implement manually.
