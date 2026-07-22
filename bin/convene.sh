#!/usr/bin/env bash
#
# convene.sh — convene the chamber for one sha.
#
# Usage: convene.sh [<sha>]   (defaults to HEAD)
#
# Responsibilities (v1):
#   1. Read the rep roster from config/chamber.toml.
#   2. For each rep, check owned/watched globs against the diff — SKIP
#      spawning entirely if the diff doesn't touch the rep's territory
#      (cheaper and quieter than making the rep decide).
#   3. Spawn qualifying reps in parallel via bin/rep.sh; wait for all.
#   4. Invoke the chairperson over runtime/inbox/<sha>-*.md findings.
#   5. Write runtime/digests/<sha>.md and update runtime/state/.

set -euo pipefail

echo "chamber convene.sh: not implemented yet" >&2
exit 1
