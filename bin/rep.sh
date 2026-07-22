#!/usr/bin/env bash
#
# rep.sh — run ONE representative against ONE sha, headless.
#
# Usage: rep.sh <rep-name> <sha>
#
# Kept as its own script (not inlined in convene.sh) so a single rep can be
# run manually while tuning charters.
#
# Responsibilities (v1):
#   1. Assemble the prompt: charter (charters/<rep>.md) + owned/watched globs
#      injected from config/chamber.toml + diff since last_reviewed_sha +
#      ledger (runtime/ledgers/<rep>.md).
#   2. Invoke headless: `claude -p` from the rep's read-only worktree
#      (worktrees/<rep>/) so it can read full files beyond the diff.
#   3. Write findings to runtime/inbox/<sha>-<rep>-<n>.md with frontmatter:
#      actor, sha, severity, mode (risk|opportunity), files, summary.
#      A clean pass writes nothing (rep outputs NO_FINDINGS and exits).
#   4. Append to the rep's ledger.

set -euo pipefail

echo "chamber rep.sh: not implemented yet" >&2
exit 1
