# Handoff: Multi-Agent "Representatives" Dev Workflow

**Context for Claude:** This document is a handoff from a prior brainstorming session. Read it fully, treat the design decisions below as the current working state (not final), and help me continue refining and eventually implementing this system. Start by confirming your understanding, then pick up at "Open Questions" or wherever I direct.

## The Problem

On a monolith-type project (frontend UI, API backend, subprocess/threaded execution layer), changes in one domain routinely affect the others — but nothing *advocates* for those other domains when a change lands. Traditional code review catches regressions at best. What's missing is proactive, domain-specific perspective: "the backend just changed X, which means *my* layer can now be improved in way Y."

## The Core Idea

A multi-actor AI-assisted workflow:

- Multiple Claude instances act as **"representatives"** — one per domain (e.g., Frontend/UX, API Backend, Execution/Concurrency).
- Each rep is a **subjective commentator with an agenda**: an advocate for its domain, not a neutral gatekeeper or linter.
- Reps observe repo changes (git diffs) and respond in two modes:
  1. **Risk** — this change breaks or degrades my domain.
  2. **Opportunity** — this change unlocks an improvement in my domain (the high-value mode; e.g., "backend added pagination, so the client-side windowing hack in `Table.tsx` can be deleted").
- Assumptions: effectively unlimited token budget (company-paid), a developer machine capable of running 4+ concurrent Claude instances, orchestrated via loops/cron/hooks.

## Design Decisions So Far (from prior session)

### 1. Advocates, not gatekeepers
Each rep is explicitly allowed to be parochial — arguing for its domain even at cost to others is its job. Conflict resolution is *not* the rep's responsibility; it belongs to a separate "chairperson" role. Inter-rep disagreement is a feature, surfaced as tradeoffs.

### 2. Charter-style prompts (not task prompts)
Each rep's prompt has four sections:

1. **Identity and values, ranked.** E.g., "You are the Frontend Representative. You care about, in order: user-perceived latency, UI code simplicity, API ergonomics from the client's perspective."
2. **Scope.** Glob patterns for territory the rep *owns*, plus a second list of territory it *watches* (e.g., frontend rep watches API route definitions).
3. **Two explicit modes: Risk and Opportunity.** Opportunity mode must be explicitly prompted with an example, or the model defaults to defensive/regression-only review.
4. **Anti-noise rules.** Read your own ledger before reporting; never repeat findings; don't report anything you wouldn't interrupt a colleague for; if the diff doesn't touch or unlock your domain, output `NO_FINDINGS` and exit. Noise fatigue — not cost — is the primary failure mode.

### 3. Stateless invocations, not long-running agents
- No persistent "alive" instances. A lightweight watcher (post-commit hook, cron, or fswatch script) detects a new commit and spawns each rep as a fresh headless run (`claude -p`) with: its charter, the diff since `last_reviewed_sha`, and its ledger.
- **Trigger on commit, not on save.** Working-tree polling reviews half-typed code. Tighter loops = commit often to a WIP branch.
- Each rep gets a read-only `git worktree` checkout so it can read full files for context beyond the diff.
- Persistence via files, not process memory:
  - `.agents/<rep>/ledger.md` — standing opinions, past findings, human accept/reject history. Read on every run, appended after every run. This makes reps feel continuous without being continuous.

### 4. Reporting and orchestration
- Reps write structured findings to `.agents/inbox/<sha>-<rep>-<n>.md` with frontmatter: actor, sha, severity, mode (risk/opportunity), files touched, one-line summary.
- A **chairperson** (fifth Claude invocation) runs after all reps finish. It dedupes, ranks, and surfaces inter-rep conflicts as explicit tradeoffs ("Frontend wants nested API responses; Backend flags N+1 risk — both positions below").
- Chairperson emits one digest per commit to `.agents/digest.md`. The human interacts with the chairperson's digest, not the raw rep output. For v1, a markdown file in a split pane beats any dashboard.

### 5. Early decisions worth locking in
- **Feedback loop:** human accept/reject on findings must flow back into rep ledgers ("rejected 2x — stop raising it"), or reps nag forever. Even crude inline replies in the digest, parsed by the next chairperson run, suffice.
- **Cap the roster:** ~4 opinionated reps with clear territory beats 10 overlapping ones. Overlap causes duplicate findings and noise.

## Open Questions / Where to Pick Up

1. **Draft the actual charter prompt** for one representative (Frontend was the candidate) — full text, ready to use with `claude -p`.
2. **Write the watcher/orchestration script** — post-commit hook or cron loop, spawning reps in parallel, waiting on completion, then invoking the chairperson.
3. Ledger format and pruning strategy — how big can a ledger get before it needs summarization/compaction?
4. Digest → ledger feedback parsing — exact mechanism for accept/reject flowing back.
5. Chairperson prompt design — ranking criteria, conflict-framing format.
6. How reps handle large diffs / refactors that touch everything (batching? summarize-first pass?).
7. Whether "opportunity" findings should ever auto-generate draft patches, or stay advisory.

## My Background (for calibration)

Software engineer, 10+ years, strong in Python, Go, Swift, JS/React; comfortable with git internals, CI/CD, and infrastructure-as-code. Skip beginner explanations; give production-oriented, concrete answers with real code.
