<!--
  This PR template is required for ALL PRs — human-authored or Claude-authored.
  When the autonomous agent opens a PR, it copies the spec stub from the originating Issue verbatim
  into the three sections below. The Adversarial Summary + Tests Log are filled in by the agent
  before push. If you're a human opening a PR, fill them in yourself — that IS the AVD strengthening.
-->

## Problem

<!-- One line — what was wrong / missing. -->



## Approach

<!-- 1-2 lines — how the diff fixes it. -->



## Verification

<!-- One line — how we know it worked. Commands run, screenshots captured, etc. -->



## Adversarial Review Summary

<!--
  Required for every PR. Counts at minimum. Adversarial review MUST actually run
  as a separate pass (a fresh reviewer/agent) — self-attestation is not enough.
  Paste the verdict line + counts:

    Verdict: PASS / PASS WITH NOTES / BLOCK
    P0: 0  P1: 0  P2: 0  P3: 0

  If P2/P3 findings exist, they MUST already be filed as new backlog rows or follow-up Issues,
  in the SAME diff that introduces the finding.
-->

```
Verdict: 
P0: 0  P1: 0  P2: 0  P3: 0
```

## Tests Log

<!--
  Paste the bottom line of `npm test` (or the exact passing count) and confirm `npm run build` clean.
  Example:
    npm test: 5417 passing
    npm run build: clean (tsc + vite)
-->

```
npm test: 
npm run build: 
```

## Closes

<!-- Closes #N (the originating Issue). For human-authored PRs without an Issue, drop this section. -->

Closes #
