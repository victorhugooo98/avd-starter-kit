# Gotcha outcomes

Per-gotcha record written by `/learn` (Steps 2b and 3). One section per gotcha, numbered as in
the project guide's `## Common Gotchas`. The guide keeps the rule short; this file keeps the
evidence: what the rule predicts, what kind of fact it is, and every time it failed to prevent
its mistake.

Section shape:

```
## N. <gotcha title>

**Predicts:** <what stops happening if the rule works>
**Kind:** project-fact | harness-behavior | model-behavior (<model ID at origin>)
**Mechanism:** <path of the writer that enforces it, once it has one>

### Outcomes
- YYYY-MM-DD · missed · <SHA/session> · <what recurred>
- YYYY-MM-DD · fired · <SHA/session> · <what it caught before commit>
- YYYY-MM-DD · closed · — · <why no mechanism is possible>
```

Two `missed` lines since the last `closed` line, with no `**Mechanism:**`, is a failure state:
`/learn` must resolve it in the same session. A `closed` line ends that escalation, never the
gotcha.

<!-- TODO(kit): sections appear as /learn creates them. Do not pre-populate. -->
