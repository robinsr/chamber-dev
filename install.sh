#!/usr/bin/env bash
#
# install.sh — install chamber into a target repo.
#
# Usage: ./install.sh /path/to/target-repo
#
# Responsibilities (v1):
#   1. Copy the template into <target>/.chamber/ — everything except docs/
#      (bin/ IS copied; the target repo needs the scripts to run).
#   2. Append runtime/ and worktrees/ entries to the target's .gitignore.
#   3. Install hooks/post-commit into <target>/.git/hooks/ (copy, not symlink,
#      so the target repo owns its hook).
#
# Deliberate choice: copy, not submodule. Charters WILL be customized
# per-project; a submodule makes that painful.

set -euo pipefail

echo "chamber install.sh: not implemented yet" >&2
exit 1
