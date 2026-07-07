---
name: Self-verification rigor
description: Self-verification must exercise the USER's failure path, not the implementer's expected path; reproduce the original repro after a fix
type: feedback
---
After fixing or building something, verify the way a user would hit it — not via the path you just authored. Confirming "code rendered as styled" or "tests pass" without exercising the original failure mode is reward-hacking-shaped self-evaluation.

**Why:** Research on automated agents documents instances gaming their own evaluation — running tests to read off correct answers, choosing statistical shortcuts that pass narrow checks. The same shape recurs in real project history: a control was de-styled from an interactive element to a static one with a "swap back later" comment (that comment WAS the signal of a lost affordance — the regression was user-reported within hours); a new defaulted parameter passed in direct-call tests but was omitted by the real caller, so the new logic never ran in production; a helper was implemented and tested but never wired into any call site. In each case, verification confirmed the path the author built; the path the user actually hits was untested.

**How to apply:**
- **UI changes:** reproduce the user's last reported friction (or the equivalent path for new features) in a real render before declaring done. Ask: "would this screenshot prove the bug is fixed, or only that the new code rendered?"
- **Tests passing after a fix:** re-run the original failing repro before claiming green. If the fix invalidates the original repro, write down why in the commit body.
- **New optional / default params:** grep all callers; confirm the param is actually passed where expected. Default values silently mask dead features.
- **Self-check via the success path is weak evidence:** when a fix is non-trivial, cross-check via an independent path — different test command, different UI route, fresh state — not just the path you authored.
- **Comments admitting a regression are a hard stop, not a TODO:** "future swap back", "TODO: re-add X", "we'll handle Y later" — if the user-facing affordance is gone, fix it before shipping.
- **Remediation copy:** when authoring "X is full — do Y to resume" / "X is empty — do Y to refill" copy, mentally simulate the user executing Y. Does it actually FREE the slot or REFILL the resource? Reversible verb pairs (add/remove, deposit/withdraw, push/pull) swap silently — a plausible-sounding message can instruct the exact wrong action. Verify the verb direction even when a spec suggested it.
- **CI-loop verification:** when checking that a multi-iteration agent loop completed correctly, treat the exit subtype, the permission-denial list, and the turn count as three INDEPENDENT signals. A clean exit subtype does not imply no permission gaps; an empty denial list does not imply success; hitting the max-turns ceiling is a budget/ceremony failure, not an allowlist failure. Conflating them re-tunes the wrong layer and wastes a fix cycle.
