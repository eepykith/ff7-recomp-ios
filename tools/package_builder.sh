#!/usr/bin/env bash
# The FF7Recomp Builder release zip: build the Mac app with the kit (tools/make_builder_kit.sh),
# its compiler (tools/build_toolchain.sh) and its Python (tools/fetch_python.sh), all run
# first, strip it, sign it ad hoc and pack it. Refuses if anything in it still holds a
# path of this Mac (the release is shared) or the kit holds lifted game code.
#
#   bash tools/make_builder_kit.sh
#   bash tools/build_toolchain.sh && bash tools/fetch_python.sh     # once
#   bash tools/package_builder.sh 0.2.3d     # -> build-builder/release/FF7Recomp-Builder-Mac-0.2.3d.zip
set -euo pipefail
ROOT="$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)"
VERSION="${1:?usage: package_builder.sh VERSION}"
APP_VERSION="${VERSION%%[a-z]*}"   # 0.2.3a -> 0.2.3: Apple version numbers are digits and dots
KIT="$ROOT/build-builder/kit"
DD="$ROOT/build-builder/dd"
OUT="$ROOT/build-builder/release"
APP="$DD/Build/Products/Release/FF7Recomp Builder.app"

[[ -f "$KIT/VERSION" ]] || { echo "no kit: run tools/make_builder_kit.sh first" >&2; exit 1; }
[[ -x "$ROOT/build-builder/toolchain/bin/clang" ]] || { echo "no compiler: run tools/build_toolchain.sh first" >&2; exit 1; }
[[ -x "$ROOT/build-builder/python/bin/python3" ]] || { echo "no Python: run tools/fetch_python.sh first" >&2; exit 1; }
# the kit's app is linked without the game: no lifted function (sub_XXXXXXXX) and no game library
KITAPP="$KIT/app/FF7RecompBundled.app"
if nm "$KITAPP/FF7RecompBundled" 2>/dev/null | grep -q ' _sub_00[0-9A-F]\{6\}$' || [[ -e "$KITAPP/Frameworks/libff7_guest.dylib" ]]; then
  echo "the kit's app holds lifted game code: refusing" >&2; exit 1
fi

(cd "$ROOT/mac/builder" && xcodegen generate >/dev/null)
# "Any Mac": both Apple silicon and Intel (a run destination would build this Mac's only)
xcodebuild -project "$ROOT/mac/builder/FF7RecompBuilder.xcodeproj" -scheme FF7RecompBuilder \
  -destination 'generic/platform=macOS' -configuration Release -derivedDataPath "$DD" MARKETING_VERSION="$APP_VERSION" -quiet clean build

# its release, letter and all ("0.7a"): the Builder compares it with GitHub's latest to update itself
printf '%s\n' "$VERSION" > "$APP/Contents/Resources/release-version"

# the builder's own executable: no debug map (it names this Mac's build folders), then sign again
strip -S "$APP/Contents/MacOS/FF7Recomp Builder"
# no compiled Python left by local test runs (it names this Mac; the Builder runs Python with -B)
find "$APP/Contents/Resources" -name __pycache__ -prune -exec rm -rf {} +
# the programs and libraries it runs from Resources (compiler, Python, capstone) are signed
# one by one: --deep signs only nested bundles
find "$APP/Contents/Resources" -type f -print0 | while IFS= read -r -d '' f; do
  if file -b "$f" | grep -q '^Mach-O'; then codesign --force --sign - "$f" >/dev/null 2>&1; fi
done
codesign --force --deep --sign - "$APP" >/dev/null 2>&1
codesign --verify --deep --strict "$APP"

LEAKS="$(grep -rlaF "$HOME" "$APP" || true)"
if [[ -n "$LEAKS" ]]; then
  echo "the app still holds paths under $HOME:" >&2; echo "$LEAKS" >&2; exit 1
fi
if find "$APP" \( -iname 'ff7_en*' -o -iname '*.lgp' -o -iname '*.exe' \) | grep -q .; then
  echo "the app holds game files: refusing" >&2; exit 1
fi

mkdir -p "$OUT"
ZIP="$OUT/FF7Recomp-Builder-Mac-$VERSION.zip"
rm -f "$ZIP"
xattr -cr "$APP"
ditto -c -k --norsrc --noextattr --noqtn --keepParent "$APP" "$ZIP"
echo "$ZIP ($(du -h "$ZIP" | cut -f1)), kit $(cat "$KIT/VERSION")"
shasum -a 256 "$ZIP"
