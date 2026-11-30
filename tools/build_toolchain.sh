#!/usr/bin/env bash
# The compiler FF7Recomp Builder carries, so a player's Mac needs no Xcode: clang and ld64.lld
# from LLVM's own source release, for Apple silicon and Intel in one file each, with the
# iPhone's processor (AArch64) as their only target. build_ipa.py compiles the lifted game
# with it against src/guest/libc and links the game's library against src/guest/libSystem.tbd.
#
#   bash tools/build_toolchain.sh        # -> build-builder/toolchain (about an hour, once)
#
#   build-builder/toolchain/bin/clang          the compiler
#   build-builder/toolchain/bin/ld64.lld       the linker (lld for Mach-O)
#   build-builder/toolchain/lib/clang/N/include  clang's own headers (stdint.h, stddef.h, ...)
#   build-builder/toolchain/LICENSE.TXT        LLVM's licence (Apache 2.0 with LLVM exceptions)
set -euo pipefail
ROOT="$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)"
VER=23.1.6
SHA256=d3b86ab29cfb4445a6652e5c2642ccc75e04e38084dde3701d323320f35a31da
W="$ROOT/build-toolchain"
SRC="$W/llvm-project-$VER.src"
B="$W/build"
OUT="$ROOT/build-builder/toolchain"
TAR="$W/dl/llvm-project-$VER.src.tar.xz"

mkdir -p "$W/dl"
if [[ ! -f "$TAR" ]]; then
  curl -fL --retry 3 -o "$TAR.part" \
    "https://github.com/llvm/llvm-project/releases/download/llvmorg-$VER/llvm-project-$VER.src.tar.xz"
  mv "$TAR.part" "$TAR"
fi
echo "$SHA256  $TAR" | shasum -a 256 -c - >/dev/null || { echo "the LLVM source does not match its checksum" >&2; exit 1; }

# what configuring clang and lld reads (libc: LLVM's own headers it checks for)
PARTS=(llvm clang lld cmake third-party libc libunwind/include LICENSE.TXT)
MISSING=()
for d in "${PARTS[@]}"; do [[ -e "$SRC/$d" ]] || MISSING+=("llvm-project-$VER.src/$d"); done
if (( ${#MISSING[@]} )); then
  echo "== unpacking ${MISSING[*]##*/}"
  tar -xJf "$TAR" -C "$W" "${MISSING[@]}"
fi

echo "== configuring (universal, AArch64 only)"
cmake -S "$SRC/llvm" -B "$B" -G "Unix Makefiles" \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_OSX_ARCHITECTURES="arm64;x86_64" \
  -DCMAKE_OSX_DEPLOYMENT_TARGET=14.0 \
  -DLLVM_ENABLE_PROJECTS="clang;lld" \
  -DLLVM_TARGETS_TO_BUILD=AArch64 \
  -DLLVM_ENABLE_ASSERTIONS=OFF -DLLVM_APPEND_VC_REV=OFF \
  -DLLVM_ENABLE_ZLIB=OFF -DLLVM_ENABLE_ZSTD=OFF -DLLVM_ENABLE_LIBXML2=OFF \
  -DLLVM_ENABLE_LIBEDIT=OFF -DLLVM_ENABLE_FFI=OFF -DLLVM_ENABLE_LIBPFM=OFF \
  -DLLVM_ENABLE_CURL=OFF -DLLVM_ENABLE_HTTPLIB=OFF \
  -DLLVM_INCLUDE_TESTS=OFF -DLLVM_INCLUDE_EXAMPLES=OFF -DLLVM_INCLUDE_BENCHMARKS=OFF \
  -DLLVM_INCLUDE_DOCS=OFF -DLLVM_BUILD_DOCS=OFF \
  -DCLANG_ENABLE_STATIC_ANALYZER=OFF -DCLANG_ENABLE_ARCMT=OFF -DCLANG_PLUGIN_SUPPORT=OFF \
  -DCLANG_INCLUDE_TESTS=OFF -DCLANG_INCLUDE_DOCS=OFF \
  >/dev/null

echo "== building clang and lld"
cmake --build "$B" -j "$(sysctl -n hw.ncpu)" --target clang lld clang-resource-headers

echo "== the toolchain"
rm -rf "$OUT"
mkdir -p "$OUT/bin"
cp "$B/bin/clang-${VER%%.*}" "$OUT/bin/clang"
cp "$B/bin/lld" "$OUT/bin/ld64.lld"         # lld picks its Mach-O linker from this name
strip -x "$OUT/bin/clang" "$OUT/bin/ld64.lld"
codesign --force --sign - "$OUT/bin/clang" "$OUT/bin/ld64.lld"   # Apple silicon runs signed code only
mkdir -p "$OUT/lib/clang"
cp -R "$B/lib/clang/${VER%%.*}" "$OUT/lib/clang/"
cp "$SRC/LICENSE.TXT" "$OUT/LICENSE.TXT"
for f in clang ld64.lld; do
  archs="$(lipo -archs "$OUT/bin/$f")"
  [[ "$archs" == *arm64* && "$archs" == *x86_64* ]] || { echo "$f is not universal: $archs" >&2; exit 1; }
done
"$OUT/bin/clang" --version | head -1
echo "toolchain: $(du -sh "$OUT" | cut -f1) in $OUT"
