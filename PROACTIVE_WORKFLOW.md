# Proactive Agent Workflow — Maintenance Guide

How the YourApp development loop runs when the maintainer is "on the loop, not on the
keyboard." Companion to [CLAUDE.md](CLAUDE.md) (the contract every agent reads) and
[`.claude/routines/autonomous-backlog.md`](.claude/routines/autonomous-backlog.md) (the
autonomous worker prompt).

<!-- TODO(kit): replace YourApp / YOUR_ORG / your-app throughout. -->

## Naming

The autonomous worker has one name, a few aliases:

- **the worker** — the descriptive shorthand. Use in plans and conversation.
- **"the Routine"** — the technical/internal term. Reflects the scheduling primitive that
  runs the worker. Use in worker-contract docs and lessons-log entries.
- **`claude-code-action@v1`** — the GitHub Actions invocation path (an alternative to a
  scheduled Routine when subscription quota runs short). Use only when discussing CI
  workflow files.

`@claude` mentions in PRs/Issues fire a *separate* workflow (an ad-hoc handler with the same
agent loaded behind it) — that's NOT the scheduled worker. Don't conflate them.

## The loop in one diagram

```
BACKLOG.md (the durable record)
   │
   │  human promotes 1-3 rows / session
   ▼
GitHub Issue (claude-task template + spec stub + claude-ready label)
   │
   │  scheduled Routine (cron) OR @claude mention triggers
   ▼
Worker clones repo, reads CLAUDE.md + .claude/feedback/* + Issue spec stub
   │
   │  Implements → tests → /adversarial-review → commit → push claude/* branch
   ▼
Pull Request opened (body = spec stub + adversarial summary + tests log)
   │
   │  auto-review workflow runs on PR open
   ▼
Human reviews PR → merge OR @claude comment for iteration
   │
   │  deploy workflow fires on merge to main (if configured)
   ▼
Build published
```

## Who does what

### Human role (the loop)

- **Theme-set** — open each session with a one-phrase intent ("polish the UI", "close out
  subsystem X").
- **Triage BACKLOG** — promote rows to GitHub Issues using
  `.github/ISSUE_TEMPLATE/claude-task.md`. Author the 3-line spec stub (Problem / Approach /
  Verification). Add `claude-ready` + one priority label (`P1`/`P2`/`P3`) + one tier label
  (`tier:trivial`/`tier:standard`). Promote ONLY rows the worker can actually work (P1–P3,
  trivial/standard — no core-pipeline, workflow-YAML, migration, or cross-cutting work): if
  the Issue body would need an "INTERACTIVE-ONLY" marker, it isn't an Issue — leave it in
  BACKLOG.md for an interactive session.
- **Review PRs** — an auto-review workflow posts a review on every PR. Skim it, then look at
  the PR body's spec stub, adversarial summary, and tests log. Merge or comment for
  iteration.
- **Comment `@claude`** for ad-hoc work that doesn't fit the structured flow.
- **Merge** — the human is the only one who merges to `main`. The worker NEVER pushes to
  `main`.
- **Quarterly health check** — see "Health checks" below.

### Autonomous worker role

- Picks the top `claude-ready` Issue (excluding `P0`, `tier:cross-cutting`,
  `claude-implementing`, `claude-blocked`). The `claude-blocked` label is the worker's own
  HALT signal — every HALT branch (spec-stub refusal, mid-run scope expansion, can't-fix
  block, build failure beyond Approach, dirty working tree, P1 self-deferral) swaps
  `claude-implementing` → `claude-blocked`.
- Reads CLAUDE.md + `.claude/feedback/` + the Issue spec stub.
- Implements **strictly within the Approach**. HALTs if scope expansion is required.
- Runs the full test suite + build + `/adversarial-review`.
- Files every P2/P3 finding to BACKLOG.md.
- Opens a PR on a `claude/issue-<N>-<slug>` branch.
- Comments on the Issue with the PR number.
- HALTs gracefully on a dirty working tree, a malformed spec stub, a block that can't be
  fixed in scope, or a build/test failure it can't fix in scope. Never silently expands
  scope.

### What stays off the autonomous worker's plate

- New subsystems — interactive session with `/mechanic-spec`.
- Persisted-state migrations — interactive only; too risky for autonomous flight.
- Any player-/user-facing voice copy — voice belongs to the human.
- Retiring any user-facing feature — interactive only.
- Anything labeled `tier:cross-cutting` or `P0`.

## Worker tuning knobs (environment variables)

The worker reads a few environment variables to bound its behavior. Set them in the Routine
environment or the workflow `env:` block.

| Variable | Purpose |
|----------|---------|
| `WORKER_CONCURRENCY` | Max Issues the worker processes per run |
| `WORKER_DAILY_MAX` | Hard cap on Issues per calendar day |
| `WORKER_AUTOMERGE` | Whether the worker may enable auto-merge on its PRs (default off) |
| `AUTOMATION_PAUSED` | Global kill-switch — when set, the worker exits immediately without picking an Issue |

<!-- TODO(kit): wire these into your routine prompt / workflow. Keep AUTOMATION_PAUSED as
     the single documented kill-switch. -->

## Setup steps (one-time)

These are documentation pointers — the actual setup is done by the human via the CLI / web
UI.

### 1. Scheduled Routine (primary autonomous path)

Open your agent CLI in the project root and run the scheduling command. Configure:

- **Repository**: `YOUR_ORG/your-app`
- **Schedule**: weekday mornings, e.g. `0 9 * * 1-5` UTC (respect your platform's minimum
  interval)
- **Prompt**: point it at the worker contract — *"Execute the instructions in
  `.claude/routines/autonomous-backlog.md` against the repo at the current working
  directory."*
- **Environment**: set the worker tuning knobs above as needed

The Routine clones the repo each run, so the worker prompt + CLAUDE.md + `.claude/feedback/*`
are all available.

### 2. @claude mention workflow

Commit a `.github/workflows/*.yml` that triggers on issue/PR comments containing `@claude`.
No further setup needed once it's on `main`.

### 2a. Setting up a new @claude-style workflow from scratch

When spinning up an additional @claude-style workflow (label-trigger automation, scheduled
review, custom mention surface), copy an existing workflow as the starting shape, then verify
each item below. Missing any one silently fails the action in a different way each iteration;
together they form the minimum-viable `.yml` shape.

1. **`id-token: write` in the workflow's `permissions:` block** — required for OIDC
   token-exchange. Without it the run fails on turn 1 with `Failed to get OIDC token`.
2. **`allowed_bots: <login>` on the action's `with:` block — ONLY when
   `pull_request: synchronize` is in the trigger set.** Needed so the bot's own push to a PR
   branch can re-trigger review. Use the specific bot login, not `*` (which would also admit
   dependabot/renovate without an explicit opt-in).
3. **`claude_args: --max-turns 60`** for iteration workflows that read + edit + test + commit
   + push + comment. The default is insufficient: ~10 turns are eaten by ceremony before
   productive work begins. Review-only workflows that just read + comment can use 25–30. For
   multiple `claude_args` flags, use the block-scalar `claude_args: |` form (one flag per
   line).
4. **A custom `prompt:` field disables auto-context injection.** The agent receives ONLY the
   literal text in `prompt:` — no PR number, comment ID, or event type by default. Inject
   them explicitly: `REPO: ${{ github.repository }}`, `EVENT: ${{ github.event_name }}`,
   `NUMBER: ${{ github.event.issue.number || github.event.pull_request.number }}`, and the
   comment ID. Point the agent at
   `gh api repos/${{ github.repository }}/issues/comments/${{ github.event.comment.id }}` to
   read the comment body.
5. **Mandate a final `gh pr comment $NUMBER --repo $REPO --body "…"` (or `gh issue comment`)
   BEFORE the agent ends.** The SDK's `result.text` does NOT auto-mirror to GitHub — without
   an explicit call the run ends "success" with no user-visible comment.
6. **Ban interactive-question tools** via `.claude/settings.json`'s `deny` array AND in the
   prompt's unattended-CI section. In CI there's no human to escalate to. Also tell the agent
   to skip task-list ceremony and conversational narration between tool calls.
7. **Restore `.claude/` after any branch checkout.** IMMEDIATELY after `git checkout <branch>`,
   run `git checkout origin/main -- .claude/ CLAUDE.md .husky`. The action's setup
   force-restores those paths from `origin/main` for security, but a subsequent branch
   checkout silently overwrites them with the PR branch's versions, regressing the SDK
   allowlist mid-run.
8. **Explicit-path `git add` only — never `git add .` / `git add -A`.** The per-run `.claude/`
   force-restore plus any lockfile churn from the test run would otherwise land in the commit.
   Stage specific paths and confirm with `git diff --cached` before committing.

Companion facts: workflow-YAML changes must land on `main` first or the OIDC validator
rejects PR branches predating the change; `.claude/settings.json` auto-loads from the
`project` settingSource (a `--settings <path>` via `claude_args` is silently ignored on the
SDK path); a `contains()` substring gate on `@claude` fires on prose mentions — use a
strict-regex gate job instead.

### 2b. New workflow setup checklist (paste-friendly)

Quick-reference companion to §2a. When adding any new `claude-code-action@v1` workflow, the
THREE fields below silently fail the run in a different way each iteration if missed. Treat
this as a pre-merge checklist.

- **`id-token: write`** under `permissions:` — OIDC token-exchange. Missing =
  `Failed to get OIDC token` on turn 1.
- **`allowed_bots: <login>`** under `with:` — required when `pull_request: synchronize` is in
  the trigger set. Use the specific login, not `*`.
- **`claude_args: --max-turns N`** sized to the task — `60+` for iteration workflows,
  `25–30` for review-only.

Paste-friendly minimal shape:

```yaml
jobs:
  run-claude:
    runs-on: ubuntu-latest
    permissions:
      contents: write
      issues: write
      pull-requests: write
      id-token: write  # OIDC token-exchange
    steps:
      - uses: actions/checkout@v4
      - uses: anthropics/claude-code-action@v1
        with:
          claude_code_oauth_token: ${{ secrets.CLAUDE_CODE_OAUTH_TOKEN }}
          # allowed_bots: claude  # uncomment if "on:" includes pull_request: synchronize
          claude_args: --max-turns 60  # 60+ for iteration, 25-30 for review-only
          prompt: |
            # inject context explicitly (REPO/EVENT/NUMBER/COMMENT ID);
            # mandate a final gh pr comment; ban interactive-question tools;
            # first agent step after any branch checkout:
            #   git checkout origin/main -- .claude/ CLAUDE.md .husky
            ...
```

### 3. OAuth token secret

`claude-code-action@v1` runs against your Claude subscription via an OAuth token, NOT a raw
API key (which bills against credits). Generate the token locally with `claude setup-token`,
then add it as the repo secret `CLAUDE_CODE_OAUTH_TOKEN`. All the workflows read this secret.

### 4. (Optional) GitHub Actions autonomous worker — fallback if Routine quota is a problem

If subscription quota (shared with interactive sessions) becomes constraining, promote the
autonomous flow to GitHub Actions: copy `.claude/routines/autonomous-backlog.md` content into
a new workflow's `prompt:` input, trigger on `issues.labeled` (filter on `claude-ready`) or
`schedule: cron`. GitHub Actions has its own quota (free for public repos; a monthly minute
budget for private).

### 5. Helper to promote BACKLOG rows into Issues

Bulk-promoting BACKLOG rows to GitHub Issues with hand-written spec stubs is a chore. A saved
goal/condition can handle the boilerplate:

1. Reads CLAUDE.md + `.claude/feedback/*` + BACKLOG.md.
2. Filters Not-Started rows by autonomous-safety criteria (P1/P2/P3, trivial/standard tier,
   has a concrete fix pointer, no NEEDS-ASK markers, not already in an open Issue).
3. Drafts the Issue body with Problem / Approach / Verification from the row's Notes.
4. Creates up to a handful of Issues per run with `P*` + `tier:*` labels — but **deliberately
   omits** `claude-ready` so the human gates each draft.

The human then skims each draft, fixes the spec stub if the draft is weak, and adds
`claude-ready` only to the ones they bless. The worker only picks up labeled Issues — the
unlabeled drafts sit safely in triage.

## Maintenance protocol

### On every PR the worker opens

1. The auto-review workflow runs. Posts a review comment on the PR.
2. Skim the auto-review. Look at the PR body — the spec stub + adversarial summary + tests
   log are the at-a-glance signal.
3. **Merge** if the PR matches the Approach and the adversarial review is PASS (or PASS WITH
   NOTES + you accept the noted findings).
4. **Comment `@claude <ask>`** for iteration. The mention workflow picks up your comment, the
   agent makes the change and pushes to the same branch, the review re-runs.
5. **Close without merge** if the work missed the spec stub's intent. Comment WHY so the
   worker doesn't repeat the mistake (and consider tightening the relevant `.claude/feedback/`
   file in a follow-up).

### When new gotchas surface in the worker's lessons-log

1. The worker appends to `.claude/lessons/log.md` when it surfaces a new failure mode.
2. The lessons-log entry lands as part of the PR's diff. On merge, it lands in `main`.
3. Periodically (weekly is fine), the human reads `.claude/lessons/log.md` and harvests
   anything worth promoting from lessons → CLAUDE.md's `## Common Gotchas` section.

### When local memory drifts vs repo `.claude/feedback/`

If you update a `.claude/feedback/<file>.md` directly in a session (without a PR), your local
memory index may point at the same file in BOTH the repo and your personal directory.
Reconcile one of two ways:

- **Treat repo as source of truth (recommended)**: delete the personal-directory copies; keep
  the index pointing at `.claude/feedback/`.
- **Treat personal as an iteration scratchpad**: keep both, iterate personally, copy into
  `.claude/feedback/` in the next PR; run a periodic diff to catch drift.

The worker only sees `.claude/feedback/`, so local edits don't reach autonomous runs until
they're committed.

## Health checks

### Per-PR (immediate)

- Did the PR body include the spec stub verbatim? If no, the worker is drifting from the
  contract — investigate.
- Did `/adversarial-review` actually run? Look for the `P0: N P1: N P2: N P3: N` counts and
  the BACKLOG row references. Self-attestation without those counts is suspicious.
- Did the test count match a known baseline? A drop in passing count without test
  additions/removals indicates a regression the worker didn't catch.

### Per-week (5 min)

- `gh pr list --state merged --author "@me" --search "head:claude/" --limit 20` — merged
  autonomous PRs.
- `gh pr list --state closed --search "head:claude/ is:unmerged" --limit 20` — closed without
  merge; these are the work that missed the mark. Read each "why" comment; tighten
  `.claude/feedback/` if a pattern emerges. (`--not --label` is NOT a valid `gh pr list`
  flag — use search-syntax `is:unmerged`.)
- **Reap stuck `claude-implementing` labels**: ideally automated by a cron workflow — any
  Issue with `claude-implementing` AND stale (`updated > N hours ago`) AND no open
  `claude/issue-<N>-*` branch is auto-swapped to `claude-blocked` with a triage comment.
  Manual fallback:
  `gh issue list --label claude-implementing --search "updated:<$(date -d '7 days ago' +%Y-%m-%d)"`;
  inspect each and either re-run interactively or
  `gh issue edit <N> --remove-label claude-implementing --add-label claude-blocked`.
- **Adversarial-row net delta**: count adversarial rows added vs closed in BACKLOG.md. If
  added > closed for 3+ consecutive weeks, adversarial reviews are over-firing on cosmetics;
  tune the review command to suppress low-value findings.

### Per-quarter (30 min)

- Re-audit AVD compliance: are spec stubs being authored, or degenerating into placeholders?
  Sample 10 recent PRs.
- Compare autonomous-PR merge rate vs human-PR merge rate. A significantly lower autonomous
  rate signals the spec-stub discipline or the worker prompt is failing.
- Check Routine quota usage. If hitting the daily cap consistently, promote to GitHub Actions.
- **Lessons-log sweep**: open `.claude/lessons/log.md`. For each "logged but not promoted"
  entry, check recurrence: any pattern with 2+ session occurrences gets promoted to CLAUDE.md
  Common Gotchas; everything else moves to a `log-archive.md` to keep the working file
  readable.
- **Refresh the worker contract's "most-violated gotchas" list** from the last few
  lessons-log entries. The list anchors to a snapshot in time and decays.

## Cost ceiling

| Channel | Quota | Bills against | Notes |
|---------|-------|---------------|-------|
| Scheduled Routine | per-plan daily cap | subscription tokens | Shared with interactive sessions |
| `@claude` mention via Actions | None (uses OAuth) | subscription tokens | OAuth-attributed comments appear as the repo-owner user; mandate a `🤖 Generated by Claude Code` footer for disambiguation |
| Auto-review workflow | None | API tokens + Actions minutes | Runs on every PR |
| Deploy workflow (if any) | None | Actions minutes (free for public; monthly budget for private) | |

<!-- TODO(kit): fill in your plan's actual daily caps and any deploy-channel specifics. -->

## What the human still owns end-to-end

- **CLAUDE.md** — methodology + gotchas. Worker reads it, human writes it.
- **`.claude/feedback/*`** — durable rules. Worker reads, human writes (via PR).
- **BACKLOG.md** — the long-tail. Worker reads (Phase 1 of the autonomous loop) but only
  writes when adding adversarial-review rows.
- **Any player-/user-facing voice copy + release artifacts** — sacred to the human.
- **Version bumps + releases** — autonomous PRs don't bump version. Releases stay
  interactive (human runs `/release`).
- **Merging** — only the human merges to `main`.
- **Pushing `main`** — hard-denied from inside the agent (interactive sessions AND the
  worker). The shared `.claude/settings.json` `deny` block lists `Bash(git push origin main)`
  + `Bash(git push origin main:*)`, which override the broader `allow` entry
  `Bash(git push origin:*)` (deny beats allow). The same file gates the CI
  `claude-code-action@v1` permission set, so one rule protects both surfaces. The release
  flow's last step is therefore the human's `git push origin main`.
