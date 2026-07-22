#!/usr/bin/env bash
#
# feedback.sh — parse human accept/reject annotations from a digest back
# into rep ledgers.
#
# Usage: feedback.sh <sha>   (reads runtime/digests/<sha>.md)
#
# Deliberately decoupled from convene.sh: annotate a digest whenever, run
# this, ledgers update. No daemon for v1.
#
# This loop is mandatory, not optional — without accept/reject flowing back
# into ledgers ("rejected 2x — stop raising it"), reps nag forever.

set -euo pipefail

echo "chamber feedback.sh: not implemented yet" >&2
exit 1
