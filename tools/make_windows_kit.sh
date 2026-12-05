#!/usr/bin/env bash
# The kit for build_ipa.py on Windows, alone: the Mac kit (tools/make_builder_kit.sh, run first)
# with capstone's Windows package, matched to the kit's own capstone, in place of the Mac one.
# The whole Windows Builder zip is tools/package_builder_windows.py VERSION.
#
#   bash tools/make_builder_kit.sh
#   bash tools/make_windows_kit.sh          # -> build-builder/kit-windows
set -euo pipefail
ROOT="$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)"
exec "${FF7_PYTHON:-python3}" -I "$ROOT/tools/package_builder_windows.py" --kit-only "$@"
