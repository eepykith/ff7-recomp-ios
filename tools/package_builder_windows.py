#!/usr/bin/env python3
"""The FF7Recomp Builder for Windows release zip: the kit (tools/make_builder_kit.sh, run first on
the Mac) with capstone's Windows library, LLVM's clang.exe and ld64.lld.exe for Windows, Python 3.12
for Windows, build_ipa.py, and the Builder's window (windows/builder/app, a .NET app built here
with dotnet publish). The rest comes from pinned downloads checked by SHA-256, so this runs on the
Mac (or any machine with Python 3.9 or later and a .NET SDK, 10 or later: brew install --cask
dotnet-sdk). Refuses if the kit holds lifted game code, if anything holds game
files or a path of this machine, or if a name can't live on Windows.

    python3 tools/package_builder_windows.py 0.5.5
        -> build-builder/release/FF7Recomp-Builder-Windows-0.5.5.zip
    python3 tools/package_builder_windows.py --kit-only
        -> build-builder/kit-windows (the kit alone, for build_ipa.py by hand: docs/BUILDING.md)

Zip layout (one folder, "FF7Recomp Builder"):
    FF7Recomp Builder.exe       the window: finds the game in Steam, runs build_ipa.py, shows progress
    README.txt
    builder\\build.ps1           the same build from the command line
    builder\\build_ipa.py
    builder\\kit\\               the Mac kit, capstone.dll in place of libcapstone.dylib
    builder\\toolchain\\         bin\\clang.exe, bin\\ld64.lld.exe, lib\\clang\\23\\include, LICENSE.TXT
    builder\\python\\            python.exe and its library, trimmed
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import tarfile
import urllib.request
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

LLVM_VERSION = "23.1.6"          # the same as the Mac Builder's compiler (tools/build_toolchain.sh)
LLVM_MAJOR = LLVM_VERSION.split(".")[0]
LLVM_NAME = f"clang+llvm-{LLVM_VERSION}-x86_64-pc-windows-msvc"
LLVM_URL = f"https://github.com/llvm/llvm-project/releases/download/llvmorg-{LLVM_VERSION}/{LLVM_NAME}.tar.xz"
LLVM_SHA256 = "16af05919cf36958dfb4ddaa4fc4d9d4ff577f5daeb76bc112ea49cd8ced82b2"
LLVM_LICENSE_URL = f"https://raw.githubusercontent.com/llvm/llvm-project/llvmorg-{LLVM_VERSION}/llvm/LICENSE.TXT"
LLVM_LICENSE_SHA256 = "8d85c1057d742e597985c7d4e6320b015a9139385cff4cbae06ffc0ebe89afee"

PY_RELEASE = "20261124"          # the same Python as the Mac Builder's (tools/fetch_python.sh)
PY_VERSION = "3.12.16"
PY_NAME = f"cpython-{PY_VERSION}+{PY_RELEASE}-x86_64-pc-windows-msvc-install_only_stripped.tar.gz"
PY_URL = f"https://github.com/astral-sh/python-build-standalone/releases/download/{PY_RELEASE}/{PY_NAME.replace('+', '%2B')}"
PY_SHA256 = "96694b50dcfde13d56e40346ddaa552a9cd650290e9b933cecf83c1d82226960"
# what build_ipa.py and the lifter never use
PY_DROP = ["tcl", "include", "libs", "Scripts", "Lib/test", "Lib/idlelib", "Lib/tkinter",
           "Lib/turtledemo", "Lib/ensurepip", "Lib/lib2to3", "Lib/pydoc_data", "Lib/venv",
           "DLLs/_tkinter.pyd", "DLLs/tcl86t.dll", "DLLs/tk86t.dll", "pythonw.exe"]

# capstone versions to try, newest first: the kit's capstone is matched by its Python source
CAPSTONE_CANDIDATES = ["5.0.9", "5.0.8", "5.0.7", "5.0.6", "5.0.5", "5.0.4", "5.0.3", "5.0.2", "5.0.1"]

WINDOWS_BAD_CHARS = set('<>:"|?*\\')
APP_EXE = "FF7Recomp Builder.exe"
ALLOWED_EXE = {"clang.exe", "ld64.lld.exe", "python.exe", APP_EXE.lower()}


def say(text: str) -> None:
    print(text, flush=True)


def sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def fetch(url: str, cache: Path, want: str | None) -> Path:
    """A download, kept in cache, checked against its SHA-256."""
    cache.parent.mkdir(parents=True, exist_ok=True)
    if not cache.is_file():
        say(f"  downloading {url}")
        part = cache.with_name(cache.name + ".part")
        with urllib.request.urlopen(url) as r, open(part, "wb") as w:
            shutil.copyfileobj(r, w, 1 << 20)
        part.replace(cache)
    if want:
        h = hashlib.sha256()
        with open(cache, "rb") as f:
            for block in iter(lambda: f.read(1 << 20), b""):
                h.update(block)
        if h.hexdigest() != want:
            cache.unlink()
            sys.exit(f"{cache.name} does not match its checksum (downloaded again next time)")
    return cache


def tree_hash(base: Path, parts: list) -> str:
    h = hashlib.sha256()
    for part in parts:
        for p in sorted((base / part).rglob("*")):
            if p.is_file():
                h.update(p.relative_to(base).as_posix().encode() + b"\0")
                h.update(hashlib.sha256(p.read_bytes()).digest())
    return h.hexdigest()[:16]


def unix_text(data: bytes) -> bytes:
    return data.replace(b"\r\n", b"\n")


# ---------------------------------------------------------------- the kit

def capstone_wheel(version: str, cache: Path) -> zipfile.ZipFile:
    """capstone's win_amd64 wheel from PyPI, checked against the SHA-256 PyPI lists for it."""
    with urllib.request.urlopen(f"https://pypi.org/pypi/capstone/{version}/json") as r:
        info = json.load(r)
    for u in info["urls"]:
        if u["filename"].endswith("-win_amd64.whl"):
            path = fetch(u["url"], cache / u["filename"], u["digests"]["sha256"])
            return zipfile.ZipFile(path)
    raise LookupError(f"capstone {version} has no win_amd64 wheel")


def windows_kit(kit: Path, out: Path, cache: Path) -> None:
    if not (kit / "VERSION").is_file():
        sys.exit(f"no kit in {kit}: run tools/make_builder_kit.sh first")
    app_exe = kit / "app" / "FF7RecompBundled.app" / "FF7RecompBundled"
    if (kit / "app" / "FF7RecompBundled.app" / "Frameworks" / "libff7_guest.dylib").exists() \
            or b"_sub_00401000" in app_exe.read_bytes():
        sys.exit("the kit's app holds lifted game code: refusing")
    if out.exists():
        shutil.rmtree(out)
    shutil.copytree(kit, out, ignore=shutil.ignore_patterns("__pycache__", ".DS_Store"))

    # the same capstone as the Mac kit's: the release whose capstone/__init__.py it carries
    mine = unix_text((kit / "py" / "capstone" / "__init__.py").read_bytes())
    found = None
    for v in CAPSTONE_CANDIDATES:
        try:
            whl = capstone_wheel(v, cache / "capstone")
        except LookupError:
            continue
        if unix_text(whl.read("capstone/__init__.py")) == mine:
            found = (v, whl)
            break
    if not found:
        sys.exit("the kit's capstone matches none of " + ", ".join(CAPSTONE_CANDIDATES))
    version, whl = found
    say(f"  capstone {version} (matched by its source)")
    shutil.rmtree(out / "py" / "capstone")
    for name in whl.namelist():
        if name.startswith("capstone/") and not name.endswith("/"):
            dest = out / "py" / name
            dest.parent.mkdir(parents=True, exist_ok=True)
            dest.write_bytes(whl.read(name))
    if not (out / "py" / "capstone" / "lib" / "capstone.dll").is_file():
        sys.exit("capstone's wheel has no capstone.dll")
    # its own stamps: the player's lift is redone when the lifter's files change (build_ipa.py)
    (out / "LIFT_VERSION").write_text(tree_hash(out, ["lift", "py"]) + "\n")
    (out / "VERSION").write_text(tree_hash(out, ["app", "guest", "include", "lift", "py", "compile.args"]) + "\n")


# ---------------------------------------------------------------- the compiler, Python

def toolchain(out: Path, cache: Path) -> None:
    tar = fetch(LLVM_URL, cache / f"{LLVM_NAME}.tar.xz", LLVM_SHA256)
    say("  unpacking clang.exe, ld64.lld.exe and clang's headers")
    want_bin = {f"{LLVM_NAME}/bin/clang.exe", f"{LLVM_NAME}/bin/ld64.lld.exe"}
    inc = f"{LLVM_NAME}/lib/clang/{LLVM_MAJOR}/include/"
    with tarfile.open(tar, "r:xz") as t:
        for m in t:
            if not m.isfile() or not (m.name in want_bin or m.name.startswith(inc)):
                continue
            dest = out / m.name[len(LLVM_NAME) + 1:]
            dest.parent.mkdir(parents=True, exist_ok=True)
            with t.extractfile(m) as r, open(dest, "wb") as w:
                shutil.copyfileobj(r, w, 1 << 20)
    for f in ("bin/clang.exe", "bin/ld64.lld.exe", f"lib/clang/{LLVM_MAJOR}/include/stdint.h"):
        if not (out / f).is_file():
            sys.exit(f"LLVM's Windows release has no {f}")
    lic = fetch(LLVM_LICENSE_URL, cache / f"LLVM-{LLVM_VERSION}-LICENSE.TXT", LLVM_LICENSE_SHA256)
    shutil.copy(lic, out / "LICENSE.TXT")


def python(out: Path, cache: Path) -> None:
    tar = fetch(PY_URL, cache / PY_NAME, PY_SHA256)
    with tarfile.open(tar, "r:gz") as t:
        for m in t:
            if not m.isfile() or not m.name.startswith("python/"):
                continue
            dest = out / m.name[len("python/"):]
            dest.parent.mkdir(parents=True, exist_ok=True)
            with t.extractfile(m) as r, open(dest, "wb") as w:
                shutil.copyfileobj(r, w, 1 << 20)
    for d in PY_DROP:
        p = out / d
        if p.is_dir():
            shutil.rmtree(p)
        elif p.exists():
            p.unlink()
    for p in list(out.rglob("__pycache__")):
        shutil.rmtree(p, ignore_errors=True)
    for p in (out / "Lib" / "site-packages").glob("pip*"):
        shutil.rmtree(p, ignore_errors=True)
    if not (out / "python.exe").is_file():
        sys.exit("Python's Windows build has no python.exe")


# ---------------------------------------------------------------- the window

def app(version: str, out: Path, prebuilt: Path | None) -> None:
    """windows/builder/app as one exe for win-x64 that carries its own .NET runtime."""
    if prebuilt:
        shutil.copy(prebuilt, out)
        return
    # on PATH, else where dotnet-install and the macOS installer put it
    dotnet = shutil.which("dotnet") or next(
        (str(p) for p in (Path.home() / ".dotnet" / "dotnet", Path("/usr/local/share/dotnet/dotnet"))
         if p.is_file() and os.access(p, os.X_OK)), None)
    if not dotnet:
        sys.exit("the Builder's window needs the .NET SDK, 10 or later (brew install --cask dotnet-sdk), "
                 "or give --app with a FF7Recomp Builder.exe built elsewhere")
    numeric = re.match(r"\d+(\.\d+){0,3}", version)
    pub = ROOT / "build-builder" / "windows-app"
    if pub.exists():
        shutil.rmtree(pub)
    say("  dotnet publish (win-x64, self-contained, one file)")
    subprocess.run([dotnet, "publish", str(ROOT / "windows" / "builder" / "app" / "FF7RecompBuilder.csproj"),
                    "-c", "Release", "-o", str(pub), "--nologo", "-v", "quiet",
                    f"-p:Version={numeric.group(0) if numeric else '0.0.0'}",
                    f"-p:InformationalVersion={version}",
                    "-p:IncludeSourceRevisionInInformationalVersion=false",
                    f"-p:BaseIntermediateOutputPath={ROOT / 'build-builder' / 'windows-app-obj'}/",
                    f"-p:BaseOutputPath={ROOT / 'build-builder' / 'windows-app-bin'}/"],
                   check=True, env={**os.environ, "DOTNET_CLI_TELEMETRY_OPTOUT": "1", "DOTNET_NOLOGO": "1"})
    exe = pub / APP_EXE
    if not exe.is_file():
        sys.exit(f"dotnet publish made no {APP_EXE}")
    shutil.copy(exe, out)


# ---------------------------------------------------------------- checks, the zip

def check(top: Path) -> None:
    home = str(Path.home())
    names = {}
    for p in sorted(top.rglob("*")):
        rel = p.relative_to(top).as_posix()
        if p.is_symlink():
            sys.exit(f"a link Windows can't take: {rel}")
        last = p.name
        if any(c in WINDOWS_BAD_CHARS for c in last) or last.endswith((".", " ")):
            sys.exit(f"a name Windows can't hold: {rel}")
        low = rel.lower()
        if low in names:
            sys.exit(f"two names that differ only in case: {names[low]}, {rel}")
        names[low] = rel
        if p.is_file():
            if last.lower().startswith("ff7_en") or last.lower().endswith(".lgp") \
                    or (last.lower().endswith(".exe") and last.lower() not in ALLOWED_EXE):
                sys.exit(f"the zip would hold a game file: {rel}")
            if p.suffix.lower() in (".py", ".txt", ".ps1", ".cmd", ".args", ".json", ".h", ".c", ".tbd"):
                if home.encode() in p.read_bytes():
                    sys.exit(f"{rel} holds a path of this machine ({home})")


def crlf(data: bytes) -> bytes:
    return unix_text(data).replace(b"\n", b"\r\n")


def pack(stage: Path, out: Path) -> None:
    out.parent.mkdir(parents=True, exist_ok=True)
    part = out.with_name(out.name + ".part")
    with zipfile.ZipFile(part, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
        for p in sorted(stage.rglob("*")):
            if p.is_file():
                z.write(p, p.relative_to(stage.parent).as_posix())
    part.replace(out)


def main() -> int:
    a = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    a.add_argument("version", nargs="?", help="the release, such as 0.5.5")
    a.add_argument("--kit", type=Path, default=ROOT / "build-builder" / "kit")
    a.add_argument("--kit-only", action="store_true", help="make build-builder/kit-windows and stop")
    a.add_argument("--out", type=Path, default=ROOT / "build-builder" / "release")
    a.add_argument("--cache", type=Path, default=ROOT / "build-toolchain" / "windows")
    a.add_argument("--app", type=Path, help=f"a {APP_EXE} built elsewhere (default: dotnet publish here)")
    args = a.parse_args()

    if args.kit_only:
        dest = ROOT / "build-builder" / "kit-windows"
        windows_kit(args.kit, dest, args.cache)
        check(dest)
        say(f"Windows kit {(dest / 'VERSION').read_text().strip()} in {dest}")
        return 0
    if not args.version:
        a.error("give the release version, or --kit-only")

    stage = ROOT / "build-builder" / "windows" / "FF7Recomp Builder"
    if stage.parent.exists():
        shutil.rmtree(stage.parent)
    b = stage / "builder"
    b.mkdir(parents=True)
    say("== the kit")
    windows_kit(args.kit, b / "kit", args.cache)
    say("== the compiler")
    toolchain(b / "toolchain", args.cache)
    say("== Python")
    python(b / "python", args.cache)
    say("== the Builder")
    shutil.copy(ROOT / "mac" / "builder" / "build_ipa.py", b / "build_ipa.py")
    src = ROOT / "windows" / "builder"
    (b / "build.ps1").write_bytes(crlf((src / "build.ps1").read_bytes()))
    app(args.version, stage / APP_EXE, args.app)
    readme = (src / "README.txt").read_text(encoding="utf-8").replace("@VERSION@", args.version)
    (stage / "README.txt").write_bytes(crlf(readme.encode()))
    (stage / "builder" / "VERSION").write_text(args.version + "\n")
    check(stage)
    zip_path = args.out / f"FF7Recomp-Builder-Windows-{args.version}.zip"
    say("== packing")
    pack(stage, zip_path)
    data_hash = hashlib.sha256()
    with open(zip_path, "rb") as f:
        for block in iter(lambda: f.read(1 << 20), b""):
            data_hash.update(block)
    say(f"{zip_path} ({zip_path.stat().st_size / 1e6:.0f} MB), kit {(b / 'kit' / 'VERSION').read_text().strip()}")
    say(f"{data_hash.hexdigest()}  {zip_path.name}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
