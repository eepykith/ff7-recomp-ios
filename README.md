<p align="center">
  <img src="docs/media/hero-banner.png" alt="FF7Recomp for iOS — green Materia over a Midgar skyline under a starfield and orange meteor" width="100%">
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
</p>

<p align="center">
  <a href="https://github.com/eepykith/ff7-recomp-ios/releases/latest"><img src="https://img.shields.io/badge/Download-FF7Recomp%20Builder%20for%20Mac-2ea44f?style=for-the-badge" alt="Download FF7Recomp Builder for Mac"></a>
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
> **No game is included.** FF7Recomp Builder, a free Mac app, makes the game from **your own Steam
> copy** of FINAL FANTASY VII. iOS can't compile code on the device, so your Mac does it once.

> [!NOTE]
> **Pre-release, [v0.5.2](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.5.2).** Played
> on an iPhone Duo through the first reactor; the full game is expected to be playable. Expect rough
> edges. Sideload only — not on the App Store.

---

## What's new in 0.5.2

**Big mods install.** A mod that unpacks to many gigabytes (SYW Unified Fields Textures: 2.4 GB to
download, 17.6 GB installed) no longer fails when iOS still has to free the space it holds for
caches; the app checks the room before downloading, and a failed install says why. **Mod storage**:
the Mods screen shows how much room each mod takes, with a bar of the biggest and the free space.
[Release notes →](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.5.2)

## What's new in 0.5.1a

**No more black bars.** Stretch to fill now works in 4:3 too: the game draws into the black bands
it keeps at the top and bottom, so the picture meets the screen glow, and held upright with the
status panel the picture reaches the screen's sides.
[Release notes →](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.5.1a)

## What's new in 0.5.1

**Mod Trimmer.** Mods › Options › Trim… deletes the files a mod's chosen options never use, to
save storage: Enhanced Stock UI drops about 400 MB. It shows what will go first; the mod's options
stay locked until you install it again. **Fresh mod caches**: after an app update, or when a mod
changes, its cached files are cleared before you play. **Movie skips**: skipping a field movie no
longer leaves a scene waiting for a frame that never comes. The home screen now shows Midgar behind
the FINAL FANTASY VII logo from your opening movie.
[Full release notes →](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.5.1)

## What's new in 0.5

**A new engine.** FF7Recomp now runs on
[FF7Recomp Core for Apple](https://github.com/eepykith/ff7recomp-core) 1.1, its own engine
repository, with 63 fixes and features from FF7Recomp for Android: crash fixes (Cosmos Gaia's world
map and chocobos, the snowboard minigame, Wonder Square, the Whirlwind Maze at 60 and 120 FPS,
models without a head piece), sturdier save states, faster starts with mods, frame-rate mods at every
frame rate, DDS mod textures and FF7Music's PSF music.

**New settings.** A Game boosters page (speed steps and start speed, no random battles, Battle+,
EXP, AP and Gil up to 10×, Save anywhere); Always run; Hold OK to repeat in battles; Rumble on the
iPhone's Taptic Engine; "60 FPS, battles at 30"; Stretch to fill for 16:9; Advanced lighting, with an
option to turn it off in battles; and music and sound effect volumes, sound effects up to 400%.

Save states made with earlier versions don't load in 0.5; your game saves are not affected. The
Builder lifts your game again the first time, which takes a few minutes longer.
[Full release notes →](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.5)

## What's new in 0.4.1

**Steam Cloud saves.** Your saves sync with FINAL FANTASY VII's Steam Cloud when FF7Recomp opens,
before you play and when you leave the game: start on the iPhone, go on on your PC, and back.
Share them with the PC game, or keep them to FF7Recomp devices (shared with FF7Recomp on Android).
Opt-in, in Settings › Steam Cloud saves, once you're signed in for Steam achievements.
[Full release notes →](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.4.1)

## What's new in 0.4

**Steam achievements.** Sign in once (FF7Recomp Builder shows a code to scan with the iPhone) and
the game's achievements unlock on your Steam account as you play, with a banner in the game. Without
internet they wait on the iPhone and are sent later. It's opt-in, and you never type your Steam
password into FF7Recomp. **A home screen with art from your own opening movie**, made on the iPhone
from your copy, and **a welcome screen** the first time you open a fresh install.
[Full release notes →](https://github.com/eepykith/ff7-recomp-ios/releases/tag/v0.4)

| Welcome | Home screen | Steam achievements |
| :---: | :---: | :---: |
| <img src="docs/screenshots/welcome.jpg" alt="Welcome: Midgar art, Your FINAL FANTASY VII is ready, five points, Play" width="260"> | <img src="docs/screenshots/home.jpg" alt="Home screen: Midgar from the opening movie with Play; Game files, Mods, Settings" width="260"> | <img src="docs/screenshots/steam-settings.jpg" alt="Settings, Steam achievements: Scan the Code from the Builder, Sign In with Another Phone" width="260"> |
| The first launch of a fresh install. | Art from your own opening movie, with **Play**. | Settings › Steam achievements: opt-in. |

![Achievement unlocked: First Blood, 5, over the top of the game](docs/screenshots/achievement-banner.jpg)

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
The Mac Builder downloads your game straight from Steam (or uses your install) and checks it is
the current release.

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

<table>
<tr>
<td width="62%"><img src="docs/screenshots/duo-portrait.jpg" alt="iPhone Duo open and upright in No. 5 Reactor: the 16:9 game in the top half; below, a soft blue reflection of the game glows behind the status panel with Cloud, Barret and Tifa, the quick buttons and the touch pad at the sides"></td>
<td>

### iPhone Duo, upright

Open or half-folded, the game sits in the **top half**, clear of the fold. Below it, a **status
panel** shows the location, play time, gil, HP / MP / Limit (and ATB and enemy HP in battle), with
quick buttons for the menu, save states, speed and battles.

A soft, blurred **reflection** of the game glows behind the panel and the pad; set its strength in
Settings › Display.

The pad sits at the sides and hides when a controller connects.

</td>
</tr>
</table>

| iPhone Duo open, landscape | iPhone Duo closed (outer screen) |
| :---: | :---: |
| ![iPhone Duo open in landscape with screen glow: the 16:9 picture across the full width, the bars above and below filled with its blurred blue, the see-through pad over its edges](docs/screenshots/duo-open-landscape.jpg) | ![iPhone Duo closed: the 16:9 game on the outer screen with the pad clear of the camera](docs/screenshots/duo-closed.jpg) |
| **Widescreen** fills the width; **screen glow** fills the bars with the picture's colours. | The outer screen turns landscape; the pad stays clear of the camera. |

| Any iPhone, landscape |
| :---: |
| ![iPhone 18 Pro in landscape: the 16:9 picture nearly edge to edge, the pad over it](docs/screenshots/iphone18pro.jpg) |
| 16:9 fills an iPhone almost edge to edge. Round d-pad, big **OK** / **Back**; slide without lifting; multi-touch. |

<table>
<tr>
<td width="40%"><img src="docs/screenshots/duo-guide.jpg" alt="iPhone Duo upright: the game on top, a text walkthrough open in the status panel's place, the pad at the sides"></td>
<td>

### A guide beside the game

📖 opens your guide where the status panel was, so you can read and scroll while you play.
**Find guides on GameFAQs** saves one for offline reading, or add your own TXT, HTML or PDF. Each
guide keeps your place. On a single screen it opens full screen and the game pauses.

</td>
</tr>
</table>

| Your pad, your way | Buttons shown | Settings |
| :---: | :---: | :---: |
| ![Size and layout: the pad over a stand-in for the game, OK selected with a slider to resize it](docs/screenshots/pad-layout.jpg) | <img src="docs/screenshots/buttons-shown.jpg" alt="Buttons shown: D-pad, OK, Back, Menu, Switch, L1, R1, Select, Start, each with a switch" width="260"> | <img src="docs/screenshots/settings.jpg" alt="Settings: Appearance System/Light/Dark, Picture 16:9 widescreen, Frame rate, On-screen pad, Buttons shown, Size and layout" width="260"> |
| **Size and layout**: drag to move, tap one to resize; kept for each way you hold the device. | Hide any button; it still works on a controller. | Widescreen or 4:3, frame rate, reflection, glow, light or dark launcher. |

| Mods | Get Mods | A catalog mod |
| :---: | :---: | :---: |
| <img src="docs/screenshots/mods.jpg" alt="Mods: Get Mods on top, the installed mods numbered in load order with on/off switches" width="260"> | <img src="docs/screenshots/getmods.jpg" alt="Get Mods: 7th Heaven's catalogs, 115 mods, All / Installed / Updates" width="260"> | <img src="docs/screenshots/moddetail.jpg" alt="Echo-S in Get Mods: preview, category, author, version, size, Install" width="260"> |
| Numbered load order; the first wins. Drag to reorder; switch each on or off. | 7th Heaven's Qhimm and Sega catalogs: search, categories, updates. | Preview and details; **Install** downloads it in the background. |

| Touch and hold a mod | Mod options |
| :---: | :---: |
| <img src="docs/screenshots/modmenu.jpg" alt="Touch and hold a mod: Options and Delete" width="260"> | <img src="docs/screenshots/modoptions.jpg" alt="Compact Battle UI options: switched on, Battle UI Style" width="260"> |
| **Options…** or **Delete**. | The mod's own settings, applied the next time the game starts. |

| First launch | FF7Recomp Builder (Mac) | Download from Steam |
| :---: | :---: | :---: |
| <img src="docs/screenshots/setup.jpg" alt="First launch: game files confirmed, Play" width="260"> | ![FF7Recomp Builder: your game found and checked, Build FF7Recomp.ipa](docs/screenshots/mac-builder.jpg) | ![Download from Steam: sign in once with a QR code; downloaded game files kept for the next build, with Remove](docs/screenshots/mac-steam.jpg) |
| Confirms your Steam game files, then **Play**. Mods unlock after that. | Finds Steam or your download, checks your copy, builds **FF7Recomp.ipa**. | Sign in once with a QR code in the Steam app; the files come straight from Steam. |

---

## Requirements

| You need | Details |
| --- | --- |
| **A Mac** | Apple silicon or Intel, macOS 14 or later, about **8 GB free** (game download, build and IPA). **No Xcode**: the Builder carries its own compiler. |
| **FINAL FANTASY VII on Steam** | The current Steam Edition. Patched or older installs are not supported. |
| **An iPhone or iPad** | iOS / iPadOS 17 or later. Played and tested on the iPhone Duo; see [Known gaps](#known-gaps). |
| **A way to sideload** | [SideStore](https://sidestore.io/), [AltStore](https://altstore.io/), [Sideloadly](https://sideloadly.io/), a development profile, or similar. |

---

## Get started

### 1. Download the Builder

Download **FF7Recomp Builder** from
[Releases](https://github.com/eepykith/ff7-recomp-ios/releases/latest) (about 145 MB), unzip it,
and move it to Applications.

> [!TIP]
> The Builder is **not notarized** yet. The first time, right-click it → **Open**, or go to System
> Settings → Privacy & Security → **Open Anyway**.

### 2. Get your game files

- **Download from Steam…** — sign in once by scanning a QR code with the Steam app on your phone
  (Steam Guard › Scan a QR code). You never type your Steam password into the Builder. It downloads
  the files your account owns (about 3.6 GB) straight from Steam and checks each one; no Mac Steam
  app needed. If the download stops, press it again and it picks up where it left off.
- **Or use your Steam install** — the Builder finds it, or **Choose…** its folder.

The Builder checks that your copy is the game as Steam sells it today, with no patches.

> [!TIP]
> **"FF7Recomp Builder wants to access key … Steam sign-in … in your keychain"** is the Builder
> asking for the Steam sign-in it saved in your Mac's Keychain, so you don't scan the QR code
> again. It holds a sign-in token, never your Steam password. Type your **Mac's login password** and choose
> **Always Allow**. A new version of the Builder asks once more, because macOS sees it as a
> different app. **Deny** only means you sign in to Steam again.

### 3. Build your IPA

Click **Build FF7Recomp.ipa…**. The Builder translates the game to C, compiles it for iOS/iPadOS
with its own compiler, and packs it with your game files. The first build takes a few minutes;
the IPA is about **3 GB**.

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
| Open in landscape, or closed | The game fills the active screen |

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

Played on an **iPhone Duo** through the first reactor; the full game is expected to be playable.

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
- **Steam Cloud saves** — opt-in; with the PC game or FF7Recomp devices only; backups before
  anything is replaced.
- **Help** — Share logs and Report a problem (Settings › Help), offered after a crash;
  Performance stats for frame rate and CPU time per frame.
- **Everyday iOS** — pauses for calls and when you leave the app; the silent switch mutes it;
  files in the Files app.

### Known gaps

| Area | Status |
| --- | --- |
| Other iPhones and iPads | The app supports them, but only the iPhone Duo and the simulator are tested; wider testing is planned for later |
| Save states from before 0.5 | Don't load in 0.5 (the engine says so); game saves are not affected |
| Intel Macs | The Builder's compiler and Python are built for Intel, but not yet tried on an Intel Mac |
| Notarization | The Builder isn't notarized: right-click → Open the first time |
| Mod downloads | Mega and forum pages need Safari and Import Mods; RAR isn't supported |
| 4:3 movies in widescreen | Some keep their own black sides, which the screen glow can't fill |
| 120 FPS | Limited by the graphics chip: as the device warms up, more frames come slightly late |
| Original frame rate | Runs at about 29.7 FPS instead of 30 since it rests between frames |
| Quitting | Closes the app; open it again to play |

---

## Roadmap

Planned by version; the order may change as reports come in.

### Next

| Version | Plan |
| --- | --- |
| **0.6 — Battle commands on the panel** | On the iPhone Duo upright: pick commands, spells, items and targets with big buttons on the status panel, like a dual-screen handheld. |
| **Later — Mac, iCloud, MetalFX, more devices** | The game on the Mac, from the same Builder. **More devices**: regular iPhones and iPads tested beyond the Duo. Saves, save states and mods synced through iCloud. MetalFX upscaling for less heat and longer battery. Controller rumble, DualSense adaptive triggers, and Taptic feedback on the touch pad. |
| **Toward 1.0** | **Mod profiles**: keep several mod lists and switch between them, such as a full overhaul for one playthrough and the original look for another. **Missable warnings** on the status panel: when something is about to become unobtainable, a short gold note lists what to pick up before you move on. No spoilers: it only mentions areas you've already visited and never hints at what's coming. HDR for brighter magic and Mako glow; an external display with the device as controller and status panel; display filters; in-app install help. Also a **Windows Builder**. |

### Shipped

| Version | Highlights |
| --- | --- |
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
- **The Builder.** Your Mac translates and compiles the game with the Builder's own clang and lld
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
and [Zstandard](https://github.com/facebook/zstd)'s (BSD).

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
