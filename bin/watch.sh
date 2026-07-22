#!/usr/bin/env bash
#
# watch.sh — fswatch/cron entrypoint. Detects commits that haven't been
# reviewed yet and queues a convene.sh run for each.
#
# Responsibilities (v1):
#   - Compare HEAD against runtime/state/last_reviewed_sha.
#   - Respect a lockfile in runtime/state/ so overlapping runs don't stack.
#   - Trigger on commit, never on save (working-tree polling reviews
#     half-typed code).
#
# Alternative to this script entirely: hooks/post-commit calls convene.sh
# directly. watch.sh exists for cron/fswatch setups where hooks aren't wanted.

set -euo pipefail

echo "chamber watch.sh: not implemented yet" >&2
exit 1
