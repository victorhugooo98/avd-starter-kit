---
name: Adversarial review discipline
description: Run an independent adversarial review before committing logic-heavy work; verify wiring (call sites in the engine/pipeline/action handlers); log every finding (P0–P3) to BACKLOG — no curation
type: feedback
---
Adversarial review is the high-yield filter in this project's methodology — a large share of failure modes are caught only by adversarial review, not by tsc, lint, or test runs. Treat it as a primary filter, not a final-gate option.

This rule consolidates three disciplines around adversarial review.

## 1. Mandatory before commit on logic-heavy / multi-agent work

After any change that spans integration boundaries — especially anything produced by a `/team` (multi-agent) session — run `/adversarial-review` BEFORE committing, not before release. Running it last means failures ship and require a follow-up patch; running it pre-commit means failures get fixed in the same diff.

**Why:** Teams and multi-file changes create blind spots at integration boundaries that no single author owns. Code that passes lint, types, and the full test suite routinely still contains semantic gaps at those boundaries — a value written in the wrong shape by a file outside every author's declared scope, an existing method that silently violates a new invariant, a counter that counts the wrong thing, a helper that is fully implemented and tested but never wired into any call site (dead code), or a public interface that wasn't updated (forcing loose casts in consumers). Mechanical passes (tsc, grep) catch the missing-wire gaps; adversarial review catches the semantic ones. Both are needed.

**How to apply:** The lead's integration pass catches mechanical gaps (tsc, grep for dead code). The adversarial review catches semantic gaps (counting wrong things, invariant violations in existing methods). Skip adversarial review only for pure data-only changes where a data-validation pass suffices.

## 2. Must verify wiring (call sites)

The "new abstraction never called" check must extend beyond pure utilities to include state/model methods, engine/pipeline wiring, and action-handler integration.

**Why:** Types + tests passing ≠ feature working. Functions that were built, tested, and never called in production are a recurring failure — the adversarial review either wasn't run or didn't check for zero call sites.

**How to apply:** After any wave/feature completion, before declaring "done":

1. Grep every new utility/method name across the engine/pipeline, the background/offline path, and the action handlers.
2. If a function has zero call sites in those files, it's dead code — flag as BLOCK.
3. Verify the primary AND the mirrored (background/offline) paths both use the new system.
4. No feature is "done" until all execution paths + UI are wired.

## 3. Findings (P0–P3) → BACKLOG (no curation)

All findings from `/adversarial-review` must be added as individual rows in `BACKLOG.md`. Even P3 findings. The one exception is findings fixed inline during the same session — those go in the commit message, not BACKLOG.

**Why:** Findings tracked as actionable work items survive the conversation. Findings noted only in the review report get forgotten — and resurface sessions later as recurring user-reported bugs. Separately: the review's VERDICT (PASS / PASS WITH NOTES / BLOCK) decides whether to ship the commit; the BACKLOG transcription is INDEPENDENT — every finding gets a row, regardless of verdict or priority. Do NOT end a review with "top three recommended follow-ups", "P2/P3 are non-blocking", "optional", or any framing that invites the user to pick a subset. That curation language quietly transfers ownership to the user; the policy is the opposite — every finding must trace to a closing row.

**How to apply (procedural — same turn as the report):**
0. **Pre-send self-check**: before sending an adversarial-review summary, scan the outgoing text for violation tells: `recommended follow-ups`, `top N` / `top three`, `non-blocking` with deferral framing, `optional` as a finding sub-category, `address before bundling`, `nice-to-have`, any question asking which findings to prioritize, any "pick a subset" framing. If ANY are present, ABORT the send: write the BACKLOG rows first, then re-author the summary without curation language.
1. Produce the report (verdict + finding list).
2. **Immediately, same turn, without waiting for user direction**: open `BACKLOG.md`, find the highest existing ID, add a row for every finding. Merge findings only when ONE fix literally addresses multiple findings — and document the merge in the row's notes.
3. Commit the BACKLOG additions as a separate `docs(backlog): <feature> adversarial review — N follow-up rows` commit. Running adversarial review without writing the rows is incomplete work.
4. Only after step 3 may the report's verdict text be considered "delivered."

The shipping decision (commit? release?) is decoupled — that's what the verdict is for. The tracking decision (does this finding get a row?) is invariant: yes, always, every one.

## Also: adversarial review cannot be marked done without actually running it

`/adversarial-review` MUST be a separate, fresh-agent invocation, not self-attestation in a PR body. A review summary written by the same context that wrote the code is not an independent check — it is fiction. Verify: (a) fresh agent, (b) P0–P3 findings with file:line refs, (c) P0/P1 fixed pre-commit.
