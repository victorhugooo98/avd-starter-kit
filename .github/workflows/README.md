# AVD Starter Kit — GitHub Automation

A game-agnostic starter kit for an **autonomous, adversarially-reviewed development
loop** driven by Claude Code Actions. A human labels a GitHub Issue `claude-ready`; a
bounded worker implements it on an isolated branch, self-reviews adversarially, and opens
a PR that a second Claude reviews — all behind concurrency, daily-spend, and kill-switch
guards that **fail closed**.

Assumed stack: **TypeScript + Node** (`npm ci` / `npm run lint` / `npm run build` /
`npm test`). Adjust the `ci.yml` commands if yours differ.

> Search the tree for `# TODO(kit)` — every spot a human must set a secret, variable, or
> value is marked. The worker's behavioral contract lives at
> `.claude/routines/autonomous-backlog.md` (author it for your project — the workflows
> reference it but do not ship it).

---

## What's in the kit

| Workflow | Trigger | Purpose |
|----------|---------|---------|
| `claude-autonomous.yml` | `issues: labeled` (claude-ready) · `workflow_dispatch` | Gate (kill switch · concurrency cap · daily ceiling · fail-closed) + work job that implements the Issue and opens a PR. |
| `claude-mention.yml` | `@claude` in issue/PR comment or new issue body | Ad-hoc requests + follow-up iterations. Strict mention regex gate. |
| `claude-code-review.yml` | `pull_request` | Second-Claude PR review (correctness, migrations, tests, security, spec adherence). |
| `verify-adversarial.yml` | `pull_request` (worker PRs only) | Enforces that the PR body carries a parseable P0/P1/P2/P3 adversarial-review summary, P0=0, and no lockfile churn. |
| `ci.yml` | `pull_request` · `merge_group` | Lint · Build · Test + repo-hygiene (parser harness · required-labels assertion). |
| `claude-capacity-pump.yml` | `pull_request: closed` · daily cron · `workflow_dispatch` | Re-fires the oldest queued `claude-ready` Issue when a concurrency slot frees. |
| `cleanup-claude-labels.yml` | `pull_request: closed` | Strips claude-* labels from linked Issues on PR close. |
| `reap-stale-implementing.yml` | 6h cron · `workflow_dispatch` | Swaps `claude-implementing` → `claude-blocked` on Issues stuck > 3h with no open PR (crash recovery). |
| `scripts/parse-adversarial-body.sh` | — | Offline-testable PR-body parser used by `verify-adversarial.yml`. |

---

## Setup

### 1. Repository secrets

| Secret | Required | Notes |
|--------|----------|-------|
| `CLAUDE_CODE_OAUTH_TOKEN` | Yes (or use an API key) | Bills against a Claude Pro/Max subscription. Generate locally with `claude setup-token`. |
| `ANTHROPIC_API_KEY` | Alternative | If you prefer API-credit billing, swap the `claude_code_oauth_token:` line in each workflow for `anthropic_api_key: ${{ secrets.ANTHROPIC_API_KEY }}`. |
| `GITHUB_TOKEN` | Auto-provided | GitHub injects this; no action needed. Workflows request the minimal `permissions:` they use. |

`id-token: write` (OIDC) is already set on the jobs that call `claude-code-action` — leave it.

### 2. Repository variables (Settings → Secrets and variables → Actions → Variables)

| Variable | Default if unset | Purpose |
|----------|------------------|---------|
| `WORKER_CONCURRENCY` | `2` | Max in-flight worker units (open worker PRs ∪ `claude-implementing` Issues). |
| `WORKER_DAILY_MAX` | `15` | Max worker PRs created per UTC day (cost backstop). |
| `WORKER_AUTOMERGE` | *(off)* | Set to the literal string `true` only if you install an automerge-guard workflow (advanced extra — not in this kit). Otherwise the `claude-automerge-ok` label is inert. |
| `AUTOMATION_PAUSED` | *(off)* | Global kill switch. Set to `true` to halt every gated workflow immediately. |

### 3. Labels that must exist

`ci.yml`'s hygiene job asserts these exist; workflows and the worker contract reference
them. Create any that are missing (`gh label create "<name>"`):

```
claude-ready  claude-implementing  claude-blocked  claude-automerge-ok
tier:trivial  tier:standard  tier:cross-cutting  tier:dep-bump
P0  P1  P2  P3
domain:store  domain:ui  domain:data  domain:engine  domain:tests  domain:meta  domain:migration
```

- **Lifecycle labels**: `claude-ready` (human-gated trigger), `claude-implementing`
  (single-flight claim), `claude-blocked` (needs human triage), `claude-automerge-ok`.
- **Tier**: worker only takes `tier:trivial` / `tier:standard`; `tier:cross-cutting` is
  human-only. `tier:dep-bump` is the lockfile-churn escape valve for `verify-adversarial.yml`.
- **Priority**: `P0`–`P3`. Worker refuses `P0`.
- **Domain**: `domain:*` drives the collision check (two in-flight Issues sharing a domain
  serialize; `domain:migration` always serializes). Rename these to match your codebase.

### 4. Author the worker contract

Write `.claude/routines/autonomous-backlog.md` — the phased contract the worker reads and
executes (eligibility gate, spec-stub requirement, implement, `npm` gates, adversarial
self-review, commit/PR templates containing the parseable `P0: N  P1: N  P2: N  P3: N`
line, and the closing Issue comment). The workflows inject event context and budget rules
but delegate the *how* to this file. Also provide your project `CLAUDE.md` and any
`.claude/settings.json` allowlist (the action force-restores these from `origin/main` each
run so PR heads can't widen permissions).

### 5. (Optional) Merge queue

`ci.yml` and `verify-adversarial.yml` already trigger on `merge_group`, so enabling a
GitHub merge queue on `main` works without edits.

---

## Guardrails baked in

- **Fail-closed gate** — any `gh` read error in `claude-autonomous.yml` defers the Issue
  rather than over-parallelizing or over-spending.
- **`bypassPermissions` + hard denies** — the SDK doesn't reliably apply the settings.json
  allowlist to Bash in headless mode, so jobs run `--permission-mode bypassPermissions`
  with irreversible ops (`git push origin main`, `--force`, `reset --hard`, `stash`,
  `rm -rf`, `AskUserQuestion`) blocked via `--disallowedTools` (deny wins under bypass).
- **`allowed_bots`** — lets bot-pushed `synchronize` events (from the worker/mention bot)
  re-trigger review without tripping the non-human-actor gate.
- **Kill switch everywhere** — every gated workflow checks `AUTOMATION_PAUSED`.
- **Model pin** — jobs pin `--model claude-opus-4-8`; change it (or drop the line to ride
  the action default) at each `# TODO(kit)` marker.

---

## Not included (advanced extras in the source project)

The project this kit was extracted from also runs, but this kit deliberately omits:
**deploy** (product publish), **oidc-staleness-check** (recover PRs predating an OIDC
workflow change), **claude-promote** (auto-draft new worker Issues from a backlog), and
**automerge-guard** (server-side re-validation that actually enables GitHub auto-merge for
`claude-automerge-ok` PRs). Also not shipped: the parser test harness
`.github/scripts/test-adv-parser.sh`, an offline test of every PR-body shape
`parse-adversarial-body.sh` must handle. `ci.yml` does not call it (removed for this kit);
add your own harness at that path and wire a CI step if you want that coverage.
