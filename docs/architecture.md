# Architecture

This is the handoff doc from the original brainstorming session, essentially —
the design decisions here are the current working state, not final.

## The Problem

On a monolith-type project (frontend UI, API backend, subprocess/threaded
execution layer), changes in one domain routinely affect the others — but
nothing *advocates* for those other domains when a change lands. Traditional
code review catches regressions at best. What's missing is proactive,
domain-specific perspective: "the backend just changed X, which means *my*
layer can now be improved in way Y."

## The Core Idea

A multi-actor AI-assisted workflow:

- Multiple Claude instances act as **"representatives"** — one per domain
  (e.g., Frontend/UX, API Backend, Execution/Concurrency).
- Each rep is a **subjective commentator with an agenda**: an advocate for its
  domain, not a neutral gatekeeper or linter.
- Reps observe repo changes (git diffs) and respond in two modes:
  1. **Risk** — this change breaks or degrades my domain.
  2. **Opportunity** — this change unlocks an improvement in my domain (the
     high-value mode; e.g., "backend added pagination, so the client-side
     windowing hack in `Table.tsx` can be deleted").
- Assumptions: effectively unlimited token budget, a developer machine capable
  of running 4+ concurrent Claude instances, orchestrated via loops/cron/hooks.

## Design Decisions

### 1. Advocates, not gatekeepers

Each rep is explicitly allowed to be parochial — arguing for its domain even
at cost to others is its job. Conflict resolution is *not* the rep's
responsibility; it belongs to the chairperson. Inter-rep disagreement is a
feature, surfaced as tradeoffs.

### 2. Charter-style prompts (not task prompts)

Each rep's charter has: ranked identity/values; two explicit modes (Risk and
Opportunity — Opportunity must be prompted with an example or the model
defaults to defensive review); and anti-noise rules ending in `NO_FINDINGS`.
Scope globs live in `config/chamber.toml`, not in charters — charters stay
pure prose, and the orchestrator injects globs + diff at invocation time.
This also lets the orchestrator skip spawning a rep entirely when the diff
doesn't touch its owned-or-watched paths.

### 3. Stateless invocations, not long-running agents

- No persistent instances. A watcher (post-commit hook, cron, or fswatch)
  detects a new commit and spawns each rep as a fresh headless run
  (`claude -p`) with its charter, the diff since `last_reviewed_sha`, and its
  ledger.
- **Trigger on commit, not on save.** Working-tree polling reviews half-typed
  code. Tighter loops = commit often to a WIP branch.
- Each rep gets a read-only `git worktree` checkout (`worktrees/<rep>/`) so it
  can read full files beyond the diff.
- Persistence via files: `runtime/ledgers/<rep>.md` — standing opinions, past
  findings, human accept/reject history. Read on every run, appended after
  every run. Reps feel continuous without being continuous.

### 4. Reporting and orchestration

- Reps write structured findings to `runtime/inbox/<sha>-<rep>-<n>.md` with
  frontmatter: actor, sha, severity, mode (risk/opportunity), files touched,
  one-line summary.
- The **chairperson** runs after all reps finish: dedupes, ranks, surfaces
  inter-rep conflicts as explicit tradeoffs, and emits one digest per commit
  to `runtime/digests/<sha>.md`. The human interacts with the digest, not raw
  rep output. For v1, a markdown file in a split pane beats any dashboard.

### 5. Early decisions locked in

- **Feedback loop:** human accept/reject on digest findings must flow back
  into rep ledgers ("rejected 2x — stop raising it") via `bin/feedback.sh`,
  or reps nag forever.
- **Cap the roster:** ~4 opinionated reps with clear territory beats 10
  overlapping ones. Noise fatigue — not cost — is the primary failure mode.

## Install model

Chamber lives as a dotdir (`.chamber/`) inside the target repo; this template
repo mirrors what gets installed. `install.sh` copies the template (minus
docs/) into `<target>/.chamber/`, appends gitignore entries for `runtime/`
and `worktrees/`, and installs the post-commit hook. Copy, not submodule:
charters will be customized per-project.

## Open Questions

1. Draft the full Frontend charter — ready to use with `claude -p`.
2. Write the watcher/orchestration scripts (`bin/`).
3. Ledger format and pruning strategy — how big before summarization?
4. Digest → ledger feedback parsing — exact accept/reject mechanism.
5. Chairperson prompt design — ranking criteria, conflict-framing format.
6. How reps handle large diffs / refactors that touch everything.
7. Whether opportunity findings should auto-generate draft patches, or stay
   advisory.
