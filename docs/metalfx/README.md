# MetalFX upscaling (shelved 2026-12-03)

Shelved because render scale 2x + MetalFX used more battery than plain 3x
(17.1 vs 15.1 %/hr at 120 FPS). The plan and measurements are in
[../metalfx-plan.md](../metalfx-plan.md). Exported from git stashes on 2026-12-08.

| Patch | Repo | Base commit | What |
|---|---|---|---|
| `metalfx-core.patch` | ff7recomp-core | `4e36e45` (v1.1.3) | `src/apple/metalfx_upscale.mm`, FFNx and bgfx patches, cmake and apply.sh |
| `metalfx-app.patch` | ff7-recomp-ios | `bee2d59` | Settings toggle, GameOptions, MetalFX link |

To bring it back, apply each to its base, then rebase onto the current main:

```bash
git -C ../ff7recomp-core switch -c metalfx 4e36e45
git -C ../ff7recomp-core apply "$PWD/docs/metalfx/metalfx-core.patch"
git switch -c metalfx bee2d59 && git apply docs/metalfx/metalfx-app.patch
```
