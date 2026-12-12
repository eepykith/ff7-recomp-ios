<p align="center">
  <img src="docs/media/hero-banner.png" alt="FF7Recomp for iOS: FINAL FANTASY VII on iPhone and iPad, running natively. Rebuilt for ARM64 and Metal from your own Steam copy. Made for iPhone Duo. The app icon, green Materia under an orange meteor, over a Midgar skyline and starfield" width="100%">
</p>

<h1 align="center">FF7Recomp for iOS</h1>

<p align="center">
  <b>FINAL FANTASY VII on iPhone and iPad, running natively.</b><br>
  Rebuilt for ARM64 and Metal from your own Steam copy — with touch controls, controllers, mods,
  and a dual-screen layout made for the iPhone Duo.
</p>

<p align="center">
  <a href="https://github.com/eepykith/ff7-recomp-ios/releases/latest"><img src="https://img.shields.io/github/v/release/eepykith/ff7-recomp-ios?include_prereleases&label=release&color=2ea44f" alt="Latest release"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue.svg" alt="GPL-3.0"></a>
  <a href="#requirements"><img src="https://img.shields.io/badge/iOS%20%2F%20iPadOS-17%2B%20·%20sideload-111111" alt="iOS and iPadOS 17 or later, sideload"></a>
  <a href="#get-started"><img src="https://img.shields.io/badge/Mac%20Builder-Apple%20silicon%20·%20Intel%20·%20no%20Xcode-111111" alt="Mac Builder: Apple silicon and Intel, no Xcode"></a>
  <a href="#get-started"><img src="https://img.shields.io/badge/Windows%20Builder-Windows%2010%20%2F%2011%20·%2064--bit-111111" alt="Windows Builder: Windows 10 and 11, 64-bit"></a>
  <a href="https://playported.com/ports/2882-final-fantasy-vii/"><img src="https://playported.com/badge.svg" alt="Listed on PlayPorted"></a>
</p>

<p align="center">
  <a href="https://github.com/eepykith/ff7-recomp-ios/releases/latest"><img src="https://img.shields.io/badge/Download-FF7Recomp%20Builder%20for%20Mac%20or%20Windows-2ea44f?style=for-the-badge" alt="Download FF7Recomp Builder for Mac or Windows"></a>
</p>

<p align="center">
  <a href="#screenshots">Screenshots</a> ·
  <a href="#get-started">Get started</a> ·
  <a href="#install-on-iphone-or-ipad">Install</a> ·
  <a href="#mods">Mods</a> ·
  <a href="#roadmap">Roadmap</a> ·
  <a href="#how-it-works">How it works</a> ·
  <a href="https://github.com/eepykith/ff7-recomp-ios/issues">Report a problem</a>
</p>

> [!IMPORTANT]
> **No game is included.** FF7Recomp Builder, a free app for Mac or Windows, makes the game from
> **your own copy of the 2026 Steam re-release** of FINAL FANTASY VII. iOS can't compile code on
> the device, so your computer does it once.

> [!NOTE]
> **Pre-release, [v0.12](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.12).** Played
> on an iPhone Duo through Midgar and out onto the world map; the full game is expected to be
> playable. Expect rough edges. Sideload only — not on the App Store.

---

## What's new in 0.12

### Updates, for the Builder and the app

**The Builder updates itself.** When a newer release is out, the Mac and Windows Builders say
**Builder Update Available** when they open; **Update and Restart** downloads the new one, puts it
in place and opens it again. Your game, Steam download and builds stay. 0.12 should be the last Builder
to download by hand.

**The app tells you when there's an update.** When a new version is out, FF7Recomp's main page shows
**Builder Update Available** under Settings; a tap opens the release.

<p align="center"><img src="https://raw.githubusercontent.com/eepykith/ff7-recomp-ios/main/docs/media/0.12/builder-update-row.png" alt="The main page with Builder Update Available - v0.12 under Settings (simulator, a newer release made up for the picture)" width="520"></p>

### Also new

**What can be missed, in the side drawer.** In Single Screen Mode the drawer has Auto and Extras
tabs outside battles: Auto lists what can be missed in this part of the story, and the drawer's
handle glows light yellow while something can be.

<p align="center"><img src="https://raw.githubusercontent.com/eepykith/ff7-recomp-ios/main/docs/media/0.12/drawer-auto.png" alt="The side drawer on the Shinra Building's 70th floor: Auto and Extras tabs, Can be missed here: 3, and the list (simulator)" width="420"> <img src="https://raw.githubusercontent.com/eepykith/ff7-recomp-ios/main/docs/media/0.12/handle-glow.png" alt="The drawer's handle glowing light yellow on the left edge (simulator)" width="200"></p>

**A Limit bar in the battle tray** under each party member's name, and **the guide and quit
buttons stay up** while the tray is. [Release notes →](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.12)

<p align="center"><img src="https://raw.githubusercontent.com/eepykith/ff7-recomp-ios/main/docs/media/0.12/tray-limit.png" alt="The battle tray's party cards, each with a pink Limit bar under the name (simulator)" width="420"></p>

## New in 0.11.1

**Enemy HP for the whole battle.** Settings › Single Screen Mode › Enemy HP › Always show keeps
the enemy HP in the top-left corner up from the start of the battle to the end: between turns,
with the tray put away, with a controller, or with the battle tray off. Off by default.

<p align="center"><img src="https://raw.githubusercontent.com/eepykith/ff7-recomp-ios/main/docs/media/0.11.1/enemy-hp-always.png" alt="Two Custom Sweepers with their HP bars at the top left while the game's own battle menu is up and the battle tray is put away (simulator)" width="520"></p>

**The ATB as a gold outline.** Each party card, in the battle tray and on the panel, draws its
ATB gauge around its edge: the gold line runs round as it fills and closes when they're ready.
Red still means a command is waiting, green whose turn it is.

<p align="center"><img src="https://raw.githubusercontent.com/eepykith/ff7-recomp-ios/main/docs/media/0.11.1/atb-outline.gif" alt="Cloud's card turns from red to a gold line running round its edge until it closes and Switch lights up (simulator)" width="480"></p>

**A handle for the side drawer.** A small handle on the left edge shows where the drawer is; tap
or pull it to open the drawer, and the open drawer has one to close it.

**HP and MP in full in the turn header.** The panel's battle header puts the name over the Limit
bar, with HP over MP in full beside them, as the battle tray has them.
[Release notes →](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.11.1)

<p align="center"><img src="https://raw.githubusercontent.com/eepykith/ff7-recomp-ios/main/docs/media/0.11.1/turn-header.png" alt="The panel's turn header: Cloud's portrait, Ex-SOLDIER's turn over the Limit bar, HP 291/302 over MP 54/56 (simulator)" width="480"></p>

## New in 0.11

**Single Screen Mode.** Hold the device sideways with Side by side off and the game fills the
whole screen. Battles can now be played by touch there too, without the status panel. Its
settings have their own section: Settings › Single Screen Mode.

**The battle tray.** On each turn the battle menu rises from the bottom: the party with their HP,
Back and Switch, and the commands, spells and targets to tap, with enemies listed by name ("Kalm
Fang A", "Kalm Fang B") and weakness badges on them. It drops once the action is chosen, the
on-screen pad steps aside while it's up, and it never covers the fighters. Not shown with a
controller.

<p align="center"><img src="https://raw.githubusercontent.com/eepykith/ff7-recomp-ios/main/docs/media/0.11/battle-tray.gif" alt="Animation on an iPhone Duo held sideways: the battle tray rises on Aerith's turn, Magic and Fire are tapped, and both Kalm Fangs show Weak ×2" width="520"></p>

**Enemy HP over the battle.** While the tray is up, each enemy's name and HP bar sit over the
battle in the top-left corner, as on FF7Recomp for Android; the one you're aiming at turns gold.
Settings › Single Screen Mode › Enemy HP turns it off.

<p align="center"><img src="https://raw.githubusercontent.com/eepykith/ff7-recomp-ios/main/docs/media/0.11/enemy-hp.png" alt="Kalm Fang A, Kalm Fang B and Prowler with HP bars at the top left of the battle, Kalm Fang A in gold, the battle tray below (iPhone Duo)" width="520"></p>

**The side drawer.** Swipe in from the left edge: in battle it shows each enemy's weaknesses and
what can be stolen, dropped or morphed; outside battle, the Extras tab. The panel's seven buttons
sit at its bottom. Swipe it back or tap the game to close it.

<p align="center">
  <img src="https://raw.githubusercontent.com/eepykith/ff7-recomp-ios/main/docs/media/0.11/side-drawer-enemies.png" alt="The side drawer in battle on an iPhone Duo: Kalm Fang weak to Fire, Ether to steal, Potion dropped, Hi-Potion from Morph; Prowler below" width="420">
  <img src="https://raw.githubusercontent.com/eepykith/ff7-recomp-ios/main/docs/media/0.11/side-drawer-extras.png" alt="The side drawer on the world map on an iPhone Duo: the Extras tab with the four switches, the counters and the date points" width="420">
</p>

**Portraits and whose turn it is.** The panel's battle header reads like Android's: "Cloud's
turn" with the portrait, HP, MP and Limit bar, and the rest of the party beside it with portraits,
ATB bars and **NEXT** on who's up after. The faces come from your own game files.
[Release notes →](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.11)

<p align="center"><img src="https://raw.githubusercontent.com/eepykith/ff7-recomp-ios/main/docs/media/0.11/turn-strip.png" alt="Side by side in the simulator, first battle: Ex-SOLDIER's turn with Cloud's portrait, HP, MP and Limit bar above his commands" width="640"></p>

## New in 0.10

**Side by side.** Hold the device sideways and the status panel sits beside the game, with its
buttons under it (Settings › Status panel › Side by side; Swap sides puts it on the left). It's
off by default: leave it off and the game fills the screen in landscape, with the status panel
only when you hold the device upright.

<p align="center"><img src="https://raw.githubusercontent.com/eepykith/ff7-recomp-ios/main/docs/media/0.10/side-by-side.png" alt="Side by side on an iPhone 18 Pro (simulator): the game with the crt-geom shader on the left, the status panel with its tabs and seven buttons on the right" width="640"></p>

**RetroArch shaders.** Settings › Display › RetroArch shader downloads libretro's slang shader pack
(about 2,700 presets) and puts any of them on the game's picture: CRT-Royale, crt-geom, scanlines,
LCD grids, smoothing and more. Search the list by name, and tune the preset with a slider for each
of its settings. A preset applies the next time the game starts; heavy ones cost frame rate and
battery. As on FF7Recomp for Android 2.0.18.

<p align="center">
  <img src="https://raw.githubusercontent.com/eepykith/ff7-recomp-ios/main/docs/media/0.10/crt-geom-closeup.png" alt="The game's picture through the crt-geom preset: a curved screen with rounded corners and scanlines" width="440">
</p>
<p align="center">
  <img src="https://raw.githubusercontent.com/eepykith/ff7-recomp-ios/main/docs/media/0.10/shader-page.png" alt="Settings, RetroArch shader: the shader pack with 2,668 presets, the crt-geom preset and Turn off" width="290">
  <img src="https://raw.githubusercontent.com/eepykith/ff7-recomp-ios/main/docs/media/0.10/shader-search.png" alt="The preset list searched for royale, showing CRT-Royale variants" width="290">
  <img src="https://raw.githubusercontent.com/eepykith/ff7-recomp-ios/main/docs/media/0.10/shader-sliders.png" alt="Sliders for crt-geom's settings, such as curvature radius and corner size" width="290">
</p>

**Map tab.** The world map, read from your game files, with a pulsing marker where the party is
and where each vehicle was left (Highwind, buggy, Tiny Bronco, chocobo, submarine). Auto switches
to it on the world map; before you get there it shows the party's last visit.

<p align="center"><img src="https://raw.githubusercontent.com/eepykith/ff7-recomp-ios/main/docs/media/0.10/map-tab-duo.png" alt="The Map tab on the world map on an iPhone Duo, with the party's marker" width="300"></p>

**Extras tab.** Big switches for Speed, Slow, No battles and Battle+; a banner while a countdown
runs; the save's counters (battles fought, escapes, enemies defeated, chocobo races won, key
items); and the date points for Aerith, Tifa, Yuffie and Barret, with a heart on who you'll get
on the Gold Saucer date.

<p align="center"><img src="https://raw.githubusercontent.com/eepykith/ff7-recomp-ios/main/docs/media/0.10/extras-tab-duo.png" alt="The Extras tab on an iPhone Duo: the four switches, the counters and the date points, Aerith in the lead" width="300"></p>

**The panel's buttons, as on Android.** One row of seven with icons under the panel: Menu, Save,
Load, Speed, Slow, No battles and Battle+. A booster that's on is outlined in gold. **Slow** (half
or quarter speed) is new, and No battles and Battle+ no longer hide in a menu.

<p align="center"><img src="https://raw.githubusercontent.com/eepykith/ff7-recomp-ios/main/docs/media/0.10/panel-tour.gif" alt="Animation: the status panel goes from Auto to Map, then Extras; No battles and Battle+ are switched on and turn gold in the row of buttons" width="440"></p>

**Weakness badges.** Aim a spell or item with an element and each enemy's button says how it takes
it: **Weak ×2** in gold, Half, Immune or Absorbs. Every level of a spell counts, so Fire, Fira and
Firaga all show it.

<p align="center"><img src="https://raw.githubusercontent.com/eepykith/ff7-recomp-ios/main/docs/media/0.10/weakness-badges.gif" alt="Animation on an iPhone Duo: Aerith picks Fire and all three Kalm Fangs show Weak ×2 in gold" width="300"></p>

**Big target buttons.** When you aim, the side the action is meant for gets the big buttons: the
enemies for attacks and attack magic, the party for Cure, Potion and the like. The other side
stays small and can still be picked. As on Android 2.0.25.

<p align="center"><img src="https://raw.githubusercontent.com/eepykith/ff7-recomp-ios/main/docs/media/0.10/big-targets-duo.png" alt="Aiming at the last Kalm Fang on an iPhone Duo: a big enemy button, with Cloud, Aerith and Tifa small below it" width="300"></p>

**A scrolling battle header.** With more than two enemies, their names and health scroll by in
the header instead of making the panel taller.
[Release notes →](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.10)

<p align="center"><img src="https://raw.githubusercontent.com/eepykith/ff7-recomp-ios/main/docs/media/0.10/battle-ticker.gif" alt="Animation: three Kalm Fangs and their HP scroll across the battle header" width="440"></p>

## New in 0.9.1

**Direct battle taps.** Tapping a target, a command, a spell, an item or a party member on the
status panel now goes straight there instead of stepping the game's cursor one press at a time.
OK casts on everyone an All spell aims at; tapping one member casts on just them. Party strips have
a gold outline when a member is ready to choose and a red one once their command is waiting to act.
Enemies that run away, like the Prowler, leave the panel. How this compares with FF7Recomp for
Android: [Status › Compared with FF7Recomp for Android](#compared-with-ff7recomp-for-android).
[Release notes →](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.9.1)

## New in 0.9

**Ready-made setups.** Mods › Ready-made Setups has four mod lists put together as a whole, from
FF7Recomp for Android 2.0: **Remastered** (voices, remastered music, new models and textures,
upscaled movies), **Remastered Lite** (about 1 GB), **Chibi** and **Original game**. Pick one and it
becomes a profile of its own, with its mods in the right order; missing ones download and switch on
in their places as they finish.

<p><img src="https://raw.githubusercontent.com/eepykith/ff7-recomp-ios/main/docs/media/0.9/setups-use.gif" alt="Animation: using the Remastered Lite setup, which becomes a profile and starts its downloads" width="280"> <img src="https://raw.githubusercontent.com/eepykith/ff7-recomp-ios/main/docs/media/0.9/profiles-switch.gif" alt="Animation: switching mod profiles on the Mods page" width="280"></p>

**Mod profiles.** Keep several mod lists, each with its own load order, switches and options, and
switch between them on the Mods page: a full overhaul for one playthrough, the original look for
another. Mods are stored once, so a profile takes no extra room.

**HDR highlights.** Settings › Display › HDR highlights: on an HDR screen, spells, Mako and other
bright, colourful light shine brighter than white; the rest of the picture stays as it was.
[Release notes →](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.9)

## New in 0.8

**RetroAchievements.** Sign in under Settings › Achievements and FF7's RetroAchievements set
unlocks on your account as you play (Casual). Settings lists the ones this version can unlock, with
those you have. **A Steam achievements list** too, with icons, under the same page.

<p align="center">
  <img src="docs/media/0.8/ra-achievements-list.png" alt="Settings, Achievements: Can unlock here lists the RetroAchievements this version can track, such as Score One for the Planet and The Great Escape, with their points" width="300">
  <img src="docs/media/0.8/steam-achievements-list.png" alt="Steam Achievements: 3 of 31 on Steam, each with its icon, a green tick on First Blood and Breaking New Ground" width="300">
</p>
<p align="center"><sub>RetroAchievements this version can unlock, and the Steam achievements list. Taken in 0.8</sub></p>

**Screen filters.** Settings › Display › Screen filter: CRT, Scanlines or LCD grid, changed right
away.

<p align="center">
  <img src="docs/media/0.8/screen-filter-menu.png" alt="Settings, Display: the Screen filter menu open with Off, CRT, Scanlines and LCD grid" width="360">
  <img src="docs/media/0.8/scanlines-closeup.png" alt="Scanlines over a battle on the world map, close up" width="300">
</p>
<p align="center"><sub>The Screen filter menu, and Scanlines in a battle, close up. Taken in 0.8</sub></p>

**A new battle panel.** In battle the Auto tab now opens the commands on each turn, laid out and
coloured as in FF7Recomp for Android 2.0.30, so each character's buttons stay in the same places.
The game's cursor is a gold outline through the whole battle menu, with a pointing hand you can
turn off. Enemy details moved to their own **Enemy Info** tab. Enemies stay on the panel until they
dissolve, and HP waits for the damage numbers. Settings is tidier: **Achievements** and **Saves**
pages.
[Release notes →](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.8)

<p align="center">
  <img src="docs/media/0.8/battle-commands-auto.gif" alt="Animation, with an external controller so the status panel fills the width: commands in Auto on the iPhone Duo; the gold cursor and the hand move through the targets and Aerith's Magic" width="300">
  <img src="docs/media/0.8/auto-enemy-info-to-commands.gif" alt="Animation, with the on-screen pad: between turns the Auto tab shows the enemies, then Tifa's commands come up on her turn" width="300">
</p>
<p align="center"><sub>Left: an external controller, so the panel fills the width. Right: the on-screen pad. Taken in 0.8</sub></p>

## New in 0.7

**A status panel with tabs.** Upright on the iPhone Duo (or an iPad), the panel has Auto,
Commands, Materia, Items and Key items. In battle, Auto shows each enemy as Sense would tell it:
weaknesses, what it absorbs, steal, drops and morph, immunities and status. The battle menu moved
to Commands, whose tab pulses gold on a character's turn. **Missable warnings**: a gold strip says
what can still be picked up before you leave a place, without spoilers. The panel is wider too.

**Engine fixes from FF7Recomp for Android 2.0.14 to 2.0.27.** No more crash when two mods change
a field's models; long mod animations stay visible at 60 and 120 FPS; accented letters on the
panel; sound mod fixes. **Keep normal speed** skips a few frames when the phone can't keep up, so
the game doesn't slow down. Advanced lighting reads FFNx's lighting table at last (no shadows
through floors), with a **Shadow detail** setting.
[Release notes →](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.7)

<p align="center">
  <img src="docs/media/panel-auto-enemy-details.png" alt="iPhone Duo upright in a battle with two Moth Slashers: the Auto tab on the status panel shows Moth Slasher x2, level 13, weak to Lightning, Carbon Bangle to steal, no drops, its immunities, and the party's HP below" width="240">
  <img src="docs/media/panel-materia-tab.png" alt="The Materia tab on Shinra Bldg. 67F: each member's equipped materia, such as Elemental, Poison, All, Ice, Lightning and Restore, with level stars and AP to the next level" width="240">
  <img src="docs/media/panel-missables-list.png" alt="The Auto tab's gold Can be missed here: 3 strip opened on Shinra Bldg. 67F, listing what to pick up before leaving the Shinra Building" width="240">
</p>
<p align="center">
  <img src="docs/media/panel-tabs-tour.gif" alt="Animation: on Shinra Bldg. 67F the status panel goes from Auto with the party to Materia, scrolled through each member's materia, then Items in two columns with counts, and Key items" width="300">
  <img src="docs/media/battle-auto-to-commands.gif" alt="Animation: in battle the Auto tab shows the Moth Slashers' details; on Tifa's turn the panel switches to Commands, Steal is tapped and Tifa tries to steal, then Cloud's commands come up" width="300">
</p>
<p align="center"><sub>Taken in 0.7</sub></p>

## Recent

- [**0.12**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.12): **updates**: the Builder updates itself and the app tells you when there's a new version; in Single Screen Mode, what can be missed in the side drawer with a glowing handle, Limit bars in the battle tray.
- [**0.11.1**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.11.1): enemy HP for the whole battle (Always show), the ATB as a gold outline round each party card, a handle for the side drawer, HP and MP in full in the turn header.
- [**0.11**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.11): Single Screen Mode: a battle tray to play battles by touch full screen, enemy HP over the battle, a side drawer; portraits and "Cloud's turn" on the panel.

<details>
<summary>Show more</summary>

- [**0.10**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.10): Side by side, RetroArch shaders, Map and Extras tabs, a seven-button row with Slow, weakness badges and big target buttons.
- [**0.9.1**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.9.1): direct battle taps: panel taps go straight to the target, command, list entry or party member; red outline for queued commands; enemies that run away leave the panel.
- [**0.9**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.9): ready-made mod setups, mod profiles, HDR highlights.
- [**0.8**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.8): RetroAchievements sign-in, screen filters, a Steam achievements list, the battle commands in Auto with an Enemy Info tab.
- [**0.7c**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.7c): the game no longer crashes when the world map first loads after Midgar.
- [**0.7b**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.7b): the status panel no longer lists a nameless "#3" target in the Rufus fight.
- [**0.7a**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.7a): an enemy that takes a defeated one's place, such as the Heli Gunner in the Shinra HQ elevator, shows on the status panel.
- [**0.6.2**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.6.2): battle menu colors: enemy targets red, the party blue, Limit pink when ready.
- [**0.6.1**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.6.1): battle menu targets no longer cycle in fights with several enemies.
- [**0.5.6**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.5.6): Steam Cloud fixes: deleted saves stay deleted, no save swaps after Play; Builder sign-in fixes.
- [**0.5.5**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.5.5): FF7Recomp Builder for Windows, with the Steam sign-in code for achievements.
- [**0.5.4**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.5.4): screen glow and reflection from a small blurred copy, so 120 FPS holds with them on; Back in the guide.
- [**0.5.3a**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.5.3a): enemy health bars on the status panel match the battle screen.
- [**0.5.3**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.5.3): iPad: the whole screen upright and sideways, screen reflection; "iPad" in the app's text; welcome and Settings fixes.
- [**0.5.2**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.5.2): big mods install; a room check before downloading; clear failures; how much room each mod takes.
- [**0.5.1a**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.5.1a): Stretch to fill in 4:3 and held upright, with no black bars.
- [**0.5.1**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.5.1): Mod Trimmer; mod caches cleared after updates; skipping a field movie no longer soft-locks a scene; Midgar behind the logo on the home screen.
- [**0.5**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.5): a new engine, [FF7Recomp Core for Apple](https://github.com/eepykith/ff7recomp-core) 1.1, with 63 fixes and features from FF7Recomp for Android; Game boosters, Always run, hold OK to repeat, rumble, "60 FPS, battles at 30", Advanced lighting and volumes. Save states from earlier versions don't load in 0.5 and later.
- [**0.4.1**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.4.1): Steam Cloud saves, shared with the PC game or FF7Recomp devices only.
- [**0.4**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.4): Steam achievements with an unlock banner; home screen art from your opening movie; a welcome screen.

</details>

Every version is listed under [Roadmap › Shipped](#shipped).

---

## At a glance

<table>
<tr>
<td width="33%" valign="top">

**Native, not emulated**<br>
The PC game is translated to ARM64 ahead of time and drawn by FFNx on Metal — 60 FPS, or an
experimental 120 on ProMotion screens.

</td>
<td width="33%" valign="top">

**Your Steam copy**<br>
The Builder for Mac downloads your game straight from Steam (or uses your install); the one for
Windows uses your Steam install. Both check it is the 2026 re-release.

</td>
<td width="33%" valign="top">

**Made for touch**<br>
A see-through pad you can rearrange and resize, or any Bluetooth controller. Save states anywhere.

</td>
</tr>
<tr>
<td valign="top">

**iPhone Duo, two screens**<br>
Upright, the game sits on top with a live status panel or your guide below; closed, it fills the
outer screen.

</td>
<td valign="top">

**Mods built in**<br>
Browse 7th Heaven's Qhimm and Sega catalogs, install in the background, set the load order.

</td>
<td valign="top">

**Widescreen and glow**<br>
16:9 battles, world map and wide fields; a blurred screen glow can fill the bars around the picture.

</td>
</tr>
</table>

---

## Screenshots

### Launcher and Steam

| Welcome | Home screen | Steam achievements |
| :---: | :---: | :---: |
| <img src="docs/screenshots/welcome.jpg" alt="Welcome: the FINAL FANTASY VII logo over Midgar, Your FINAL FANTASY VII is ready, five points, Play" width="260"> | <img src="docs/screenshots/home.jpg" alt="Home screen: the FINAL FANTASY VII logo over Midgar from the opening movie, with Play; Game files, Mods, Settings" width="260"> | <img src="docs/screenshots/steam-settings.jpg" alt="Settings, Steam achievements: Scan the Code from the Builder, Sign In with Another Phone" width="260"> |
| The first launch of a fresh install.<br><sub>Taken in 0.5.2</sub> | Art from your own opening movie, with **Play**.<br><sub>Taken in 0.5.2</sub> | Settings › Steam achievements: opt-in.<br><sub>Taken in 0.4</sub> |

![Achievement unlocked: First Blood, 5, over the top of the game](docs/screenshots/achievement-banner.jpg)
<p align="center"><sub>Taken in 0.4</sub></p>

<table>
<tr>
<td width="62%"><img src="docs/screenshots/duo-portrait.png" alt="An iPhone Duo open flat and upright in No. 5 Reactor: the 4:3 game, stretched to fill, across the top half; below the fold, the status panel with Cloud, Barret and Tifa, the quick buttons and the touch pad at the sides"></td>
<td>

### iPhone Duo, upright

Open or half-folded, the game sits in the **top half**, clear of the fold. Below it, a **status
panel** shows the location, play time, gil, HP / MP / Limit (and ATB and enemy HP in battle), with
quick buttons for the menu, save states, speed and battles.

A soft, blurred **reflection** of the game glows behind the panel and the pad; set its strength in
Settings › Display.

The pad sits at the sides and hides when a controller connects.

<sub>Taken in 0.5.3</sub>

</td>
</tr>
</table>

| iPhone Duo open, landscape | iPhone Duo closed (outer screen) |
| :---: | :---: |
| ![iPhone Duo open in landscape with screen glow: the 16:9 picture across the full width, the bars above and below filled with its blurred blue, the see-through pad over its edges](docs/screenshots/duo-open-landscape.jpg) | ![iPhone Duo closed: the 16:9 game on the outer screen with the pad clear of the camera](docs/screenshots/duo-closed.jpg) |
| **Widescreen** fills the width; **screen glow** fills the bars with the picture's colours.<br><sub>Taken in 0.3.4</sub> | The outer screen turns landscape; the pad stays clear of the camera.<br><sub>Taken in 0.3</sub> |

<p align="center">
  <img src="docs/media/duo-fold.gif" alt="3D animation of an iPhone Duo playing in 4:3 with Stretch to fill: closed and held sideways, the game on the outer screen; it unfolds upright, turns sideways open flat with the game filling the height, turns back upright and half-folds, the game above the fold and the status panel and pad below; then it closes back onto the outer screen" width="480">
</p>
<p align="center">From the outer screen to open flat to <b>half-folded</b>, the game follows the Duo. Shown in 4:3 with Stretch to fill.<br><sub>Taken in 0.5.3</sub></p>

| Any iPhone, landscape |
| :---: |
| ![An iPhone 18 Pro held sideways, playing the start of the game: Cloud and Barret on the train platform with "C'mon newcomer. Follow me." on screen; the 16:9 picture nearly edge to edge with screen glow in the narrow bars at the sides, L1 and Select top left, Start and R1 top right, the d-pad bottom left, the face buttons bottom right](docs/screenshots/iphone18pro.png) |
| 16:9 fills an iPhone almost edge to edge; **screen glow** fills the narrow bars at the sides. Round d-pad, big **OK** / **Back**; slide without lifting; multi-touch.<br><sub>Taken in 0.5.3</sub> |

<table>
<tr>
<td width="45%"><img src="docs/screenshots/ipad-portrait.png" alt="An iPad held upright, on the platform at the start of the game: the 16:9 game across the top of the screen; below, the status panel with location, play time and gil, Ex-SOLDIER's HP, MP and Limit, and the Menu, Save, Load, Speed, Battles and Battle+ buttons; L1 and Select, the d-pad on the left; Start and R1, X Switch, Y Menu, B OK and A Back on the right"></td>
<td>

### iPad, upright

The game starts at the **top of the screen**, and the status panel, its buttons and the pad use
all the space below it. The screen reflection glows behind the panel, as on the iPhone Duo.

<sub>Taken in 0.5.3</sub>

</td>
</tr>
</table>

| iPad, landscape (Stretch to fill, the iPad default) | iPad, landscape with the reflection |
| :---: | :---: |
| ![An iPad held sideways: the 16:9 picture stretched to fill the whole screen, L1 and Select top left, Start and R1 top right, the d-pad bottom left, the face buttons bottom right](docs/screenshots/ipad-landscape.png) | ![An iPad held sideways with Stretch to fill off: the 16:9 picture at the top, a soft reflection of it in the band below, where the d-pad and face buttons sit](docs/screenshots/ipad-landscape-reflection.png) |
| The whole screen, no bands; the pad over the corners.<br><sub>Taken in 0.5.3</sub> | Stretch to fill off: the picture keeps its shape, the reflection fills the band below.<br><sub>Taken in 0.5.3</sub> |

<p align="center">
  <img src="docs/media/ipad-rotate.gif" alt="Animation: an iPad playing in 4:3 is held sideways, the picture filling its height; it turns upright, and the game moves to the top while the status panel, its buttons and the pad appear below; then it turns back sideways" width="480">
</p>
<p align="center"><b>Turn it upright</b> and the status panel joins the game. Shown in 4:3, which fills most of an iPad's screen either way.<br><sub>Taken in 0.5.3</sub></p>

<table>
<tr>
<td width="40%"><img src="docs/screenshots/duo-guide.jpg" alt="iPhone Duo upright: the game on top, a text walkthrough open in the status panel's place, the pad at the sides"></td>
<td>

### A guide beside the game

📖 opens your guide where the status panel was, so you can read and scroll while you play.
**Find guides on GameFAQs** saves one for offline reading, or add your own TXT, HTML or PDF. Each
guide keeps your place. On a single screen it opens full screen and the game pauses.

<sub>Taken in 0.3</sub>

</td>
</tr>
</table>

| Your pad, your way | Buttons shown | Settings |
| :---: | :---: | :---: |
| ![Size and layout: the pad over a stand-in for the game, OK selected with a slider to resize it](docs/screenshots/pad-layout.jpg) | <img src="docs/screenshots/buttons-shown.jpg" alt="Buttons shown: D-pad, OK, Back, Menu, Switch, L1, R1, Select, Start, each with a switch" width="260"> | <img src="docs/screenshots/settings.jpg" alt="Settings: Appearance System/Light/Dark; Display: Picture 4:3, Frame rate 60 FPS, Stretch to fill, Advanced lighting, Off in battles, Screen glow, Screen reflection, Reflection strength 150%" width="260"> |
| **Size and layout**: drag to move, tap one to resize; kept for each way you hold the device.<br><sub>Taken in 0.3</sub> | Hide any button; it still works on a controller.<br><sub>Taken in 0.3</sub> | Widescreen or 4:3, stretch to fill, frame rate, advanced lighting, glow, reflection, light or dark launcher.<br><sub>Taken in 0.5.2</sub> |

| Mods | Get Mods | A catalog mod |
| :---: | :---: | :---: |
| <img src="docs/screenshots/mods.jpg" alt="Mods: Get Mods, 11 overlaps between mods, Storage (mods use 34 GB, 124 GB free, a bar of the biggest mods), then the mods in load order with their sizes and on/off switches" width="260"> | <img src="docs/screenshots/getmods.jpg" alt="Get Mods: 7th Heaven's catalogs, 115 mods, All / Installed / Updates" width="260"> | <img src="docs/screenshots/moddetail.jpg" alt="Echo-S in Get Mods: preview, category, author, version, size, Install" width="260"> |
| How much room each mod takes; numbered load order, the first wins. Drag to reorder; switch each on or off.<br><sub>Taken in 0.5.2</sub> | 7th Heaven's Qhimm and Sega catalogs: search, categories, updates.<br><sub>Taken in 0.2.3</sub> | Preview and details; **Install** downloads it in the background.<br><sub>Taken in 0.2.3</sub> |

| Touch and hold a mod | Mod options |
| :---: | :---: |
| <img src="docs/screenshots/modmenu.jpg" alt="Touch and hold a mod: Options and Delete" width="260"> | <img src="docs/screenshots/modoptions.jpg" alt="Compact Battle UI options: switched on, Battle UI Style" width="260"> |
| **Options…** or **Delete**.<br><sub>Taken in 0.2.3</sub> | The mod's own settings, applied the next time the game starts.<br><sub>Taken in 0.2.3</sub> |

| First launch | FF7Recomp Builder (Mac) | Download from Steam |
| :---: | :---: | :---: |
| <img src="docs/screenshots/setup.jpg" alt="First launch: game files confirmed, Play" width="260"> | ![FF7Recomp Builder: your game found and checked, Build FF7Recomp.ipa](docs/screenshots/mac-builder.jpg) | ![Download from Steam: sign in once with a QR code; downloaded game files kept for the next build, with Remove](docs/screenshots/mac-steam.jpg) |
| Confirms your Steam game files, then **Play**. Mods unlock after that.<br><sub>Taken in 0.2.3</sub> | Finds Steam or your download, checks your copy, builds **FF7Recomp.ipa**.<br><sub>Taken in Builder 0.3.5</sub> | Sign in once with a QR code in the Steam app; the files come straight from Steam.<br><sub>Taken in Builder 0.3</sub> |

---

## Requirements

| You need | Details |
| --- | --- |
| **A Mac or a Windows PC** | **Mac:** Apple silicon or Intel, macOS 14 or later, about **8 GB free** (game download, build and IPA). **No Xcode**: the Builder carries its own compiler. **Windows:** Windows 10 or 11, 64-bit, about **5 GB free** besides the game; nothing else to install. |
| **FINAL FANTASY VII on Steam** | The **2026 re-release**, as Steam sells it today. The 2013 Steam version, patched or modded installs are not supported. |
| **An iPhone or iPad** | iOS / iPadOS 17 or later. Played and tested on the iPhone Duo; see [Known gaps](#known-gaps). |
| **A way to sideload** | [SideStore](https://sidestore.io/), [AltStore](https://altstore.io/), [Sideloadly](https://sideloadly.io/), a development profile, or similar. |

---

## Get started

### 1. Download the Builder

From [Releases](https://github.com/eepykith/ff7-recomp-ios/releases/latest):

- **Mac:** `FF7Recomp-Builder-Mac-<version>.zip` (about 140 MB). Unzip it and move **FF7Recomp
  Builder** to Applications.
- **Windows:** `FF7Recomp-Builder-Windows-<version>.zip` (about 145 MB). Unzip it anywhere and
  open **FF7Recomp Builder.exe**.

> [!TIP]
> The Builder is **not notarized or signed** yet. **Mac:** the first time, right-click it →
> **Open**, or go to System Settings → Privacy & Security → **Open Anyway**. **Windows:** if
> SmartScreen says "Windows protected your PC", choose **More info** → **Run anyway**.

### 2. Get your game files

- **Download from Steam…** — sign in once by scanning a QR code with the Steam app on your phone
  (Steam Guard › Scan a QR code). You never type your Steam password into the Builder. It downloads
  the files your account owns (about 3.6 GB) straight from Steam and checks each one; no Mac Steam
  app needed. If the download stops, press it again and it picks up where it left off.
- **Or use your Steam install** — the Builder finds it, or **Choose…** its folder.
- **On Windows**, install FINAL FANTASY VII with Steam; the Builder finds it in your Steam
  libraries, or you choose its folder. If you use 7th Heaven or other mods, verify the game's files
  in Steam first.

The Builder checks that your copy is the game as Steam sells it today, with no patches.

> [!TIP]
> **"FF7Recomp Builder wants to access key … Steam sign-in … in your keychain"** is the Builder
> asking for the Steam sign-in it saved in your Mac's Keychain, so you don't scan the QR code
> again. It holds a sign-in token, never your Steam password. Type your **Mac's login password** and choose
> **Always Allow**. A new version of the Builder asks once more, because macOS sees it as a
> different app. **Deny** only means you sign in to Steam again. (On Mac only: the Windows Builder
> keeps its Steam sign-in for your Windows user, for the achievements code.)

### 3. Build your IPA

Click **Build FF7Recomp.ipa…**. The Builder translates the game to C, compiles it for iOS/iPadOS
with its own compiler, and packs it with your game files. On Windows you pick where to save it. The first
build takes a few minutes; the IPA is about **3 GB**.

### 4. Install and play

[Sideload the IPA](#install-on-iphone-or-ipad), open **FF7Recomp**, confirm your game files, and
tap **Play**.

> [!CAUTION]
> The IPA contains the game built from **your** copy and **your** game files. It is for **your own
> devices only — never share it.** The Builder itself contains no game code and no game files.

Building the project itself from source (contributors): see [`docs/BUILDING.md`](docs/BUILDING.md).

---

## Install on iPhone or iPad

FF7Recomp is **sideload only** — it isn't on the App Store. You install the **IPA you built** with
any signing tool you already trust; these are the usual ones.

> [!WARNING]
> When your tool **re-signs** the IPA, keep the
> **`com.apple.developer.kernel.extended-virtual-addressing`** entitlement. The game reserves a
> 4 GB address window, and dropping it often stops the game from starting. If the tool offers an
> entitlements list or a "keep entitlements" option, leave it on.

> [!TIP]
> **No FF7Recomp folder in Files › On My iPhone?** Some signing tools drop the app's Files sharing
> when they re-sign. Re-sign with **file sharing / document browser** support turned on (the name
> varies) and install over the top; your saves, mods and guides stay.

<details>
<summary><b>SideStore</b></summary>

1. Install [SideStore](https://sidestore.io/) on your device (follow their current pairing and
   refresh setup).
2. Copy `FF7Recomp.ipa` to the device (Files, AirDrop, a cloud folder…).
3. In SideStore → **My Apps**, install from that IPA.
4. If SideStore shows entitlements, check that extended virtual addressing stayed on.
5. Keep SideStore's signing refreshed as their docs describe (free Apple IDs expire after a short
   time).

</details>

<details>
<summary><b>AltStore</b></summary>

1. Run [AltServer](https://altstore.io/) on your computer and install **AltStore** on the device.
2. Put `FF7Recomp.ipa` in Files on the device (or open it from AltStore's import).
3. Install the IPA in AltStore.
4. Keep extended virtual addressing when AltStore re-signs; refresh through AltServer as needed.

</details>

<details>
<summary><b>Sideloadly</b></summary>

1. On a Mac or Windows PC, open [Sideloadly](https://sideloadly.io/), connect the device, and sign
   in with your Apple ID when asked.
2. Drop in `FF7Recomp.ipa`.
3. In the advanced options, **keep** extended virtual addressing — don't use a mode that strips
   custom entitlements.
4. Install, then trust the developer in Settings → General → VPN & Device Management if iOS asks.

</details>

<details>
<summary><b>Other tools</b></summary>

| Tool | How |
| --- | --- |
| **Xcode** (free or paid Apple Developer account) | Sign with a development profile you control and install to a paired device. Same entitlement rule. |
| **Other re-signing tools** | Sign the IPA for your Apple ID or team and install over USB or Wi-Fi. Prefer tools that keep the app's entitlements. |

</details>

With a free Apple ID, apps signed by SideStore, AltStore or Sideloadly need a **refresh** or
reinstall every few days; a paid developer account lasts longer. Labels change between versions —
when in doubt, check the tool's own docs and the entitlement warning above.

---

## Playing

### Controls

| Input | How it works |
| --- | --- |
| **Touch pad** | See-through buttons: a round 8-way d-pad, big **OK** (B) and **Back** (A), with **Menu** (Y) and **Switch** (X) above. Slide across them without lifting; multi-touch. Choose which buttons show (Settings › Controls › Buttons shown) and move or resize them (Size and layout, kept for each way you hold the device). |
| **Controller** | Any Bluetooth game controller. The pad hides when one connects (Settings › Controls: hide with a controller, always or never). |
| **Save states** | The status panel's Save / Load, or Select + L1 / Select + R1. |
| **Guide** | 📖 beside ✕: save GameFAQs guides for offline reading, or add your own TXT / HTML / PDF. Beside the game on the Duo upright; full screen elsewhere, with the game paused. |
| **Quit** | ✕ → Quit closes the app (one game session per launch); open FF7Recomp again to play. |

### iPhone Duo

| How you hold it | Layout |
| --- | --- |
| Open or half-folded, upright | The game in the top half; status panel (or guide) and pad below, with a reflection glowing behind them |
| Open in landscape, or closed | The game fills the active screen (Side by side off, the default) |
| In landscape, Side by side on | The game on one side, the status panel and its buttons on the other |

Side by side (Settings › Status panel) is off by default, so landscape stays a full-screen game and
the status panel shows only when you hold the device upright. Turn it on to keep the panel in
landscape too.

### Your files

In the **Files** app → **On My iPhone** (or iPad) **› FF7Recomp**:

| Folder | What's in it |
| --- | --- |
| `Saves` | Game saves (`save00.ff7` …) |
| `Save States` | Save states |
| `Mods` | 7th Heaven mods (`.iro` or folders) and their load order (`profile.xml`) |
| `Guides` | Your own guides (TXT, HTML, PDF) for the 📖 reader |
| `Logs` | Logs to attach when reporting a problem |

Use them to back up, move between devices, or add files by hand.

---

## Mods

Browse **Get Mods** in the app, or drop archives into the `Mods` folder. The Mods list sets the
load order; the first mod wins.

**Ready-made Setups** (Mods page) are tested mod lists from FF7Recomp for Android: pick one and it
becomes a profile, downloading what's missing. **Profiles** keep several mod lists to switch
between; they share your saves and the mods themselves (FF7Recomp › Mods › Profiles in Files).

### Tested together (iPhone Duo, 0.2.x)

Eight mods on at once (about 63,000 replaced files), with save states, in a short playthrough:

| Mod | Category | Status | Notes |
| --- | --- | :---: | --- |
| [Tsunamods] Echo-S 7 | Gameplay | ✅ | 3.2 GB; its code patches apply |
| [Tsunamods] Enhanced Stock UI | UI | ✅ | |
| [Tsunamods] Cosmo Memory | Media | ✅ | |
| [Tsunamods] SYW Unified Field Textures | Field | ✅ | Black backgrounds after loading a save state fixed in 0.2.3 |
| [Tsunamods] SYW Unified Battle Textures | Battle | ✅ | |
| [Tsunamods] SYW Unified Spell Textures | Spell | ✅ | |
| NinoStyle HD Field Models | Field models | ✅ | |
| NinoStyle Battle Models | Battle models | ✅ | |
| Jessie Mod | Misc | ✅ | Simulator only; Options… works |

✅ works · ⚠️ works with issues · ❌ doesn't work

Tried another mod? [Tell us how it went](https://github.com/eepykith/ff7-recomp-ios/issues).

> [!NOTE]
> With this set, `FFNx.log` may mention a missing field piece (`AUGC1.RSD`); nothing looks wrong on
> screen so far. **Not in the app yet:** downloads from Mega or forum pages (use Safari, then
> **Import Mods**) and **RAR** archives.

---

## Status

### What works

Played on an **iPhone Duo** through Midgar and out onto the world map; the full game is expected to be playable.

- **The game** — field, battles, menus, movies, music and sound effects; saves and save states.
- **Display** — 16:9 widescreen by default (battles, world map and wide fields fill the width;
  menus stay 4:3), or 4:3 original; frame rate from original up to a steady 60, and an experimental
  120 FPS on 120 Hz screens, or 60 with battles at 30; stretch to fill; Advanced lighting; screen
  glow; light or dark launcher.
- **iPhone Duo** — upright, half-folded, open and closed layouts; status panel; guide beside the
  game; screen reflection with adjustable strength.
- **Controls** — touch pad you can rearrange, Bluetooth controllers; Always run, hold OK to repeat
  in battles, rumble on the Taptic Engine.
- **Game boosters** — speed (1.5×, 2×, 3×), no random battles, Battle+, EXP/AP/Gil multipliers,
  Save anywhere.
- **Mods** — 7th Heaven's Qhimm and Sega catalogs; `.iro`, `.zip` and `.7z` (Google Drive too);
  conflict warnings; options; drag to reorder; how much room each mod takes; Mod Trimmer to save storage.
- **Steam achievements** — opt-in; unlock on your Steam account as you play, with a banner;
  saved offline and sent later.
- **RetroAchievements** — opt-in; sign in, unlock FF7's set as you play (Casual), and see what this
  version can unlock.
- **Steam Cloud saves** — opt-in; with the PC game or FF7Recomp devices only; backups before
  anything is replaced.
- **Help** — Share logs and Report a problem (Settings › Help), offered after a crash;
  Performance stats for frame rate and CPU time per frame.
- **Everyday iOS** — pauses for calls and when you leave the app; the silent switch mutes it;
  files in the Files app.

### Compared with FF7Recomp for Android

Checked against [FF7Recomp for Android](https://github.com/bhuiyah/ff7-recomp-android) 2.0.39
(2026-12-09). Both run the same shared engine core, so most of the game plays the same.
🟢 ahead &nbsp; ✅ has it &nbsp; ➖ partly &nbsp; ❌ not yet

| | iOS | Android |
| --- | :---: | :---: |
| **Engine** | | |
| Shared fixes and features (crashes, mods, field movies) | ✅ through 2.0.36 | ✅ |
| Game boosters, rumble, save states | ✅ | ✅ |
| HDR highlights on HDR screens | 🟢 | ❌ |
| **Mods** | | |
| Ready-made setups (Remastered, Lite, Chibi, Original) | ✅ | ✅ |
| Mod profiles, conflict check, 7th Heaven mod format | ✅ | ✅ |
| Community setups (sharing mod lists) | ❌ | ✅ |
| **Status panel** | | |
| Auto, Commands, Materia and Items tabs; missable warnings | ✅ | ✅ |
| Map and Extras tabs; date points; Slow booster | ✅ | ✅ |
| Weakness badges and big buttons on the side being aimed at | ✅ | ✅ |
| Battle commands in Android 2.0.30's layout and colours | ✅ | ✅ |
| Enemy details as Sense tells them | ✅ | ✅ |
| Portraits and "Cloud's turn" header | ✅ | ✅ |
| HP drops when the damage number shows | ✅ | ✅ |
| Panel in a language mod's font | ❌ | ✅ |
| **Battle taps** | | |
| Target, command and list taps go straight there | 🟢 | ➖ steps the cursor |
| Tap a ready party member to hand them the menu | 🟢 | ❌ |
| Gold outline when ready, red when a command is queued | 🟢 | ❌ |
| Enemies that run away leave the panel | 🟢 | ❌ |
| Fallen enemies stay through their dissolve; nameless stand-ins skipped | 🟢 | ❌ |
| **Screen and layout** | | |
| RetroArch shader presets, and simple screen filters | ✅ | ✅ |
| Side by side layout | ✅ | ✅ |
| Battle by touch with the game full screen (battle tray, side drawer) | 🟢 | ❌ |
| Enemy names and HP over the battle | ✅ | ✅ |
| Swap screens (the game on a second display) | ❌ | ✅ |
| **Accounts** | | |
| Steam achievements and Steam Cloud saves | ✅ | ✅ |
| RetroAchievements sign-in | ✅ | ✅ |

### Known gaps

| Area | Status |
| --- | --- |
| Other iPhones and iPads | Played on a real iPhone Duo only; tested in the simulator on iPhone 17, iPhone 18 Pro and Pro Max, iPad (A16) and iPad mini |
| Narrow fields in 16:9 | Fields whose backgrounds aren't wide enough keep 4:3 with side bars; a widescreen field mod such as Cosmos Limit Break (Get Mods) fills them |
| Save states from before 0.5 | Don't load in 0.5 (the engine says so); game saves are not affected |
| Intel Macs | The Builder's compiler and Python are built for Intel, but not yet tried on an Intel Mac |
| Notarization | The Builder isn't notarized: right-click → Open the first time |
| Windows Builder signing | Not signed: SmartScreen asks the first time (More info → Run anyway). x64 build; not yet tried on Windows on ARM |
| Mod downloads | Mega and forum pages need Safari and Import Mods; RAR isn't supported |
| 4:3 movies in widescreen | Some keep their own black sides, which the screen glow can't fill |
| 120 FPS | Steady for 10 minutes on the iPhone Duo with glow or reflection on; longer sessions and other devices not yet measured |
| Original frame rate | Runs at about 29.7 FPS instead of 30 since it rests between frames |
| Quitting | Closes the app; open it again to play |

---

## Roadmap

Planned by version; the order may change as reports come in.

### Next

| Version | Plan |
| --- | --- |
| **Later — Mac, iCloud, MetalFX, more devices** | The game on the Mac, from the same Builder. **More devices**: regular iPhones and iPads tested on real hardware beyond the Duo. Saves, save states and mods synced through iCloud. MetalFX upscaling for less heat and longer battery. Controller rumble, DualSense adaptive triggers, and Taptic feedback on the touch pad. |
| **Toward 1.0** | Community setups (sharing your own mod lists); an external display with the device as controller and status panel; in-app install help. |

### Shipped

| Version | Highlights |
| --- | --- |
| [**0.12**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.12) | **Updates:** the Mac and Windows Builders update themselves from GitHub, and the app shows Builder Update Available on its main page; the side drawer's Auto tab with what can be missed and a glowing handle; Limit bars in the battle tray; guide and quit stay up over the tray; engine core v1.4.0 |
| [**0.11.1**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.11.1) | Enemy HP for the whole battle in Single Screen Mode (Always show), the ATB as a gold outline round each party card, a grab handle for the side drawer, HP and MP in full in the panel's turn header; engine core v1.4.0 |
| [**0.11**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.11) | Single Screen Mode: a battle tray rising on each turn with named targets, enemy HP over the battle, a side drawer with enemy details and Extras; portraits and an Android-style turn header on the panel; engine core v1.4.0 |
| [**0.10**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.10) | Side by side; RetroArch shader presets; Map and Extras tabs with date points and counters; seven panel buttons as on Android with a Slow booster; weakness badges and big target buttons; a scrolling battle header; engine core v1.4.0 |
| [**0.9.1**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.9.1) | Direct battle taps: targets, commands, lists and party switches go straight there; OK confirms All spells; gold and red outlines for ready and queued members; enemies that run away leave the panel; engine core v1.3.1 |
| [**0.9**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.9) | Ready-made setups (Remastered, Remastered Lite, Chibi, Original game) from Android 2.0; mod profiles; HDR highlights on HDR screens; engine core v1.3.0 |
| [**0.8**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.8) | RetroAchievements sign-in and a list of what this version can unlock; Steam achievements list; screen filters (CRT, Scanlines, LCD grid); commands in Auto with Android 2.0.30's layout and colours, a cursor through the whole menu with a hand you can turn off, an Enemy Info tab; Settings › Achievements and Saves; engine core v1.2.0 with Android 2.0.36's RetroAchievements and mod fixes |
| [**0.7c**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.7c) | No crash when the world map first loads after Midgar |
| [**0.7b**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.7b) | The status panel skips the Rufus fight's nameless stand-in enemy ("#3"), which can't be targeted |
| [**0.7a**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.7a) | An enemy that takes a defeated one's place (the Heli Gunner) shows on the status panel, in Commands and Auto |
| [**0.7**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.7) | Status panel tabs (Auto with enemy details in battle, Commands, Materia, Items, Key items), missable warnings, a wider panel; engine core with Android 2.0.14-2.0.27 fixes, Keep normal speed, FFNx's lighting table and Shadow detail |
| [**0.6.2**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.6.2) | Battle menu colors: enemy targets red, the party blue; Limit pink and pulsing when ready |
| [**0.6.1**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.6.1) | Battle menu targets no longer cycle in fights with several enemies (engine core with learned target moves) |
| [**0.6**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.6) | Battle commands on the status panel: commands, Magic, Summon, Item, Limit and targets as touch buttons that steer the game's own menu (engine core with faster touch steering) |
| [**0.5.6**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.5.6) | Steam Cloud: deleted saves stay deleted, no save swaps after Play; Mac Builder keeps a sign-in the Keychain refused; Windows QR sign-in survives a reconnect |
| [**0.5.5**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.5.5) | FF7Recomp Builder for Windows (finds the game in Steam, its own compiler and Python, Steam sign-in code for achievements); both Builders say they need the 2026 Steam re-release |
| [**0.5.4**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.5.4) | Screen glow and reflection from a small blurred copy (engine core with a Metal present hook): steady 120 FPS on the iPhone Duo; Back in the guide |
| [**0.5.3a**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.5.3a) | Enemy health bars on the status panel match the battle screen (engine core 1.1.3) |
| [**0.5.3**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.5.3) | iPad: the whole screen upright and sideways (Stretch to fill on by default), screen reflection; "iPad" in the app's text; welcome and Settings fixes |
| [**0.5.2**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.5.2) | Big mods install (engine core 1.1.2); a room check before downloading; clear failures; mod storage on the Mods screen |
| [**0.5.1a**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.5.1a) | Stretch to fill in 4:3 and upright: no black bars |
| [**0.5.1**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.5.1) | Mod Trimmer; mod caches cleared after updates; movie skips no longer soft-lock (engine core 1.1.1); the logo over Midgar on the home screen |
| [**0.5**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.5) | Engine core 1.1 with 63 fixes and features from FF7Recomp for Android; Game boosters, rumble, Always run, 60/30 FPS, stretch to fill, Advanced lighting, volumes |
| [**0.4.1**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.4.1) | Steam Cloud saves, shared with the PC game or FF7Recomp devices only |
| [**0.4**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.4) | Steam achievements with an unlock banner (sign in with the Builder's code); home screen art from your opening movie; a welcome screen |
| [**0.3.7a**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.3.7a) | Small fixes: Steam download stays in its folder; a mod that can't be deleted keeps its place |
| [**0.3.7**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.3.7) | Original frame rate rests between frames (a quarter of a core instead of a whole one); heat in Performance stats |
| [**0.3.6**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.3.6) | 60 FPS at a steady 60 and 120 FPS at 120 (frame pacing); frame timing in Performance stats |
| [**0.3.5a**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.3.5a) | Small fixes: clearer Display settings |
| [**0.3.5**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.3.5) | Builder without Xcode (its own clang, lld and Python); the game in its own library; Performance stats |
| [**0.3.4**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.3.4) | Reflection strength (10–200%); screen glow in the bars around the picture |
| [**0.3.3**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.3.3) | Screen reflection on the iPhone Duo |
| [**0.3a**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.3a) | Widescreen; the Builder downloads the game from Steam |
| [**0.2.x**](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.2.0) | The first Builder; Get Mods; 60 and 120 FPS; Share logs; the guide reader |

---

## How it works

- **Static recompilation.** The PC game's `ff7_en.exe` (32-bit x86) is translated to C ahead of
  time and compiled for ARM64 into the app's game library (`Frameworks/libff7_guest.dylib`).
  Windows is replaced by a thin host layer, and the game's memory lives in a 4 GB-aligned window.
- **Rendering and audio.** [FFNx](https://github.com/julianxhokaxhiu/FFNx) draws through bgfx on
  **Metal**; movies play through FFmpeg, music through SoLoud, and sound effects through CoreAudio.
- **The Builder.** Your Mac or Windows PC translates and compiles the game with the Builder's own clang and lld
  (built from LLVM's source) and Python, then links it against a ready-made app. No Apple SDK and
  no Xcode are involved, and the Builder carries no game code.
- **The core** comes from the Android port, fetched pinned and patched for Apple (`tools/`,
  `patches/`).

Building from source: **[`docs/BUILDING.md`](docs/BUILDING.md)**.

---

## Credits

FF7Recomp for iOS stands on the work of these projects and people.

**[FFNx](https://github.com/julianxhokaxhiu/FFNx)** — rendering, movies, timing fixes and the
modding surface; the next-generation FINAL FANTASY VII / VIII modding platform (GPL-3.0). FFNx
continues [FF7_OpenGL](https://github.com/Aali132/ff7_opengl) by
[Aali](http://forums.qhimm.com/index.php?topic=14922.0). Its core team, as listed by the project:
[Julian Xhokaxhiu](https://github.com/julianxhokaxhiu),
[Tang-Tang Zhou](https://github.com/tangtang95),
[Jérôme Arzel](https://github.com/myst6re) and
[CosmosXIII](https://github.com/CosmosXIII). More contributors and earlier Qhimm-era work are
credited in [FFNx's own README](https://github.com/julianxhokaxhiu/FFNx#credits).

**[FF7Recomp for Android](https://github.com/bhuiyah/ff7-recomp-android)** — the
static-recompilation core this port is built on. Its Apple fork,
[FF7Recomp Core for Apple](https://github.com/eepykith/ff7recomp-core), is this app's engine.

**The Builder** uses [LLVM](https://llvm.org/)'s clang and lld (Apache 2.0 with LLVM exceptions),
[CPython](https://www.python.org/) from
[python-build-standalone](https://github.com/astral-sh/python-build-standalone) (PSF licence),
[Capstone](https://www.capstone-engine.org/) and [pefile](https://github.com/erocarrera/pefile)
for the translation. Its Steam download follows [SteamKit2](https://github.com/SteamRE/SteamKit)'s
protocol and the Android port's use of [JavaSteam](https://github.com/Longi94/JavaSteam), with
message definitions from [SteamDatabase/Protobufs](https://github.com/SteamDatabase/Protobufs), and
unpacks Steam's files with the [LZMA SDK](https://www.7-zip.org/sdk.html)'s decoder (public domain)
and [Zstandard](https://github.com/facebook/zstd)'s (BSD). The Windows Builder's window is a
[.NET](https://dotnet.microsoft.com/) app (MIT) that signs in to Steam with
[SteamKit2](https://github.com/SteamRE/SteamKit) (LGPL-2.1) and draws its QR codes with
[QRCoder](https://github.com/codebude/QRCoder) (MIT).

**The engine** also uses [bgfx](https://github.com/bkaradzic/bgfx),
[FFmpeg](https://ffmpeg.org/) and [SoLoud](https://solhsa.com/soloud/).

---

## Legal

FF7Recomp for iOS is **GPL-3.0** ([`LICENSE`](LICENSE)), like FFNx and the Android port.

You need your own Steam copy of FINAL FANTASY VII. Builds that include the game are for your own
devices only and must not be distributed. Not affiliated with or endorsed by Square Enix.
FINAL FANTASY is a trademark of Square Enix. **Sideload only — not on the App Store.**

<p align="center">
  <sub>FF7Recomp for iOS · a fan project · made with care for one of the great games</sub>
</p>
