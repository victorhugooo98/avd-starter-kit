# AVD Starter Kit

A stack-agnostic starter kit for **Adaptive Verified Development (AVD)** — a spec-driven,
adversarially-reviewed development methodology run by a small team (or a solo maintainer)
with AI assistance. It gives you the same infrastructure a real product uses: a contract the
AI reads before every change, an independent review barrier, a learning loop that compounds,
and an optional autonomous worker that implements GitHub Issues and opens pull requests.

> Extracted and genericized from a real production project. Replace the `YourApp` /
> `your-app` / `YOUR_ORG` placeholders and fill in the `TODO(kit)` markers — run
> `grep -rn "TODO(kit)" .` to find all of them (there are ~55).

## The idea

Autonomy does not come from trusting the AI. It comes from three things, all plain-text
files you can version:

- **A contract** (`CLAUDE.md` + `AVD.md`): what the project is, how it is built, and the
  rules every agent reads first.
- **An independent barrier** (`/adversarial-review`): a fresh, context-zero agent that
  re-reads the diff and tries to refute it, before every commit.
- **A memory that learns** (`/learn` → gotchas + `.claude/feedback/`): every mistake becomes
  a durable rule nobody repeats.

Two execution modes share the same methodology: an **interactive session** (a human drives
and commits to `main` after review) and an **autonomous worker** (a GitHub Action implements
`claude-ready` Issues and opens PRs a human merges).

## What's inside

```
CLAUDE.md                 the contract skeleton (fill in your project)
AVD.md                    the methodology, in full
CONTRIBUTING.md           the real-flow contributor guide
BACKLOG.md                a template ledger
PROACTIVE_WORKFLOW.md     the maintenance cadence
commitlint.config.js      conventional-commits config
.gitattributes            LF pinning for *.sh / *.yml
.husky/                   local gates: pre-commit, pre-push, commit-msg
.claude/
  commands/               10 AVD commands (/spec, /adversarial-review, /learn, /team, ...)
  agents/                 4 team roles (architect, frontend, backend, docs)
  routines/               the autonomous-worker contract
  feedback/               durable behavioral rules + how to grow them
.github/
  workflows/              8 CI/automation workflows (worker, PR review, verification gates)
  ISSUE_TEMPLATE/         the enforced spec-stub template
  PULL_REQUEST_TEMPLATE.md
```

## Adopt it in three layers

You do not need all of it on day one. It grows.

**Layer 1 — the contract and local gates (day one).**
Fill in `CLAUDE.md`, adopt the 3-line spec stub before every change, and install the
`.husky/` hooks (`npm install` wires them). Lint, types, and tests now run before every
commit. This pays for itself immediately.

**Layer 2 — the independent review and the memory (week one).**
Start using `/adversarial-review` (a separate, context-zero agent) before commits, and
`/learn` to distill every mistake into a gotcha in `CLAUDE.md`. Seed `.claude/feedback/`
with your first behavioral rules.

**Layer 3 — the team and the automation (when the base is mature).**
Define your team roles in `.claude/agents/`, adapt the worker contract in
`.claude/routines/`, and enable the `.github/workflows/` (autonomous worker by label, PR
review, verification gates). Delegate only isolated, low-risk work. See
`.github/workflows/README.md` for the secrets, variables, and labels to set up.

## Setup

1. `npm install` — wires the Husky hooks (assumes a Node project; adjust the hook commands
   for your stack).
2. Fill in the placeholders: `grep -rn "YourApp\|your-app\|YOUR_ORG" .` then
   `grep -rn "TODO(kit)" .`.
3. For the autonomous worker, follow `.github/workflows/README.md` (auth secret, repo
   variables, labels).

## Requirements & assumptions

- The AI commands and agents assume **Claude Code** (the `.claude/` layout, the agent/skill
  tooling); the workflows use `anthropics/claude-code-action@v1`. The *methodology* itself
  (spec stub, adversarial review, learning loop, risk tiering) is tool-agnostic and works
  with any capable coding agent.
- The hooks and CI assume a **TypeScript + Node** project (Vite / Vitest / ESLint). None of
  the methodology depends on that — swap the commands in `.husky/` and `ci.yml` for your
  stack's equivalents.

## License

<!-- TODO(kit): add a license — MIT is a common choice for a starter kit. -->

<!-- TODO(kit): optionally credit the source project / link this kit's origin. -->
