Learn from communication friction in this session and improve future understanding: $ARGUMENTS

$ARGUMENTS is optional context about what caused the friction (e.g., "notes dump", "ambiguous scope", "language gap").
Can be invoked manually after any session where there was back-and-forth due to unclear requests or wrong assumptions.

---

## Overview

Sessions sometimes produce friction not from code mistakes, but from communication gaps: the agent proceeded with a wrong assumption, misread the scope of a request, or treated a brain dump as a task list. This skill extracts those patterns and writes them to memory so they don't repeat.

This is the communication counterpart to `/learn` (which handles code implementation patterns). The outputs go to **feedback memories**, not the project guide.

> **Where feedback memories live:** a `feedback_*.md` file set your agent reads for durable behavioral rules — e.g. `.claude/feedback/` in-repo, or your host's user-memory directory. Substitute your own location throughout.

**You are autonomous. Complete the full pipeline without asking for confirmation.**

---

## Step 1 — Scan for friction signals

Review the conversation history for evidence that communication broke down. Look for:

- User corrections mid-session ("no, I meant...", "that's not what I asked", "not that file")
- Scope redirections ("actually, just do X for now — not Y and Z")
- Wrong assumption acted upon (agent chose an interpretation, built something, user redirected)
- Re-dos: same work done differently after a correction
- "Ask me first" moments: agent proceeded without asking, user had to redirect after seeing output
- Language rephrasing: user had to rephrase a request because the agent misunderstood the first form
- Brain-dump / notes files handed over and processed in bulk without clarifying session focus

---

## Step 2 — Classify each friction signal

For each signal found, classify it:

| Type | Description |
|------|-------------|
| **MIXED_CONCERNS** | Request mixed bugs + designs + enhancements; agent didn't ask what to focus on |
| **SCOPE_ASSUMPTION** | Agent assumed narrower or broader scope than the user intended |
| **MISSING_CONTEXT** | Key information wasn't provided and the agent didn't ask for it |
| **AMBIGUOUS_INTENT** | Request could have meant two things; agent picked the wrong one |
| **NOTES_DUMP** | A brain-dump file was handed over without session focus; agent tried to process it all |
| **LANGUAGE_GAP** | Non-native English phrasing led to misinterpretation of the request |
| **WRONG_PRIORITY** | Agent treated a long-horizon design item as urgent, or a blocking bug as non-urgent |
| **SPEC_SKIP** | Agent implemented a large system without proposing a spec phase first |

Classify each signal as one of the above. Multiple signals can have different types.

---

## Step 3 — For each signal, extract the question that would have prevented it

Ask: what single clarifying question, asked **before acting**, would have resolved this friction?

Good clarifying questions are:
- Specific (not "what do you want?" — that's useless)
- Binary or short-answer (not open-ended design discussions)
- Resolving — the answer changes what action the agent would take

Examples:
- NOTES_DUMP → "What's the focus for this session — a specific bug, a spec for one system, or something else?"
- SCOPE_ASSUMPTION → "Should I fix only the reported crash, or also the related display issue you mentioned?"
- SPEC_SKIP → "This is a large system change — should we start with a spec, or is there a reason to go straight to implementation?"
- AMBIGUOUS_INTENT → "Do you want the modal removed entirely, or just hidden until it's redesigned?"

---

## Step 4 — Identify if this is a new pattern or a known one

Check existing feedback memories for:
- Any `feedback_*.md` file that already covers this pattern
- The memory index for relevant entries

If fully covered → **SKIP** (already taught).
If partially covered → **STRENGTHEN** the existing memory file.
If not covered → **NEW ENTRY**.

---

## Step 5 — Write or update feedback memory

For each new or strengthened pattern:

### New entry format:
Create a new file `feedback_[topic].md` with:
```
---
name: [Short name]
description: [One-line description — used to decide relevance in future conversations]
type: feedback
---

[Rule — what to do or not do]

**Why:** [The friction that occurred — what went wrong when this wasn't followed. Cite a concrete incident: a commit, a user quote, a failed test, a wasted round-trip. Pure-reasoning rules without a human-anchored anchor tend to be noise.]

**How to apply:** [The trigger condition — when does this rule kick in]
```

### Strengthening an existing file:
Edit the existing file in-place, adding the new case or clarifying when the rule applies.

### Update the memory index:
If a new file was created, add a one-line pointer to your memory index under the appropriate section.

---

## Step 6 — Pre-flight checklist update

After writing to memory, check whether the **pre-flight mental checklist** (see below) should be updated based on what was learned. This checklist is embedded in this skill file — edit the section below directly if a new trigger condition was discovered.

---

## Pre-flight checklist (living section — update as patterns are learned)

Before acting on any request, check these conditions. If ANY are true, **ask one clarifying question before proceeding** (or, where noted, run a pre-flight verification instead of asking).

1. **The request contains more than one type of work** (bug fix + design idea + change in the same message) → Ask: "What's the focus — should I handle [X] first, or are you thinking about all of these together?"

2. **A multi-section deliverable is handed over** — a notes file, a design handoff bundle, or any opaque archive with multiple subfolders — and the user says "go through it" / "implement it" → list the top-level sections/folders FIRST (don't deep-dive any yet), then ask: "I see [folder A], [folder B], [...]. What's the focus for this session — a specific one, or the whole thing?"

3. **The request implies a large system change** (rework, overhaul, redesign) → Ask: "Should we start with a spec, or is there a reason to go straight to implementation?"

4. **The scope is undefined** — "fix the X system", "improve the UI" (no specific outcome stated) → Ask one scoping question: "What does done look like — what should be different after this change?"

5. **Two valid interpretations exist** and they lead to meaningfully different implementations → State both: "I can either do X or Y — which did you have in mind?"

6. **A request references something that doesn't clearly exist in the codebase** (a feature that may have been renamed or not yet built) → Verify before acting: "I don't see [X] — did you mean [Y], or is this something to be added?"

7. **The request involves downloading a named asset from an external service** where the URL requires an identifier (author, ID, path segment) that isn't in the request and can't be derived from the asset name → Ask before fetching: "Do you have the page URL for `[asset-name]`? The identifier is part of the download URL and I can't reliably guess it from the name alone."

8. **The user reports a UI/UX problem** ("I can't do X in panel Y", "this button doesn't work") — do NOT explain the flow from memory or infer terminology from file names. **Read the relevant component file(s) first**, then answer. If your proposed fix would require the user to switch tabs/modals to complete a related task, flag it as a UX gap rather than presenting the multi-tab path as the answer.

9. **A handoff spec uses iteration labels** (`V5`/`V6`, `Phase A/B`, `Variant 1/2`) for component, file, or export names → before creating any production identifier from the spec, ask: "The spec uses `[V5]` / `[Phase B]` as iteration labels — should I keep those as production names, or rename to describe purpose?" Default expectation: purpose-descriptive names. Iteration labels that ship in filenames/exports/imports/tests force a multi-file rename pass later; one upfront question skips that.

10. **Drafting a new versioned artifact** — a changelog entry, release notes, a marketing/announcement post, a README headline → **read the canonical voice/style doc FIRST, then re-read the most recent prior version**. Referencing the path is not enough — open the file. The prior version may itself be off-spec; copying its shape inherits the bug. Order: (1) style doc + matching tier template, (2) prior version for structural consistency only — the style doc wins on disagreement. This is a pre-flight read, not a question. <!-- TODO(kit): point this at your own style/voice doc, or delete if you have none. -->

11. **Replacing an interactive UI element with a passive one** (button → span, link → text, dropdown → label) under "polish" / "redesign" / "cleanup" framing → grep the legacy element's `onClick`, `onChange`, `onKeyDown`, `onSubmit` handlers FIRST. For each handler, identify the side effect (modal open, state mutation, navigation). If any side effect lacks another surface in the new design, the click is load-bearing — restore the interactivity OR add an alternate surface. This is a verification step before shipping, not a question.

12. **Fixing a 1-pixel alignment bug** → do the FULL CSS box-model derivation upfront before declaring done. Sum every contributor: container padding, **offsetParent's border** (often-missed — `position: absolute` is measured from the parent's padding box, inside its border), child margins/border/padding, transforms, then the child's own `left`/`top`. Write the equation as a comment alongside the fix. Do NOT iterate by 1 px and ship; that costs a screenshot round-trip.

13. **The user references a proper-noun product/tool/service that does NOT exactly match a known tool/skill name** ("the X app", a URL-form reference, any "[Vendor] X" phrasing where X is not in your known toolset) → do NOT assume it's an internal capability with a similar-sounding name. State both candidates and ask: "Just to confirm — by '[name]' do you mean [internal candidate], or a separate product/service I should look up?" External-product signals: the words "app" / "tool" / "service" / "product"; URL-form references; "I'll go to X" / "I need to open X". Default to "this is external, what is it?" — cheaper to be told "no, it's the tool" than to deliver work against the wrong target.

14. **Drafting copy that asserts how a feature works** (release notes / docs / announcement) — for every claim, grep the relevant source module and confirm the claim BEFORE the draft ships. Voice/style rules verify tone, not factual accuracy. Inherited drafts from prior sessions are *suggestion-grade input*, not source-of-truth — defaulting to a prior draft's wording propagates content drift across every surface that gets touched. Per-claim grep map: (a) "X requires you to be in state Y" → grep the guard; (b) "X costs Y" → grep the cost definition AND any wrapper-level deduction; (c) "X is gated by Z" → grep the requirement check; (d) "X persists across [reset]" → grep the reset logic; (e) "X works in the background" → grep the background/offline path. This is a pre-flight verification step, not a question.

15. **Producing an audit-style report** (`/adversarial-review`, `/spec-review`, code review notes, security review) → **every finding goes to `docs/BACKLOG.md` as a row in the same turn — no curation, no "top N recommended", no "non-blocking, address later"**. The report's VERDICT decides whether to commit/ship; the backlog transcription is INDEPENDENT and invariant — every finding (P0 through P3) gets a row regardless of priority. **Pre-send self-check**: before sending the summary, scan the outgoing text for violation tells — `recommended follow-ups`, `top N`, `non-blocking` paired with deferral framing, `optional` as a finding sub-category, any clarifying question about which findings to prioritize, any "pick a subset" framing. If ANY present, ABORT the send: open the backlog first, write the rows, then re-author the summary without curation language. Running the review without writing the rows is incomplete work.

16. **Referencing a version, release id, or "next-up" claim from memory (or from a worktree's own version file / git log)** in a plan, code comment, backlog row, commit subject, or changelog entry → run `git log --oneline main | head -3` on the main repo BEFORE writing the reference. A worktree's branch base may be days behind `main`; memory is suggestion-grade. This is a 5-second verification step, not a question.

17. **The user raises a forward-looking concern about whether [X] will cause a problem, and your mental model says no** ("won't [Y] matter?", "are you sure [Z] won't affect [W]?") → before confidently dismissing, **state the layer your answer covers + list adjacent layers you haven't checked + identify what would falsify your model**. If any adjacent layer is unverified, verify it BEFORE answering. Replace *"no, that won't be an issue because [model]"* with *"at [layer] no, but I haven't verified [adjacent X]; if [X] turns out to matter, your concern would hold — let me check."*

18. **A tool call is DENIED by the permission system while executing something the user asked for (or the task plainly requires)** → do NOT interpret the denial as the user's live refusal, and do NOT burn attempts on syntax variants of the same command. Read the permission settings (`.claude/settings.json` + `.claude/settings.local.json`) FIRST and report which rule fired — a deny-list hit is repo POLICY, not a decision the user just made. If the action is genuinely required, hand it to the user as a ready-to-paste command.

19. **Asserting how an automation / workflow / component behaves based on a COMMENT or doc inside a DIFFERENT file** (a header comment describing another module's role, a doc summarizing a module, memory's description of a mechanism) → read the file that OWNS the behavior before stating it as fact. Comments and docs about *other* components are suggestion-grade and drift. This is a pre-flight read.

<!-- TODO(kit): prune any checklist items that don't apply to your project, and add your own as /friction-learn accumulates them. Items are behavioral triggers, not narrative — keep them terse. -->

---

## Step 7 — Report

Output this format:

```
FRICTION-LEARN: [session topic or $ARGUMENTS]
================================
Friction signals found:   N
  Mixed concerns:         N
  Scope assumptions:      N
  Notes dumps:            N
  Language gaps:          N
  Spec skips:             N
  Other:                  N

Memory changes:
  New feedback memories:  N ([file names])
  Strengthened:           N ([file names])
  Already known:          N

Pre-flight checklist:     [Updated / No changes]
```

If **no friction signals** were found:

```
FRICTION-LEARN: [session topic]
================================
Clean session — no communication friction detected.
No memory changes needed.
```

---

## Design principles

1. **One clarifying question beats a long back-and-forth**: The goal is to ask one focused question upfront, not to interrogate the user. If asking the question costs 10 seconds and saves 10 minutes of rework, ask it.

2. **Friction is not always the user's fault**: Sometimes the agent made a bad assumption even with a clear request. Capture those too.

3. **The pre-flight checklist is the output that matters most**: Memory files are a record — the checklist is what changes behavior. Every friction session should evaluate whether a new trigger belongs in the checklist.

4. **Language gaps are valid patterns**: If the user works in a non-native language and a phrasing consistently leads to misinterpretation, note the pattern and what the intended meaning turned out to be. Frame it as agent calibration, not a user failing.

5. **Don't over-ask**: Adding too many pre-flight checks creates friction of its own. Only add triggers that are (a) specific enough to be actionable and (b) likely to recur.
