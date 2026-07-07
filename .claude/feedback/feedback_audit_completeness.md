---
name: Project-wide audit completeness rule
description: Cross-cutting cleanup must enumerate every subdirectory + every operator/render form BEFORE declaring done — topical search sweeps miss tangential surfaces
type: feedback
---
For any task framed as "every place X" / "project-wide" / "throughout the codebase", do not declare "done" based on the surfaces a search/explore pass identified. Enumerate every `src/components/<subdir>/` (and equivalent) by name AND grep multiple operator/render forms before claiming the cleanup is complete.

**Why:** In a project-wide consistency cleanup, an initial round of exploratory searches found the obvious cluster of sites and the work was declared "done" — but a whole subdirectory rendered the same pattern in a different syntactic form that none of the original greps matched, and the user had to point at the gap. Topical search passes bias toward the most obvious surface (they walk the domain the task names) and under-sample tangential subdirectories, where the same semantic pattern hides under a different operator or render form.

**How to apply:**
- **Three-grep rule for cross-cutting cleanup:** for any fallback/coalesce-style pattern, run THREE distinct greps before declaring done — the `??` operator, the `||` operator (different operator, easy to miss), AND a render-form grep (the raw markup that renders the same thing). Different syntax forms hide the same semantic pattern; one grep is never enough.
- **Subdirectory enumeration:** before claiming done on a project-wide task, list every relevant subdirectory by name and verify the audit touched each. Treat "I didn't see anything in directory X" as an unfinished task, not as evidence of cleanliness.
- **Static-analysis test as the proof:** when feasible, write the static-analysis / coverage test FIRST — it enumerates by definition and finds what no exploratory search surfaced. When the cleanup involves a registry / map / table, the coverage test is the deliverable that proves "every entity is covered" — not the audit narrative.
- **Suspect any "I checked everywhere" claim under 3 grep variants and a subdir walk.** When tempted to declare done, ask: "Have I run every operator form? Have I named every subdirectory I checked? Is there a static check that would catch what I might have missed?"
- **Same family:** ID-rename greps (strings and types alike), and static path-string references that survive a TypeScript rename — all share the shape "string-shaped patterns hide under multiple syntactic forms". Note that a `**/*.ts`-only glob silently excludes `.tsx` (and vice-versa), and tsc will NOT flag a missed READER of a real field — so for any rename/removal/repoint sweep, glob `**/*.{ts,tsx}` or drop the type filter entirely.
