#!/usr/bin/env bash
# Set up the fetched engine core (tools/fetch_core.sh) for Apple builds: its pinned
# dependencies, their patches and the FFNx port scripts, then its Apple edits
# (the core's tools/setup_apple.sh). Everything lands under external/ (gitignored).
set -euo pipefail
ROOT="$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)"
CORE="$ROOT/external/ff7-recomp-core"
if [ ! -f "$CORE/tools/setup_apple.sh" ]; then
  echo "missing the engine core — run: bash tools/fetch_core.sh" >&2
  exit 1
fi
exec bash "$CORE/tools/setup_apple.sh"
