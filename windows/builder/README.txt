FF7Recomp Builder for Windows @VERSION@
=====================================

Builds FF7Recomp.ipa, FINAL FANTASY VII for iPhone and iPad, from your own Steam copy of the game.
The Builder contains no game code and no game files. The IPA it makes holds the game built from
your copy and your game files: it is for your own devices only. Never share it.

1. Install FINAL FANTASY VII from Steam on this PC (unpatched: if you use 7th Heaven or other
   mods, verify the game's files in Steam first).
2. Double-click "Build FF7Recomp.cmd". If Windows asks whether to run it, choose Run (More info,
   then Run anyway, if SmartScreen shows "Windows protected your PC").
3. The Builder finds the game in your Steam libraries (or asks for the "FINAL FANTASY VII Steam
   Edition" folder), translates and compiles it for iOS/iPadOS, and writes FF7Recomp.ipa next to
   "Build FF7Recomp.cmd". The first build takes a few minutes and needs about 5 GB free; the IPA
   is about 3 GB.
4. Sideload FF7Recomp.ipa with Sideloadly or AltStore (AltServer for Windows), and keep the
   com.apple.developer.kernel.extended-virtual-addressing entitlement when it is re-signed.

Its working files are in %LOCALAPPDATA%\FF7Recomp Builder\work (kept so the next build is quicker;
safe to delete).

More: https://github.com/eepykith/ff7-recomp-ios

FF7Recomp for iOS is GPL-3.0. The Builder uses LLVM's clang and lld (Apache 2.0 with LLVM
exceptions, builder\toolchain\LICENSE.TXT), CPython (PSF licence, builder\python\LICENSE.txt),
Capstone and pefile. Not affiliated with or endorsed by Square Enix. FINAL FANTASY is a trademark
of Square Enix.
