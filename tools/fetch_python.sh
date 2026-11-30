#!/usr/bin/env bash
# The Python FF7Recomp Builder carries to run build_ipa.py and the lifter, so a player's Mac
# needs nothing from Apple (macOS's own python3 asks for the Command Line Tools first). Two
# pinned python-build-standalone builds, Apple silicon and Intel, merged into one universal
# install, without what the Builder never uses.
#
#   bash tools/fetch_python.sh        # -> build-builder/python (bin/python3)
set -euo pipefail
ROOT="$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)"
REL=20261124
PY=3.12.16
W="$ROOT/build-toolchain/python"
OUT="$ROOT/build-builder/python"
SHA_aarch64=9d6d9d0d85feda3f9cb4eb3e048f0fed21ed280feda087927eaa4fbc7124826f
SHA_x86_64=6d7ef4efa1adf65f312e6e865040ce03ef8a4bd7e1b45415193295c9ffc0dbdd
mkdir -p "$W"
for arch in aarch64 x86_64; do
  name="cpython-$PY+$REL-$arch-apple-darwin-install_only_stripped.tar.gz"
  if [[ ! -f "$W/$name" ]]; then
    curl -fL --retry 3 -o "$W/$name.part" \
      "https://github.com/astral-sh/python-build-standalone/releases/download/$REL/$name"
    mv "$W/$name.part" "$W/$name"
  fi
  sha="SHA_$arch"
  echo "${!sha}  $W/$name" | shasum -a 256 -c - >/dev/null || { echo "$name does not match its checksum" >&2; exit 1; }
  rm -rf "$W/$arch"
  mkdir -p "$W/$arch"
  tar -xzf "$W/$name" -C "$W/$arch"
done

rm -rf "$OUT"
cp -R "$W/aarch64/python" "$OUT"
# one file for both: every Mach-O file of the Apple silicon build with its Intel twin
n=0
while IFS= read -r -d '' f; do
  rel="${f#"$W/aarch64/python/"}"
  if file -b "$f" | grep -q '^Mach-O'; then
    other="$W/x86_64/python/$rel"
    [[ -f "$other" ]] || { echo "no Intel copy of $rel" >&2; exit 1; }
    lipo -create "$f" "$other" -output "$OUT/$rel"
    n=$((n + 1))
  fi
done < <(find "$W/aarch64/python" -type f -print0)

# what build_ipa.py and the lifter never use
L="$OUT/lib/python3.${PY#3.}"; L="${L%.*}"
rm -rf "$OUT/include" "$OUT/share" "$OUT/lib/pkgconfig" "$OUT/lib/itcl"* "$OUT/lib/tcl"* "$OUT/lib/tk"* \
  "$OUT/lib/libtcl"* "$OUT/lib/libtk"* \
  "$L/test" "$L/idlelib" "$L/tkinter" "$L/turtledemo" "$L/ensurepip" "$L/lib2to3" "$L/pydoc_data" \
  "$L/config-"* "$L/lib-dynload/_tkinter"* "$L/site-packages/pip"* \
  "$OUT/lib/libpython"* "$OUT/lib/thread"*      # bin/python3.12 is linked statically
find "$OUT/bin" -mindepth 1 ! -name python3 ! -name python3.12 -exec rm -f {} +
find "$OUT" -name __pycache__ -prune -exec rm -rf {} +
"$OUT/bin/python3" -I -c 'import sys, ctypes, gzip, json, concurrent.futures; print("python", sys.version.split()[0])'
arch -x86_64 "$OUT/bin/python3" -I -c 'import platform; print("and under Intel:", platform.machine())'
echo "python: $n universal files, $(du -sh "$OUT" | cut -f1) in $OUT"
