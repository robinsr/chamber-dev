# runtime/

Gitignored in the target repo; this file documents the structure.

- `inbox/` — `<sha>-<rep>-<n>.md` findings with frontmatter (actor, sha,
  severity, mode, files, summary). Ephemeral.
- `ledgers/` — `<rep>.md` standing opinions + accept/reject history. Read on
  every run, appended after every run — this is what makes stateless reps
  feel continuous. Starts gitignored; candidate for promotion to tracked once
  the format stabilizes (it's accumulated institutional opinion, useful
  across machines and teammates).
- `digests/` — `<sha>.md` chairperson output. The human-facing surface.
  Ephemeral.
- `state/` — `last_reviewed_sha` per rep, lockfiles.
