#!/usr/bin/env bash
# The kit for FF7Recomp Builder on Windows: the Mac kit (tools/make_builder_kit.sh, run first)
# with capstone's Windows library (capstone.dll, from capstone's own win_amd64 wheel of the same
# version) in place of the Mac's libcapstone.dylib. Everything else in the kit is the same files:
# the iOS app linked without the game, the lifter, the headers and flags, guest/.
# build_ipa.py runs on Windows with it, on Python 3.12 (Windows), with LLVM's clang.exe and lld.exe.
#
#   bash tools/make_builder_kit.sh
#   bash tools/make_windows_kit.sh          # -> build-builder/kit-windows
set -euo pipefail
ROOT="$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)"
KIT="$ROOT/build-builder/kit"
OUT="$ROOT/build-builder/kit-windows"
CACHE="$ROOT/build-builder/cache/capstone-win_amd64"
[[ -f "$KIT/VERSION" ]] || { echo "no kit: run tools/make_builder_kit.sh first" >&2; exit 1; }
PY="${FF7_PYTHON:-python3}"

# the kit's capstone version (its library, a Mac one, tells it: run this on the Mac that made
# the kit, or set FF7_CAPSTONE_VERSION)
CAPVER="${FF7_CAPSTONE_VERSION:-$("$PY" -I -c 'import sys; sys.path.insert(0, sys.argv[1]); import capstone; print(capstone.__version__)' "$KIT/py")}"
[[ -n "$CAPVER" ]] || { echo "cannot tell the kit's capstone version" >&2; exit 1; }
WHL="$CACHE/capstone-$CAPVER-py3-none-win_amd64.whl"
if [[ ! -f "$WHL" ]]; then
  mkdir -p "$CACHE"
  # pip only downloads it; nothing in it runs here
  "$PY" -m pip download -q --no-deps --only-binary=:all: --platform win_amd64 \
    --python-version 3.12 "capstone==$CAPVER" -d "$CACHE"
fi
[[ -f "$WHL" ]] || { echo "no capstone $CAPVER wheel for Windows" >&2; exit 1; }

rm -rf "$OUT"
cp -R "$KIT" "$OUT"
rm -rf "$CACHE/whl"
unzip -q -o "$WHL" 'capstone/lib/capstone.dll' -d "$CACHE/whl"
rm -f "$OUT/py/capstone/lib/"*.dylib "$OUT/py/capstone/lib/"*.so
cp "$CACHE/whl/capstone/lib/capstone.dll" "$OUT/py/capstone/lib/"

# names Windows can't hold, and links it can't follow, in what the Windows Builder copies
BAD="$(cd "$OUT" && find . -mindepth 1 \( -name '*[:*?"<>|\\]*' -o -name '*.' -o -name '* ' -o -type l \) -print)"
[[ -z "$BAD" ]] || { echo "the kit holds names or links Windows can't take:" >&2; echo "$BAD" >&2; exit 1; }
# two names that differ only in case would overwrite each other on Windows
DUP="$(cd "$OUT" && find . | tr '[:upper:]' '[:lower:]' | sort | uniq -d)"
[[ -z "$DUP" ]] || { echo "the kit holds names that differ only in case:" >&2; echo "$DUP" >&2; exit 1; }

# a kit of its own: the player's lift is redone when the lifter's files change (build_ipa.py)
(cd "$OUT" && find lift py -type f -print0 | sort -z | xargs -0 shasum | shasum | cut -c1-16) > "$OUT/LIFT_VERSION"
(cd "$OUT" && find . -type f ! -name VERSION ! -name LIFT_VERSION -print0 | sort -z | xargs -0 shasum | shasum | cut -c1-16) > "$OUT/VERSION"
echo "Windows kit $(cat "$OUT/VERSION") (capstone $CAPVER): $(du -sh "$OUT" | cut -f1) in $OUT"
