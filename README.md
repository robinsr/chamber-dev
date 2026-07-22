chamber
=======

A multi-actor AI-assisted dev workflow: domain "representatives" that advocate
for their territory on every commit, and a chairperson that turns their
findings into one digest you actually want to read.

> **Status:** design-stage. The directory structure is real; the scripts in
> `bin/` and `install.sh` are documented stubs. See
> [docs/architecture.md](docs/architecture.md) for the full design and open
> questions, and [provenance.md](provenance.md) for the original handoff doc.

## The problem

On a monolith-type project (frontend UI, API backend, subprocess/threaded
execution layer), changes in one domain routinely affect the others — but
nothing *advocates* for those other domains when a change lands. Traditional
code review catches regressions at best. What's missing is proactive,
domain-specific perspective: "the backend just changed X, which means *my*
layer can now be improved in way Y."

## How it works

Each domain gets a **representative**: a Claude instance invoked with a
charter that makes it a deliberate advocate, not a neutral linter. Reps are
intentionally parochial — arguing for their domain even at cost to others is
the job. They respond to each commit in two modes:

- **Risk** — this change breaks or degrades my domain.
- **Opportunity** — this change *unlocks* an improvement in my domain. This is
  the high-value mode: "backend added server-side pagination, so the
  client-side windowing hack in `Table.tsx` can be deleted."

A review round, end to end:

1. You commit. A post-commit hook (or cron watcher) notices.
2. `convene.sh` reads the roster from `config/chamber.toml`, checks each rep's
   owned/watched globs against the diff, and spawns only the reps whose
   territory is touched — as fresh, stateless `claude -p` runs, in parallel.
3. Each rep reads the diff (plus full files from its read-only worktree and
   its ledger of standing opinions), then either writes structured findings to
   `runtime/inbox/` or outputs `NO_FINDINGS` and exits.
4. The **chairperson** runs last: dedupes, ranks, and frames inter-rep
   conflicts as explicit tradeoffs ("Frontend wants nested API responses;
   Backend flags N+1 risk — both positions below"). It writes one digest per
   commit to `runtime/digests/<sha>.md`.
5. You read the digest — never the raw rep output — annotate accept/reject,
   and run `feedback.sh` so decisions flow back into rep ledgers ("rejected
   2x — stop raising it").

No long-running agents anywhere. Reps feel continuous because their ledgers
persist, not because a process does.

## Design principles

- **Advocates, not gatekeepers.** Conflict resolution belongs to the
  chairperson; inter-rep disagreement is a feature, surfaced as tradeoffs.
- **Noise fatigue is the primary failure mode** — not token cost. Every
  charter ends with anti-noise rules and a `NO_FINDINGS` exit; the roster is
  capped at ~4 reps; the feedback loop is mandatory.
- **Trigger on commit, never on save.** Working-tree polling reviews
  half-typed code. Tighter loop = commit often to a WIP branch.
- **Charters are pure prose.** Identity, values, modes, anti-noise rules.
  Scope globs live in `config/chamber.toml`, so the orchestrator can skip a
  rep entirely when the diff doesn't touch its territory.

## Layout

This repo is the **template** — it mirrors exactly what gets installed into a
target repo as `.chamber/`.

```
chamber/
├── install.sh              # copies the template into <target>/.chamber/, sets up hooks
├── bin/
│   ├── watch.sh            # fswatch/cron entrypoint; detects new commits
│   ├── convene.sh          # spawns all qualifying reps for a sha, then the chairperson
│   ├── rep.sh              # one rep, one sha, headless — also the charter-tuning tool
│   └── feedback.sh         # parses digest accept/reject annotations into ledgers
├── hooks/
│   └── post-commit         # thin shim that calls convene.sh
├── charters/               # prose-only rep prompts; start from _template.md
├── config/
│   └── chamber.toml        # rep roster, owned/watched globs, trigger settings
├── runtime/                # gitignored in the target: inbox, ledgers, digests, state
├── worktrees/              # gitignored: read-only checkouts per rep
└── docs/
    ├── architecture.md     # authoritative design doc + open questions
    └── writing-charters.md
```

## Install

```sh
./install.sh /path/to/target-repo
```

Copies the template (minus `docs/`) into `<target>/.chamber/`, appends the
`runtime/` and `worktrees/` gitignore entries, and installs the post-commit
hook. Copy, not submodule — charters get customized per target repo, and
that's the point.

## Requirements

- [Claude Code](https://claude.com/claude-code) (`claude -p` headless mode)
- A token budget comfortable with 4+ concurrent Claude invocations per commit
- git 2.5+ (worktrees)

## License

[MIT](LICENSE)
