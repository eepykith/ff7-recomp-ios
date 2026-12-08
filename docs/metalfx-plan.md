# MetalFX upscaling: research and plan

Roadmap: "Later — MetalFX upscaling for less heat and longer battery". The measured reason for it: at 120 FPS the game is GPU-bound (`bgfx::frame` waits 3–5 ms and grows as the Duo warms).

## How the picture is drawn today

All in the core (`external/ff7-recomp-core`):

1. **Render.** FFNx (`external/FFNx/src/renderer.cpp`) draws every frame into `backendFrameBuffer`: an `RGBA16` (16-bit unorm) colour target plus `D32F` depth.
   - Its size is the game's 640×480 (or the 16:9 width) × `scalingFactor`.
2. **Scale.** `FFNx.toml` has `internal_resolution_scale = 0`, so `recalcInternals()` picks `round(viewHeight / 480)`.
   - Example: the Duo closed (1398 px tall) renders at 3× = 1920×1440, slightly *more* than the screen.
3. **Shrink.** When the framebuffer is over 2× the view, `renderFrame()` shrinks it in BLIT passes (`downsampleTargets`).
4. **Present.** One `POSTPROCESSING` pass (colour gamut, see `src/apple/renderer_srgb_backends.cpp`) samples that texture onto the CAMetalLayer's drawable through bgfx's Metal backend (`external/bgfx/src/renderer_mtl.cpp`, metal-cpp).

So the GPU shades about a native-resolution frame of 3D, and then some. That pixel cost is what MetalFX would cut.

## Which MetalFX

| Scaler | Needs | Fit for FF7 |
|---|---|---|
| **Spatial** (`MTLFXSpatialScaler`, iOS 16+) | colour only | **Yes**: this is the one |
| Temporal / temporal denoised | motion vectors, depth, jitter | No: the game passes pre-transformed vertices and pre-rendered backgrounds, so there are no motion vectors to give it |
| Frame interpolation (iOS 26) | motion vectors, depth | No, for the same reason |

The spatial scaler is edge-adaptive, like FSR 1.
- **Its weak spot:** small text and the 320×240 pre-rendered backgrounds. Upscaling only 1.5×, from 2× to the native 3×, keeps that mild. Upscaling from 1× (640×480) would look soft, so it isn't offered.
- **Unknowns:** the device has to pass `MTLFXSpatialScalerDescriptor.supportsDevice`, and the Simulator likely has no MetalFX. Both fall back to today's path.

## Step 0: measure first (no code)

Before building anything, check that resolution is the cost.
1. On the Duo at 120 FPS with Performance stats on, set `internal_resolution_scale = 2` and then `= 3` in the game folder's `FFNx.toml`.
2. Compare the `bgfx::frame` wait and the share of frames on time, in a field, a battle and the world map.

- **If 2× is clearly cheaper:** MetalFX is worth it. Rendering at 2× is 44% of the pixels of 3×.
- **If it isn't:** the cost is elsewhere (HD mods' textures, lighting, the post pass), and MetalFX won't help. Stop here.

## Plan

### 1. bgfx: a hook between views (new `patches/apple/bgfx.patch`)
bgfx owns the command buffer, and a second queue can't be ordered before its present without events. So the scaler has to be encoded on bgfx's own command buffer:
- **Add a call.** Add `bgfx::setViewNativePass(ViewId, callback, user, srcTexture, dstTexture)`.
- **Run it.** In `RendererContextMtl::submit`, when that view starts (`viewChanged`), it:
  1. calls `endEncoding()`;
  2. calls the callback with the `MTL::CommandBuffer*` and the two textures' `MTL::Texture*` (`m_textures[idx].m_ptr`);
  3. lets the view go on as usual.
- **Keep it generic.** The patch stays small and knows nothing about MetalFX. Add `bgfx` to `tools/apple/apply.sh`.

### 2. Core: the MetalFX pass (`src/apple/metalfx_upscale.mm`, Objective-C++)
- **Create the scaler** on first use, and again when the sizes change.
  - It is an `MTLFXSpatialScaler` with input = framebuffer size and output = view size.
  - Colour processing is `perceptual`, since the framebuffer holds the game's display-referred colours. Use `linear` when `bIsHDR`.
- **Fall back** to today's path when `supportsDevice` is false or the scaler can't be made. Log it once to `engine.log`.
- **Check the formats at run time.** Check `RGBA16Unorm` input/output against the scaler's `colorTextureUsage`/`outputTextureUsage`. If they're refused, make the output `RGBA16F`.

### 3. FFNx: use it (in `patches/apple/FFNx.patch`)
- **Config.** Add the key `metalfx_upscale` (bool, default false) to `cfg.cpp`.
- **Scale.** In `recalcInternals()`, when it's on, use `scalingFactor = max(1, autoScale - 1)`, at least 2 where the auto scale is 3 or more. Skip MetalFX when the result is ≥ the auto scale (small views gain nothing).
- **Output texture.** In `prepareFramebuffer()`, create `upscaledTexture`:
  - size: the view (aspect-corrected `viewWidth`×`viewHeight`, scaled from the framebuffer so the aspect matches);
  - flags: `BGFX_TEXTURE_RT | BGFX_TEXTURE_COMPUTE_WRITE`, which gives it shader-write usage.
  - With MetalFX on, there are no `downsampleTargets`.
- **Wire it in.** In `renderFrame()`, register the native pass on the post view (source `backendFrameBufferRT[0]`, destination `upscaledTexture`). Then sample `upscaledTexture` in place of `frameTexture`. The UVs stay 0…1, so the existing vertex math is unchanged.
- **MSAA.** If `enable_antialiasing` is ever set, the input is the resolved texture (bgfx's `m_ptr`). iOS ships it at 0.

### 4. App: the option
- **Setting.** Add "Upscaling: Off / MetalFX" to the graphics settings in `GameOptions`.
- **Saving it.** It's written to `FFNx.toml` through `GameFiles` (`metalfx_upscale`), like the frame rate, and read at Play.
- **Help text:** "Renders at a lower resolution and sharpens it up: cooler and longer battery, slightly softer text."
- **Hidden when unsupported.** Hide the option when `MTLFXSpatialScalerDescriptor.supportsDevice` is false.

### 5. Test (Duo device, not the Simulator)
- **Same spots, three ways.** Compare the step-0 fields, battle and world map at Off, at 2× with no upscale, and at 2× + MetalFX:
  - `bgfx::frame` wait;
  - frames on time at 120;
  - heat over 10 minutes.
- **Look.** Check menus, dialogue text, the battle UI and pre-rendered backgrounds side by side.
- **Layouts.** Test:
  - 4:3 and 16:9;
  - the Duo closed, upright with the panel, and open (the view size changes, so the scaler is remade);
  - the companion panel (its swap chain must be untouched).
- **Edge cases.** Test movies (the YUV path), and HD mods on and off.

### Order of work
Step 0, then 1 + 2 together, then 3. Ship 4 behind the option, default Off, until 5 says it looks right. Core changes go to `eepykith/ff7recomp-core` as a core release, then the app picks it up.

## Risks
- **The look:** sharpening halos around text and the pre-rendered backgrounds. The option is off by default, and the 1.5× ratio keeps it mild.
- **Too big a gain to hope for:** if the frame cost is mostly the post pass or the textures, the savings are small. Step 0 answers this.
- **Carrying the patch:** the bgfx patch has to be carried across bgfx updates, and it's an addition only.

## Step 0 results (2026-12-03, Duo upright unfolded portrait, window 1902×1427, 120 FPS, same save state)

| Scale | Framebuffer | Field frame work | of which `bgfx::frame` | Limiter wait |
|---|---|---|---|---|
| 4 | 2560×1920 | 6.28 ms | 3.42 ms | 2.13 ms |
| 3 (auto here) | 1920×1440 | 9.45 ms | 5.37 ms | 0.39 ms |
| 2 | 1280×960 | 9.71 ms | 5.24 ms | 0.25 ms |

Steady field samples only (119–121 game frames/s, 10–11 each); iOS heat nominal throughout. Battles ran at 60 with almost no wait.

**Reading:** halving the pixels (3 → 2) saved nothing, and scale 4 measured cheaper than both. So the `bgfx::frame` wait isn't pixel shading, and MetalFX, which only lowers the pixel count, would not help this. Logs in `build-measure/` (git-ignored).

**Unknown:** what the wait is. It could be a fixed per-frame GPU cost (passes, texture uploads, HD mod textures), the drawable wait (`nextDrawable`), or pacing feedback once work is over budget. Separating them needs GPU timestamps: an Instruments Metal System Trace on the Duo (`xctrace`), or `GPUStartTime`/`GPUEndTime` per command buffer added to Performance stats.

**MetalFX is on hold** until that shows the frame is pixel-bound.

**Repeat at scale 4, Duo warm (heat "fair"):** CPU 3.20 ms, blocked 4.45 ms (rising from 3.7 to 5.1 within the run), on time 92%. The first scale 4 run's 3.42 ms was mostly a cool Duo. Raising the GPU load doesn't buy back time: the wait is about 4–5 ms at every scale and grows with heat.

## Metal System Trace (2026-12-03, field, auto scale = 3, 120 FPS; ~2 s / 241 frames before the Wi-Fi link dropped)

`build-measure/field-scale3-mst.trace`. GPU time per frame, A20 Pro:

| Work | GPU ms / frame |
|---|---|
| Game: blit (uploads) | 0.12 |
| Game: Render Command 1 | 0.66 |
| Game: **Render Command 2 (the scene into the 1920×1440 framebuffer)** | **3.55** (worst 5.3) |
| Game: Render Command 3 (post pass to the drawable) | 0.58 |
| Game: vertex, all passes | 0.25 |
| **backboardd (the compositor: 3 fragment passes + an offscreen pass + compute)** | **~2.3** |
| **Total** | **~7.4 of 8.33** |

- **The GPU is about 89% busy at 120**, so it is the limit after all, with little headroom. The step-0 test measured how long `bgfx::frame` blocks, which is gated by the drawable and vsync, not GPU time. That's why it hid the effect of render scale.
- **The Render Command 3 gap:** the game's post pass is created about 6–7 ms after the scene pass in each frame (CPU-to-GPU latency 4.3 ms). That gap is `bgfx::frame` waiting for the next drawable.
- **The compositor costs about 2.3 ms a frame**, because the game's layer isn't sent direct to the display (`Direct to Display: No`). The likely cause is the app's own effects around the Metal view (screen glow, reflection), which make Core Animation composite and render offscreen every frame.
- **Next check:** the same trace at scale 2, to see whether Render Command 2 drops with the pixel count. If it does, MetalFX is back on. Separately, cutting the compositor's 2.3 ms (direct-to-display with no glow or reflection) could be the cheapest win.

## Scale 2 trace (USB, 11 s, 1327 frames, heat "fair")

| GPU ms / frame | Scale 3 | Scale 2 |
|---|---|---|
| Game scene pass (Render Command 2) | 3.55 | **2.03** (−43%, matches 44% fewer pixels) |
| Game other passes + uploads + vertex | 1.61 | 2.20 |
| backboardd compositing | 2.45 | 2.95 |
| Total | ~7.6 | ~7.2 |

- **The scene pass is pixel-bound:** fewer pixels made it 43% cheaper.
- **Everything else got slower** at scale 2 by about the same amount, including work whose size didn't change (the post pass, the compositor). That is iOS lowering the GPU clock when there's less work: the GPU stays about as busy, at a lower clock. That's why the wait and the frame rate didn't move in step 0.
- **So MetalFX's gain would be power and heat (a lower clock), not frame time**, which is the roadmap's stated goal. Measuring it needs a power or heat comparison (the Power Profiler template, or heat over a 10-minute run), not frame timing. MetalFX's own GPU cost has to be paid out of the saved ~1.5 ms.
- **The compositor (~2.5 ms/frame) is as big as the MetalFX saving**, and getting the game layer direct to the display could remove most of it. Worth checking first.

## Power (on-device Power Profiler, unplugged, brightness 29%, field at 120 FPS, same save state)

| | Scale 3 (today) | Scale 2 |
|---|---|---|
| Battery drain | **15.1%/hr** (15.5 and 14.8 in two field stretches) | **12.4%/hr** (13.0, 12.3, 12.0 over 70 s) |
| Game's GPU impact (Apple's relative scale) | 3.0 | 2.2 |
| Game's CPU / display impact | 0.5–0.8 / 1.3–1.4 | 0.4–0.5 / 1.3–1.4 |
| GPU busy | 61% | 65% |

- **Scale 2 uses about 18% less battery** in the field (−2.7 %/hr), and the game's GPU impact drops by about 27%.
- **GPU busy % stays the same**, which confirms that iOS lowers the GPU clock rather than finishing sooner. The saving shows up as power, not frame time.
- **The reference point for MetalFX:** rendering at 2× and upscaling to the screen would keep most of this 2.7%/hr, minus MetalFX's own GPU cost, while giving back the sharpness. Without MetalFX, scale 2 is simply softer.
- **Battles (60 FPS) at scale 3:** 11.6%/hr. Not measured at scale 2.
- **Caveats:** these are short runs (22–70 s) in separate sessions. The Duo started at different temperatures. iOS rounds battery drain coarsely.

**Verdict: MetalFX is worth building** for the battery and heat goal. The next measurement is the same Power Profiler run with the MetalFX build, against these two rows.

## Built (2026-12-03)

How it landed, where it differs from the plan above:

- **bgfx** (`patches/apple/bgfx.patch`, new): `bgfx::nativeBlit(view, fn, user, dst, src)` queues a
  blit item that, on the render thread, ends bgfx's blit encoder and calls `fn(commandBuffer,
  srcTexture, dstTexture, user)` with the Metal objects. Blit items run at the start of their
  view, before its draws, every frame. Textures that are both render targets and compute-write
  get private storage.
- **Core** (`src/apple/metalfx_upscale.mm`): built as its own static library, `libff7_metalfx.a`,
  because FFNx's Win32 prelude defines `BOOL` as `int`. The iOS repo's link script adds it to the
  bundle and links `-framework MetalFX` (also in `ios/project.yml`).
- **FFNx** (`patches/apple/FFNx-metalfx.patch`, a separate patch applied after `FFNx.patch`, so
  that one stays as it was): `metalfx_upscale` in FFNx.toml. With the automatic scale at 3x or
  more, `recalcInternals` renders one scale lower and asks the core for a scaler; the output is
  an RGBA16F texture at the view's height; `renderFrame` queues the upscale on the post view and
  the post pass samples the output 1:1. If MetalFX says no, the full scale comes back.
- **App**: Settings › Display › MetalFX upscaling, off by default, shown only where
  `MTLFXSpatialScalerDescriptor.supportsDevice` is true; written to FFNx.toml at Play.
- The renderer files are CRLF: edit them byte for byte (perl/binary), or the FFNx patch's
  already-applied check fails.

## Duo test (2026-12-03, test IPA 0.5.3a-metalfx-test1)

- Works: `[metalfx] upscaling 1280x960 to 1901x1426`; the picture is sharp (field, battle).
  When the window grew for a few seconds (2676x2007), it switched to 3x upscaled to that, and back.
- Pacing, field at 120: 87% of presents on time (3x: 57%, plain 2x: 92%).
- **Power, same setup as above (73 s in the field, 119.8 FPS): 17.1 %/hr** (16.9 and 17.3 in two
  halves); the game's GPU impact 3.6; GPU busy 64%.

| | Scale 3 | Scale 2 | **2x + MetalFX** |
|---|---|---|---|
| Battery drain | 15.1 %/hr | 12.4 %/hr | **17.1 %/hr** |
| Game's GPU impact | 3.0 | 2.2 | **3.6** |

**Verdict: on the Duo, MetalFX spatial costs more than it saves.** Rendering 2x saves ~1.5 ms of
scene shading a frame, and the spatial scaler at 1901x1426 (RGBA16 in, RGBA16F out, at 120 FPS)
costs more than that. The game's scene is too cheap for an ML-free upscaler of this size to pay
off. It still gives better pacing than 3x, so it is not useless, but it is not the battery
option the plan wanted. Not measured: the scaler's own GPU time (a Metal System Trace would show
it as its own compute encoder), and whether 8-bit formats (BGRA8 in/out) make it cheaper.

### 60 FPS with MetalFX (same session, 62 s in the field, 60.0 FPS)

| 2x + MetalFX | 120 FPS | 60 FPS |
|---|---|---|
| Battery drain | 17.1 %/hr (16.9, 17.3) | **12.0 %/hr** (10.7, 13.4) |
| Game's GPU impact | 3.6 | 1.5 |
| Game's display impact | 1.4 | 0.5 |
| Game's CPU impact | 0.5 | 0.3 |
| GPU busy | 64% | 25% |

60 FPS saves ~30% (−5.1 %/hr): the GPU does half the frames, and the screen refreshes at
60 Hz, which shows as the display impact dropping from 1.4 to 0.5. The halves of the 60 FPS run
differ by 2.7 %/hr, so treat 12.0 as ±1.5.

## Shelved (2026-12-03)

Not worth it on the Duo at 120 FPS. The work is kept as two local git stashes, not committed:

- core repo (`external/ff7-recomp-core`): "metalfx shelved 2026-12-03 …" with `src/apple/metalfx_upscale.mm`,
  `patches/apple/bgfx.patch`, `patches/apple/FFNx-metalfx.patch`, `cmake/ffnx.cmake`, `tools/apple/apply.sh`
- iOS repo: "metalfx shelved 2026-12-03 …" with the Settings toggle (GameOptions, SettingsView),
  `ios/project.yml` and `tools/darwin_link_metal_boot.sh`

To bring it back: `git stash list` in each repo, `git stash apply stash@{N}`, then
`bash tools/apple/apply.sh` in the core (it applies the two patches) and rebuild. The
dependencies (FFNx, bgfx) were reverted to plain `FFNx.patch` / Android patches.
Leads not tried: the scaler's own GPU time in a Metal System Trace, BGRA8 formats, MetalFX only
at 60 FPS.
