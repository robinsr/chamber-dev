# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Current state

The directory structure is scaffolded but **the scripts are stubs** — every script in `bin/` and
`install.sh` prints "not implemented yet" and exits 1. There are no build, lint, or test commands
yet. `docs/architecture.md` is the authoritative design document (the handoff from the original
brainstorming session); treat its decisions as current working state, not final. Its "Open
Questions" section is the work queue.

## What this project is

**chamber** is a multi-actor AI-assisted dev workflow: multiple Claude instances act as
domain "representatives" (Frontend, API Backend, Execution/Concurrency, etc.) that review each
commit from their domain's perspective — as deliberate advocates with an agenda, not neutral
linters. A separate "chairperson" invocation dedupes, ranks, and frames inter-rep conflicts as
tradeoffs in a single digest per commit.

This repo is the **template**: it mirrors exactly what `install.sh` copies into a target repo as
`.chamber/`. Layout: `bin/` (watch → convene → rep, plus feedback), `charters/` (prose-only rep
prompts; start from `_template.md`), `config/chamber.toml` (roster + scope globs + trigger
settings), `runtime/` (gitignored: inbox, ledgers, digests, state), `worktrees/` (gitignored
read-only checkouts), `hooks/post-commit` (thin shim), `docs/`.

## Key architectural decisions (locked in from prior sessions)

- **Advocates, not gatekeepers.** Reps are intentionally parochial; conflict resolution belongs
  to the chairperson, not the reps. Disagreement between reps is a feature.
- **Charter prompts, not task prompts.** Each rep charter has four sections: ranked
  identity/values; scope (owned globs + watched globs); explicit Risk and Opportunity modes
  (Opportunity must be prompted with an example or the model defaults to regression-only
  review); and anti-noise rules ending in `NO_FINDINGS` when the diff doesn't touch the domain.
- **Scope globs live in `config/chamber.toml`, not in charters.** Charters stay pure prose; the
  orchestrator injects globs + diff at invocation time, and skips spawning a rep entirely when
  the diff doesn't touch its owned-or-watched paths.
- **Stateless invocations.** No long-running agents. A watcher (post-commit hook / cron) spawns
  each rep as a fresh headless `claude -p` run, triggered on commit — never on save. Each rep
  reads from a read-only `git worktree` checkout under `worktrees/<rep>/`.
- **File-based persistence.** Rep memory lives in `runtime/ledgers/<rep>.md`; findings go to
  `runtime/inbox/<sha>-<rep>-<n>.md` with structured frontmatter; the chairperson writes
  `runtime/digests/<sha>.md`. The human interacts only with the digest.
- **`rep.sh` stays a standalone script** (not inlined in `convene.sh`) so one rep can be run
  manually against one sha while tuning charters.
- **Install by copy, not submodule** — charters get customized per target repo.
- **Feedback loop is mandatory.** Human accept/reject on digest findings must flow back into rep
  ledgers, or reps repeat rejected findings forever.
- **Cap the roster at ~4 reps.** Noise fatigue — not token cost — is the primary failure mode.

## Where work picks up

The "Open Questions" in `docs/architecture.md` list the next concrete tasks, roughly in order:
draft the Frontend rep's full charter prompt (`charters/frontend.md`), implement the `bin/`
scripts, then ledger format/pruning, digest→ledger feedback parsing, chairperson prompt design,
large-diff handling, and whether opportunity findings should generate draft patches.

## Calibration

The user is a senior engineer (10+ years; Python, Go, Swift, JS/React; strong on git internals
and CI/CD). Skip beginner explanations; give production-oriented, concrete answers with real
code.
