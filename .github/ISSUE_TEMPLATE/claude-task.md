---
name: Claude Task
about: A scoped work item that an autonomous Claude agent can pick up via the `claude-ready` label
title: '[Task] '
labels: ['claude-task']
assignees: ''
---

<!--
  This template is the contract between you and the autonomous Claude agent.
  The agent reads the THREE sections below as its spec stub and implements against the Approach.
  If any section is missing or empty, the agent refuses and comments back asking for it.

  When this task is ready for Claude to pick up: add the `claude-ready` label.
  Also add ONE priority label (P1 / P2 / P3) and ONE tier label (tier:trivial / tier:standard).
  Optionally add a domain label (domain:*) to route it.
  Cross-cutting work (spans 3+ modules, new subsystem, data/schema migration) is NOT
  supported here — handle it in an interactive session instead.
-->

## Problem

<!-- One line. What's wrong, what's missing, or what's the user-visible gap? -->



## Approach

<!--
  1-2 lines. How will this be fixed? Reference file paths if relevant.
  This becomes the agent's contract — it MUST stay within this scope.
  If the work needs to expand mid-flight, the agent stops and asks via an Issue comment.
-->



## Verification

<!--
  One line. How will we know the fix worked? Make it falsifiable.
  Examples: "npm test passes", "no error appears when X", "endpoint returns 200 for Y",
  "the symptom in the linked issue no longer reproduces",
  "screenshot at viewport 1440px shows Y".
-->



## Tier

<!-- Check one. Cross-cutting is NOT supported by the autonomous flow — promote those to a manual session. -->

- [ ] **Trivial** — &lt; 50 LOC, no new abstraction, no new data, no migration
- [ ] **Standard** — single module or single component, no cross-cutting, no new subsystem

## Priority

<!-- Check one. P0 is NOT supported by the autonomous flow — handle interactively. -->

- [ ] **P1** — high (blocking polish, real user friction)
- [ ] **P2** — medium (visible improvement, recurrence-prone)
- [ ] **P3** — low (nice-to-have, drift cleanup)

## Backlog row link

<!-- TODO(kit): point this at wherever you track backlog rows (e.g. a BACKLOG.md anchor or row ID). -->

Row #
