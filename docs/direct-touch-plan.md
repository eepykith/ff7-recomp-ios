# Direct touch: one full-screen game you play by touching it

Status: experimental branch. Phase 1 and the battle tray built; phase 1's gaps closed 2026-12-16.

## The idea

Today the game and the companion are two surfaces: the picture with a see-through pad over it,
and the status panel beside or below it, where taps already drive battles (direct battle taps).
Direct touch fuses them. The game fills the screen, there is no pad, and you touch what you see:

- touch a battle command, spell, item or enemy to use it;
- touch a dialog choice to pick it, anywhere else to move the text on;
- touch a menu entry to open it;
- drag to walk, touch a person or thing to go to it and talk or examine;
- the companion's information comes to the game screen as a thin strip and a pull-up sheet.

Decisions so far (2026-12-10):

- **Landscape only** (changed 2026-12-10): every device plays on its side, the iPhone Duo open
  or shut and an iPad too. No upright play on this branch; the status panel becomes the sheet.
- **The pad goes away on this branch.** No Pad / Direct touch setting; a Bluetooth controller
  still works alongside.
- **Run by dragging further** from where the drag started (Cancel held while walking).
- **The sheet puts the game in near-pause slow motion** rather than pausing it (see phase 5).
- **Not offered to Android.** The hit map lives in our core only.
- **The game's own rules stay in charge.** As with direct battle taps, a touch never does
  anything the game didn't allow: it becomes the presses a player would make (cursor steps,
  then OK), measured against the game's cursor after each step. Mods that change menus,
  commands or text keep working.

## How a touch reaches the game

```
finger (UIKit points)
  → picture coordinates (undo the letterbox, Stretch to fill, the Duo's fold)
  → game coordinates (640 × 480, or the widescreen 853 × 480)
  → what is there (hit test against what the core says is on screen)
  → an intent ("command 2", "enemy 5", "choice 1", "walk to object 7")
  → the game thread turns it into pad presses, re-reading the cursor every step
```

Two new pieces:

1. **Touch layer (app, Swift).** One UIView over the Metal view that replaces `TouchPadView`'s
   pad. It does the coordinate change (the inverse of `PlayLayout`'s picture rect and the
   Stretch / fill scale in `GameHostView`) and recognises the gestures below. It sends either an
   intent (to the core) or raw buttons / a stick (to `PadInput`).
2. **Hit map (core, C++).** Each frame the game thread publishes what can be touched, in game
   coordinates: a small list of `{kind, id, rect}`. The app hit tests against the latest copy.
    This keeps knowledge of the game's memory in the core, where `battle_menu.cpp` already is.

`ff7_companion_command` (and its battle menu branch) already carries taps from the panel to the
game thread; the new intents ride on it.

## Gestures

Kept few, and the same everywhere, so nothing needs to be taught twice.

| Gesture | Does |
| --- | --- |
| Tap on something touchable | Act on it (pick, target, talk, examine) |
| Tap on nothing | OK (moves text on, confirms what the cursor is on) |
| Drag | Walk: a stick that starts under your finger, not drawn (a faint ring while held) |
| Drag, then lift | Stop |
| Two-finger tap | Back (cancel, close) |
| Swipe up from the bottom edge | The companion sheet (Status, Materia, Map, Items, Missables, Guide) |
| Swipe down from the top edge | The game's menu (Triangle / Y) |
| Drag far from where it started | Run (Cancel held while walking) |
| Three-finger tap | Switch (Triangle in battle: pass to the next ready member) |

The drag stick sends an analog value through `PadInput` (lx / ly; today only a controller
fills them), so FFNx's analogue movement walks at any angle; without it, the nearest of the
8 directions.

## Phases

Each phase is playable on its own; the gesture table covers whatever the later phases haven't
reached yet.

### Phase 1: no pad, gestures on the picture (about 3 to 5 days)

- Remove the pad from the play view, its settings (buttons shown, size and layout) and its
  editor; keep a controller working.
- Touch layer with the gesture table and the coordinate change; the drag stick through `PadInput`.
- Landscape only; the picture is as large as the screen allows.
- The status panel's buttons (Save, Load, Speed, No battles...) move into the sheet.

Done when the whole game can be played, clumsily, with gestures alone.

Gaps closed (2026-12-16, the user's choices):

- **Buttons no gesture has** go in a second row of the sheet's buttons: Start, Select, Next slot
  (the core's Select + Right) and Run away (holds L1 + R1 until the battle ends or it is tapped
  again; `PadInput.setHeld`).
- **A tap beside the open sheet is OK**, as on the game; the sheet closes with its button or by
  dragging it down.
- **TV mode:** the game goes to the TV and the device becomes the touch surface (a dark screen,
  "Playing on the TV"), with the gestures, the battle tray and the sheet.
- The user guide (docs/GUIDE.md) describes gestures and the sheet; the pad, Side by side and the
  side tray are gone from it.
- **Tifa's reels in the battle tray:** the core's "bm" snapshot has `reels` for window 0x1B
  (byte 0xDC3BAC the reels; 0xDC3A58+i each reel's strip, 16 symbols at 0x91EAD0+16*strip, 0 Miss
  1 Hit 2 Yeah!; s16 0xDC3C00+2i the position, a symbol every 4, row r shows strip[(r - pos/4) & 15],
  row 2 counts; 0xDC3C18+i stopped; 0xDC3C24 how many are; drawn by 0x6E3135). The tray draws the
  reels with Stop/OK (an OK press). Cait Sith's slots (0x6E2170, the 0x91E9D8 strips) are not done:
  the tray still goes down for them.

### Phase 2: touch the game's own windows (about 1 to 2 weeks)

The 2D windows FF7 draws are rectangles in game coordinates, and the core can already read most
of their contents.

- **Battle tray (done instead of taps on the game's battle windows).** The same tray as main
  (merged from main on 2026-12-15): over the game's own battle windows, the whole width, from
  their top (y 342 of 480) down, so the fighters stay in view. It stays up the whole battle:
  the party with HP, MP and Limit, Back and Switch, and the panel's battle menu, driven by the
  existing direct battle taps; between turns the enemy's details. Enemy HP sits top left. Its
  handle puts it away for the turn; it makes way for windows it doesn't draw (slot reels),
  where gestures take over. `GameHost/BattleTray.swift`, settings under Settings › Battle.

  ![The battle tray](media/battle-tray-wide.png)
- **Dialog and choices.** `text_box_data` (FFNx `ff7.h`) has each window's position and size;
  `field_cursor_pos_x/y` the choice hand. A tap inside a choice window picks the line under
  the finger (row from `current_line_row` / the font height); a tap elsewhere is OK.
- **Main menu, shops, save screens.** The menu module's panes and cursors (FFNx lists some,
  e.g. the name pane's rows); hit map entries pane by pane, most-used first: the top-level
  list, Item, Magic, Materia, Equip, then shops and the save screen.

Done when battles can be fought, dialogs answered and the main menu used with taps on what is
shown.

### Phase 3: touch enemies and allies in battle (about 1 week, risk: RE)

Project each actor's position to the screen.

- `battle_model_state` (and the small one) per actor; actor positions and the camera:
  `battle_camera_position`, `battle_camera_focal_point` (FFNx `ff7.h`), and the view /
  projection the game hands the renderer.
- Simplest robust path: FFNx sees every model draw with its matrices. Record each battle
  model's transformed bounding box as it is drawn and publish it in the hit map. This avoids
  re-deriving the camera math and follows camera moves exactly.
- A tap on an enemy while targeting aims the hand there (0xDC3C98 / 0xDC3C9C, mode 0) and
  presses OK; outside targeting it starts the default action (Attack) on it.

### Phase 4: field and world map, tap to go there (about 1 to 2 weeks, risk: RE)

- Field objects (`field_objects`, `field_event_data.model_pos`) and the field camera
  (`field_camera_data`, `field_camera_rotation_matrix`); or, as in phase 3, the models' drawn
  bounding boxes.
- Touchable: people and objects with a talk / examine script, and the exits (the gateway
  lines) and the red / green arrows the game already marks.
- A tap walks straight toward the target with the drag-stick path, stopping when the game's
  "can talk" check is near (`field_check_collision_with_target`), then OK. Straight line first;
  route finding on the walkmesh only if it proves needed.
- World map: tap a place to walk or fly toward it (the panel's world map already has positions).

### Phase 5: the companion on the game screen (about 1 week)

- In battle, a thin strip at the bottom or side edge: party HP / MP / ATB, queued members, the
  weakness badges.
- The sheet (swipe up): the companion tabs as they are, and the guide. While it is open the game
  runs in near-pause slow motion through the speed hack the Slow button already uses
  (`GameHacks::companionSetSpeed`, which reaches 0.25× today): about 0.1×, without the
  "Speed:" popup, and the earlier speed comes back when the sheet closes. Check that FFNx's
  speed hack and audio hold up that slow; fall back to 0.25× if not.
- The enemy ticker and missable warnings as small banners at the top of the picture, as the
  achievement banner does.

## Risks

- **Precision.** FF7's menu rows are small on a phone (about 4 to 5 mm at 640 × 480 on a
  6-inch screen). Hit rows generously, snap to the nearest row, and let a slide move the
  highlight before lift (the panel's red outline idea) so a near miss can be corrected.
- **Ambiguity of "tap on nothing".** OK on an empty tap is convenient but can confirm things by
  accident (Buy, Save over). Where a window is open, a tap outside it does nothing; OK only
  when no touchable thing and no window is there, i.e. dialogs and the open field.
- **RE cost** for phases 3 and 4. The drawn-bounding-box route keeps it to finding which draw
  belongs to which actor.
- **Mods.** Mods that move or restyle windows (e.g. a larger font) change the rectangles. Read
  positions from memory or draws, never hard-code them.
- **Minigames** (Chocobo racing, the bike, snowboarding, Fort Condor, the submarine) each read
  the pad their own way. Phase 1 gestures keep them playable; give the worst ones their own
  touch scheme later.

## Settled questions (2026-12-10)

- Run: drag further from the start.
- Landscape only. (First "Duo upright: fill the height, crop the sides"; the crop cut dialog
  boxes in two, so upright play was dropped instead.)
- The sheet: near-pause slow motion, not a pause.
- Upstream: not offered to Android.
