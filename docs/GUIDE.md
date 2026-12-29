# FF7Recomp user guide

Everything FF7Recomp does on your iPhone or iPad: what each feature is, where to find it, how to use
it and what to watch for. Written for version 1.4.

Haven't installed FF7Recomp yet? Start with [Get started](../README.md#get-started), then come back
here. From 1.0 you can install FF7Recomp from the release and [build the game on your
device](#build-the-game-on-your-device), with no computer.

## How to search this guide

| Where you're reading | How to search |
| --- | --- |
| **In FF7Recomp** | Settings › **User guide**, then type in the search field at the top. It works without internet. |
| **On GitHub, on a computer** | Press **Ctrl + F** (Windows) or **⌘ + F** (Mac). The outline button at the top right of this page lists every heading and has a filter of its own. |
| **On GitHub, on an iPhone or iPad** | In Safari, open the page menu or the Share menu and choose **Find on Page**. |

Not sure what something is called? Try the [A-Z index](#a-z-index) at the end. It also lists the
everyday words for things, such as "fast forward" and "cheats".

## Contents

<!-- contents: written by tools/make_user_guide.py -->
1. **[How to search this guide](#how-to-search-this-guide)**
2. **[How each feature is written up](#how-each-feature-is-written-up)**
3. **[First start](#first-start)**
    - [The Welcome screen](#the-welcome-screen)
    - [The main page](#the-main-page)
    - [Set things up before you play](#set-things-up-before-you-play)
    - [Language](#language)
    - [Quit the game](#quit-the-game)
    - [Pause, calls and other apps](#pause-calls-and-other-apps)
4. **[Build the game on your device](#build-the-game-on-your-device)**
    - [What you need](#what-you-need)
    - [Development or distribution certificate?](#development-or-distribution-certificate)
    - [1. Download your game from Steam](#1-download-your-game-from-steam)
    - [2. Add your signing certificate](#2-add-your-signing-certificate)
    - [3. Build](#3-build)
    - [4. Close FF7Recomp and open it again](#4-close-ff7recomp-and-open-it-again)
    - [If the build stops](#if-the-build-stops)
    - [Build again after an update](#build-again-after-an-update)
5. **[Ways to hold your device](#ways-to-hold-your-device)**
    - [What each device shows](#what-each-device-shows)
    - [Side by side](#side-by-side)
    - [Play on a TV](#play-on-a-tv)
    - [What shows over the game](#what-shows-over-the-game)
6. **[Controls](#controls)**
    - [The touch buttons](#the-touch-buttons)
    - [Button combinations](#button-combinations)
    - [Move and resize the buttons](#move-and-resize-the-buttons)
    - [D-pad style](#d-pad-style)
    - [Choose which buttons show](#choose-which-buttons-show)
    - [Show or hide the whole touch pad](#show-or-hide-the-whole-touch-pad)
    - [Game controllers](#game-controllers)
    - [Controller hotkeys](#controller-hotkeys)
    - [Always run](#always-run)
    - [Hold OK to repeat in battles](#hold-ok-to-repeat-in-battles)
    - [Rumble](#rumble)
7. **[Status panel](#status-panel)**
    - [The header](#the-header)
    - [Panel style](#panel-style)
    - [Auto tab](#auto-tab)
    - [What each member is about to do](#what-each-member-is-about-to-do)
    - [Enemy Info tab](#enemy-info-tab)
    - [Materia tab](#materia-tab)
    - [Items tab](#items-tab)
    - [Key Items tab](#key-items-tab)
    - [Map tab](#map-tab)
        - [Area map](#area-map)
    - [Extras tab](#extras-tab)
    - [The seven buttons](#the-seven-buttons)
    - [Missable warnings](#missable-warnings)
    - [Date points](#date-points)
    - [Enemy Skills](#enemy-skills)
    - [The game's battle windows](#the-games-battle-windows)
    - [When the panel is empty](#when-the-panel-is-empty)
8. **[Single Screen Mode](#single-screen-mode)**
    - [Battle tray](#battle-tray)
    - [Enemy HP](#enemy-hp)
    - [Side tray](#side-tray)
9. **[Battles by touch](#battles-by-touch)**
    - [Choose an action](#choose-an-action)
    - [Pick a target](#pick-a-target)
    - [Change whose turn it is](#change-whose-turn-it-is)
    - [What the colours mean](#what-the-colours-mean)
    - [Weakness badges](#weakness-badges)
    - [Hand cursor](#hand-cursor)
    - [What still needs the buttons](#what-still-needs-the-buttons)
10. **[Saving](#saving)**
    - [Game saves and save states](#game-saves-and-save-states)
    - [Save states](#save-states)
        - [Ten slots](#ten-slots)
        - [Pick up where you left off](#pick-up-where-you-left-off)
        - [When a state can't be saved or loaded](#when-a-state-cant-be-saved-or-loaded)
    - [Save anywhere](#save-anywhere)
    - [Steam Cloud saves](#steam-cloud-saves)
        - [Turn it on](#turn-it-on)
        - [When it syncs](#when-it-syncs)
        - [If both sides changed](#if-both-sides-changed)
11. **[Game boosters](#game-boosters)**
    - [Two ways to use them](#two-ways-to-use-them)
    - [Speed](#speed)
    - [No random battles](#no-random-battles)
    - [Battle+](#battle)
    - [Auto battle](#auto-battle)
    - [EXP, AP and Gil](#exp-ap-and-gil)
12. **[Picture and screen effects](#picture-and-screen-effects)**
    - [Picture: widescreen or 4:3](#picture-widescreen-or-43)
    - [Stretch to fill](#stretch-to-fill)
    - [Frame rate](#frame-rate)
    - [Keep normal speed](#keep-normal-speed)
    - [Advanced lighting](#advanced-lighting)
    - [HDR highlights](#hdr-highlights)
    - [Screen glow](#screen-glow)
    - [Screen reflection](#screen-reflection)
    - [Screen filter](#screen-filter)
    - [Sharpen](#sharpen)
    - [RetroArch shaders](#retroarch-shaders)
    - [Light or dark app](#light-or-dark-app)
    - [Save battery and heat](#save-battery-and-heat)
13. **[Sound](#sound)**
    - [Music and sound effect volume](#music-and-sound-effect-volume)
    - [Silent mode](#silent-mode)
14. **[Mods](#mods)**
    - [Ready-made setups](#ready-made-setups)
    - [Get mods from the catalogs](#get-mods-from-the-catalogs)
    - [Mods that need a browser](#mods-that-need-a-browser)
    - [Add your own mods](#add-your-own-mods)
    - [Switch on and put in order](#switch-on-and-put-in-order)
    - [Warnings between mods](#warnings-between-mods)
    - [A mod's options](#a-mods-options)
    - [Profiles](#profiles)
    - [Storage, trim and delete](#storage-trim-and-delete)
15. **[Achievements](#achievements)**
    - [Steam achievements](#steam-achievements)
        - [Sign in with your Steam account](#sign-in-with-your-steam-account)
        - [Sign in with the Builder](#sign-in-with-the-builder)
        - [Sign in with another phone](#sign-in-with-another-phone)
        - [Once you're signed in](#once-youre-signed-in)
    - [RetroAchievements](#retroachievements)
16. **[Guide reader](#guide-reader)**
    - [Add a guide](#add-a-guide)
    - [Read it](#read-it)
17. **[Updates](#updates)**
    - [From your app store](#from-your-app-store)
    - [With the Builder](#with-the-builder)
    - [When the Builder can't update itself](#when-the-builder-cant-update-itself)
18. **[Your files](#your-files)**
    - [The FF7Recomp folder](#the-ff7recomp-folder)
    - [Back up or move to another device](#back-up-or-move-to-another-device)
    - [Free up space](#free-up-space)
19. **[Help and problem reports](#help-and-problem-reports)**
    - [The app and installing](#the-app-and-installing)
    - [Picture and speed](#picture-and-speed)
    - [Controls and the panel](#controls-and-the-panel)
    - [Saves, mods and sound](#saves-mods-and-sound)
    - [Report a problem](#report-a-problem)
20. **[Every setting](#every-setting)**
21. **[A-Z index](#a-z-index)**
<!-- /contents -->

## How each feature is written up

Most features start with the same three lines:

- **Where:** the path to it, such as Settings › Display › Screen glow.
- **Starts as:** how it's set before you change anything.
- **Works on:** the devices, or the way of holding them, it needs. Left out when it works everywhere.

A few words used throughout:

| Word | Meaning |
| --- | --- |
| **Upright** | Portrait: the device taller than it is wide |
| **Sideways** | Landscape: the device wider than it is tall |
| **Touch pad** | The see-through buttons drawn over the game. Settings calls it the on-screen pad. |
| **Status panel** | The blue panel with the party, the map, items and more, beside or below the game |
| **ATB** | The gauge that fills before a party member can act in battle |
| **Field** | Towns, buildings and dungeons: everywhere that isn't the world map, a battle or a menu |

---

## First start

### The Welcome screen

**FF7Recomp from the release** (`FF7Recomp-1.4.ipa`) opens on **Game setup** the first time: it has
no game in it yet. Follow [Build the game on your device](#build-the-game-on-your-device), then tap
**Continue**: it says **Your FINAL FANTASY VII is ready**.

**FF7Recomp you built with the Builder** says **Your FINAL FANTASY VII is ready** the first time.

Either way, that means the game program and its data, built from your own Steam copy, were found
and checked.

- **Play** starts the game straight away.
- **Go to the Home Screen** opens the main page, to look at mods and settings first.

If you installed FF7Recomp over one you had, you've seen all this before: the main page opens
instead, with **What's New**.

### The main page

The top of the main page shows where you are in the game, in a window with the same colours as your
game's own windows (you change those in the game's Config menu): who's in the party with their level
and HP, the place, the play time and your gil.

| What the window says | What it means |
| --- | --- |
| **Where you left off** | FF7Recomp [kept your place](#pick-up-where-you-left-off) when it last left the screen. **Continue** goes straight back there. |
| **Last save** | Your newest save in the game. **Play** opens the game's title screen: pick Continue there. |
| **Your story starts here** | You have no saves yet. **Play** opens the title screen: pick New Game. |

| On the main page | What it's for |
| --- | --- |
| **Play** or **Continue** | Starts the game. With Steam Cloud saves on, it syncs your saves first. |
| **Start at the title screen** | Shows with **Continue**. Starts the game as usual, and deletes the place that was kept. It asks first. |
| **Mods** | Download mods, put them in order and switch between sets of them. It says how many are on, and in which profile. Locked until your game files are confirmed. See [Mods](#mods). |
| **Achievements** | Sign in to Steam or RetroAchievements. See [Achievements](#achievements). |
| **Saves** | Picking up where you left off, and Steam Cloud. See [Saving](#saving). |
| **User guide** | This guide |
| **Settings** | Everything else |
| **Game files** | Shows whether your game files are here and checked, and which version of the game is built in |
| **Update Available** or **Builder Update Available** | Shows only when a newer version is out. See [Updates](#updates). |

Achievements, Saves, User guide and Game files are in Settings too.

<p align="center"><img src="media/1.3/home.jpg" alt="The main page on an iPhone Duo: the FINAL FANTASY VII logo over Midgar, a window with Cloud, Aerith and Tifa where the game was left on the world map, a green Continue button, and tiles for Mods, Achievements, Saves, User guide, Settings and Game files" width="420"></p>

With the device sideways, the tiles are to the right of the window.

### Set things up before you play

Mods and Settings are on the main page, so you can't reach them while the game is running. Change
what you like first, then tap **Play**: everything you chose is in place when the game starts.

To change something later:

1. Save your game.
2. Tap **✕** at the top right, then **Quit**.
3. Open FF7Recomp again and go to Settings or Mods.
4. Tap **Play** and load your save.

Some things can be changed in the middle of a game, without Settings: speed, slow motion, random
battles and Battle+. See [The seven buttons](#the-seven-buttons). [Auto battle](#auto-battle) is on the
status panel's Extras tab.

### Language

The game's text comes in **English, French, German and Spanish**, as in the Steam version. All four
are in the app you built. FF7Recomp's own screens, and the status panel's labels, are in English.

### Quit the game

**✕** at the top right of the game, then **Quit**. FF7Recomp closes completely, and you open it again
to play.

> [!WARNING]
> Anything since your last save is lost when you quit. Save first, in the game or with a
> [save state](#save-states).

With Steam Cloud saves on, quitting sends your saves first. That can take up to 15 seconds; the
screen says so while it works.

### Pause, calls and other apps

There's no pause button to look for: the game pauses by itself, with its sound, whenever you leave
it.

| What happens | What the game does |
| --- | --- |
| You go home, switch apps, open Control Center or lock the device | Pauses, and goes on where it was when you come back |
| A call comes in, or Siri or an alarm takes the sound | Pauses until it's over |
| Another app plays sound over the game, such as a floating video | Pauses, and goes on once that sound stops |
| You open the guide reader full screen | Pauses until you close it |

> [!TIP]
> iOS can close any app that has been in the background for a while. FF7Recomp keeps your place
> when it leaves the screen, and the main page offers to [pick up where you left off](#pick-up-where-you-left-off).

---

## Build the game on your device

FF7Recomp from the release has no game in it. It downloads your own copy from Steam and builds the
game on your iPhone or iPad, the same way FF7Recomp Builder does on a computer, then signs it with
your own certificate so iOS lets it run. You do this once; after an update that changes the game's
engine, FF7Recomp asks you to do it again.

**Where:** Game setup. FF7Recomp opens on it until the game is built; later it's **Game files** on
the main page.

### What you need

| | |
| --- | --- |
| **Your Steam account** | With FINAL FANTASY VII in its library |
| **Your signing certificate** | The `.p12` file your app store signs FF7Recomp with, and its password. With FlareStore it's the certificate you imported into FlareStore; with SideStore, export it from SideStore. It has to be the same certificate that installed FF7Recomp, and a **development** certificate: see [below](#development-or-distribution-certificate). |
| **About 5 GB free** | 3.3 GB of game files, plus room to build |
| **Wi-Fi and 10 minutes** | About 3 minutes to download, about 6 to build on a recent iPhone |

### Development or distribution certificate?

iOS lets FF7Recomp start a game built on the device only when FF7Recomp is signed with a
**development** certificate. Some certificates from stores are **distribution** ones: apps install and
open with them, but iOS refuses the game you build.

- **FF7Recomp tells you.** With a distribution certificate, Game setup says at the top **Your
  certificate can't build on this iPhone** (or iPad). Look there before you download the game.
- **To check it yourself,** ask your store, or open the `.mobileprovision` file that came with the
  certificate as text and find `get-task-allow`: `true` means development; `false`, or no such line,
  means distribution.
- **With a distribution certificate,** build the game on a Mac or Windows PC with
  [FF7Recomp Builder](https://github.com/eepykith/ff7-recomp-ios#with-a-computer), then sign and install
  the `FF7Recomp.ipa` it makes over the app you have. The game is then part of the app, so this limit
  doesn't apply. Or sign FF7Recomp with a development certificate and build on the device.

### 1. Download your game from Steam

1. In Game setup, tap **Download from Steam**.
2. Sign in to Steam if FF7Recomp asks, the same way as for [Steam achievements](#steam-achievements):
   your user name and password, then Steam Guard.
3. Keep FF7Recomp open while it downloads. It takes only the files the game needs, and checks them
   when they're here: **Game files confirmed**.

### 2. Add your signing certificate

1. In the **Game build** section, tap **Add Signing Certificate…**
2. Tap **Choose the .p12 File…** and pick it in Files. Or first put it in FF7Recomp's own folder
   (Files › On My iPhone › FF7Recomp): it then shows in the list, ready to tap.
3. Type the certificate's password and tap **Add**.

FF7Recomp checks that it's the certificate it was installed with, then keeps it and its password in
your device's Keychain. It uses them only to sign the game it builds. **Remove** takes them away
again; the game you built keeps working. **Test Certificate** checks in a second, without building,
that iOS loads what the certificate signs.

### 3. Build

1. Tap **Build the Game on This iPhone**.
2. Keep FF7Recomp on screen until it says **Built**. The screen stays on by itself. The device gets
   warm; plugging it in is a good idea.

<p align="center"><img src="media/1.0/building.png" alt="Building on an iPhone Duo: Compiling the game, 36 of 69, with the files compiled so far and the memory free" width="360"></p>

First FF7Recomp checks that iOS loads what your certificate signs; if iOS refuses, the build stops
there and says why. The bar then shows each step: turning the game program into C (about a minute), compiling it (about 5
minutes, with a count of files), then linking and signing (seconds).

> [!WARNING]
> iOS pauses FF7Recomp while it's in the background, and the build with it. Stay in FF7Recomp until
> it says **Built**.

### 4. Close FF7Recomp and open it again

The game loads only when FF7Recomp starts, so the screen shows two steps:

1. Tap **Close FF7Recomp**.
2. Open FF7Recomp again from the Home Screen, then tap **Continue**.

<p align="center"><img src="media/1.0/built.png" alt="Built: two steps before you can play, Close FF7Recomp and open it again, with a blue Close FF7Recomp button (iPhone Duo)" width="360"></p>

[The main page](#the-main-page) then has **Play**, as after any install.

### If the build stops

| What you see | What to do |
| --- | --- |
| **It closed, or you left it** | Open FF7Recomp and tap **Build** again. It goes on where it stopped: what was done is kept. |
| **"The build seems stuck"** | No file has finished for 6 minutes. Close FF7Recomp, open it again and tap **Build**: it goes on where it stopped. |
| **"The lift stopped"** | The first step can run once each time FF7Recomp starts. Close it, open it again and tap **Build**. |
| **"This certificate isn't the one FF7Recomp was installed with"** | Add the certificate your app store installed FF7Recomp with. Or install FF7Recomp again with this one. |
| **"Your certificate can't build on this iPhone"** | FF7Recomp is signed with a distribution certificate. Use the Builder on a computer, or a development certificate: see [Development or distribution certificate?](#development-or-distribution-certificate) |
| **"iOS won't load what this certificate signs"** or **"iOS didn't load the game"** | iOS refused your certificate's signature. Tap **Remove** next to the certificate, add the one your app store installed FF7Recomp with, and build again. **What iOS said** has the reason. |
| **"The password doesn't open this certificate"** | Check the password: it's the one you set when the `.p12` was made or exported. |

If you report a problem, send the logs too: **Share logs** at the bottom of Game setup, or in Settings ›
Help. They're also in Files › On My iPhone › FF7Recomp › Logs.

### Build again after an update

Updating FF7Recomp keeps the game you built, your game files, saves and mods. When an update changes
the game's engine, the game you built no longer fits it: Game setup shows **Build the game again**.
Tap **Build** as before: about 6 minutes, and no new download.

---

## Ways to hold your device

### What each device shows

| Device | How you hold it | What you see |
| --- | --- | --- |
| **iPhone Duo** | Open or half-folded, upright | The game in the top half, above the fold. The status panel and the touch pad below it. |
| | Open, sideways | The game on the whole screen, or beside the status panel with [Side by side](#side-by-side) |
| | Closed, sideways | The same, on the outer screen |
| **iPad** | Upright | The game at the top. The status panel and the touch pad below it. |
| | Sideways | The game on the whole screen, or beside the status panel with Side by side |
| **Every other iPhone** | Sideways only | The game on the whole screen, or beside the status panel with Side by side |

So there are two ways to play:

1. **With the [status panel](#status-panel):** held upright, or sideways with Side by side on.
2. **With the game on the whole screen:** held sideways with Side by side off. The app calls this
   [Single Screen Mode](#single-screen-mode), and it has tools of its own that lie over the game.

You can turn, open, close or half-fold the device at any moment. The game follows and keeps going.

<p align="center"><img src="media/guide/duo-turn-fold.gif" alt="Animation: an iPhone Duo turning from sideways to upright, where the status panel appears below the game, then half-folding with the panel on the lower half" width="300"> <img src="media/guide/ipad-turn.gif" alt="Animation: an iPad turning from sideways to upright; the status panel appears below the game" width="300"></p>

### Side by side

Puts the status panel beside the game when you hold the device sideways, so you can have both without
turning it upright. The picture gets smaller to make room.

- **Where:** Settings › Status panel › **Side by side**
- **Starts as:** Off
- **Works on:** every iPhone and iPad, held sideways

<p align="center"><img src="media/guide/side-by-side.jpg" alt="Side by side on an iPhone 18 Pro: the game on the left, the status panel with the world map, its tabs and seven buttons on the right" width="640"></p>

**Swap sides**, which appears under it once it's on, puts the panel on the left and the game on the
right.

Good to know:

- The touch pad gets its own layout for each side: with the panel on the right, the four main buttons
  stand in a column at the screen's edge. You can change each one in
  [Size and layout](#move-and-resize-the-buttons).
- While Side by side is on, the [Single Screen Mode](#single-screen-mode) settings are hidden. The
  battle tray and side tray aren't needed, since the panel shows the same things.

### Play on a TV

Connect a TV and the game plays on the TV, while your device becomes the status panel and the touch
pad.

- **How:** AirPlay to an Apple TV or AirPlay TV (Control Center › **Screen Mirroring**), or a cable
  (USB-C to HDMI, or a Lightning adapter)
- **Starts as:** On whenever a TV is connected; there's no setting
- **Works on:** every iPhone and iPad

What you see:

- **On the TV:** the game, as large as the TV allows, with bars at the sides when the picture is 4:3.
  Before you start the game it shows FF7Recomp's name. The sound goes to the TV too. Achievement and
  Enemy Skill banners show at the top of the TV.
- **On the device, sideways:** the status panel with its buttons below it, as wide and tall as the
  screen allows. The touch pad keeps to the two sides: on the left L1 and R1, Select and Start in two
  rows at the top and the d-pad level with the A button, and on the right the four main buttons, as in
  [Side by side](#side-by-side).
- **On an iPhone Duo or iPad held upright:** the status panel and its buttons from top to bottom, with
  the touch pad in slim columns beside them, so the panel gets most of the width.

Good to know:

- Connect or disconnect the TV at any moment. The game moves over and keeps going.
- With a [game controller](#game-controllers) connected the touch pad hides, as it does without a TV,
  and the panel takes the whole width.
- The game keeps the device's [frame rate](#frame-rate) setting, but a TV usually shows at most 60
  frames a second.
- TV mode has its own touch pad layout. To move or resize its buttons, open
  [Size and layout](#move-and-resize-the-buttons) and pick **With a TV** at the top.

### What shows over the game

The status panel and the trays show most of what a battle needs, so you can leave the picture as bare as
you like. Each way to play has its own switches and a small picture of how it looks with them.

- **Where:** Settings › **Game screen**, then the way you play: **Upright with the status panel** (iPhone
  Duo and iPad), **Side by side**, **Single Screen Mode** or **On a TV**
- **Works on:** every iPhone and iPad

<p align="center"><img src="media/1.3/game-screen.jpg" alt="Settings, Game screen on an iPhone Duo: the four ways to play, each with a small picture of a battle" width="340"> <img src="media/1.3/game-screen-upright.jpg" alt="The page for playing upright: a picture of a battle with the enemies' HP and the party's status over it, an outline where the game's windows would be, and the switches under it" width="340"></p>

**Tap a part of the picture** to switch it on or off, or use the switches under it. An outline marks what's
off.

| Switch | What it shows | Starts as |
| --- | --- | --- |
| **Game's battle windows** | The game's own windows at the bottom of the picture. See [The game's battle windows](#the-games-battle-windows). Not in Single Screen Mode, where they're hidden while the [battle tray](#battle-tray) is up. | On |
| **Enemy names and HP** | Each enemy's name and HP bar, at the top left. See [Enemy HP](#enemy-hp). | On in Single Screen Mode. In the other ways it comes on when you switch the game's windows off. |
| **All battle long**, in Single Screen Mode, under Enemy names and HP | Keeps them up for the whole battle, not only while the battle tray is up | Off |
| **Party information** | Each member's name, HP, MP, ATB and barriers, small at the bottom right. It takes the place of the game's battle windows, so it shows when they're off. In Single Screen Mode it shows between turns, with [Minimal between turns](#battle-tray) on. | On |
| **Side tray handle**, or **Side tray button**, in Single Screen Mode | The small handle at the screen's edge, or the [round button](#side-tray) if you chose that. With it off, a swipe in from that edge still opens the [side tray](#side-tray). | On |
| **Enemy Skill notes** | The note at the start of a battle when an enemy has a skill to learn. See [Enemy Skills](#enemy-skills). | On |
| **Achievement banners** | The banner when you unlock an [achievement](#achievements). With it off you still get the achievement. | On |

The box with a move's name, at the top of the picture, is the game's own and always shows.

---

## Controls

### The touch buttons

<p align="center"><img src="media/guide/touch-buttons.jpg" alt="An iPhone 18 Pro held sideways on the world map, with the touch buttons at both sides" width="640"></p>

| Button | In the field and in menus | In battle |
| --- | --- | --- |
| **D-pad** | Moves you in eight directions, and the cursor in menus | Moves the cursor |
| **A / OK** | Confirm, talk, open chests, climb | Confirm |
| **B / Back** | Cancel and close. Hold it while moving to run. | Cancel, back one step |
| **Y / Menu** | Opens the main menu | Passes the turn to the next party member who's ready |
| **X / Switch** | The game's Switch button | The game's Switch button |
| **L1** and **R1** | The game's shoulder buttons: they page through lists and change party member in menus, and turn the view on the world map | Hold both to run away. In Single Screen Mode the [Run button](#battle-tray) does it for you. |
| **Select** | The game's Select (Assist) button: shows where you are and marks the exits | Shows or hides the help line |
| **Start** | The game's Start button | Pauses the battle |
| **Running figure** | Not shown | In Single Screen Mode, beside 📖: [runs from the battle](#battle-tray) |
| **📖** | Opens the [guide reader](#guide-reader) | The same |
| **✕** | [Quits the game](#quit-the-game) | The same |

How the touch pad feels:

- **Slide, don't lift.** Keep your thumb on the d-pad and slide to change direction. A thumb that
  drifts off the d-pad still steers.
- **Slide between buttons.** You can slide from OK to Back, Menu or Switch without lifting.
- **Use several fingers at once,** to run in a direction and press OK, for example.

> [!NOTE]
> A few pictures in this guide are from before version 0.10 and show the letters A and B the other way
> round. The words OK and Back were always in the same places.

### Button combinations

| Hold | And press | What it does |
| --- | --- | --- |
| **Select** | **L1** | Saves a [save state](#save-states) |
| **Select** | **R1** | Loads the save state |
| **Select** | **Right** or **Left** | Goes to the next or the previous of the [ten slots](#ten-slots) |
| **L1** and **R1** together | | Runs away from a battle |

They work on the touch pad and on a controller.

### Move and resize the buttons

- **Where:** Settings › Controls › **Size and layout…**

This opens the touch pad over an empty stand-in for the game.

1. **Move a button:** drag it.
2. **Resize one button:** tap it, then use the slider, from 60% to 160%.
3. **Resize everything:** tap **Whole pad**, then use the slider.
4. Tap **Done** to keep the layout, or **Cancel** to leave it as it was.

**Reset** puts the button you picked back where it was. With Whole pad picked, **Reset all** puts back
every button.

**Each way of holding the device has its own layout:** upright, sideways, a Duo's outer screen, and
each side of Side by side. Turn the device, or open or close the Duo, while the editor is up to set up
the other one.

**The side tray's round button** is here too, held sideways, if you chose it for
[Single Screen Mode](#side-tray).

**TV mode has its own layout too:** pick **With a TV** at the top of the editor to set up the pad for
[playing on a TV](#play-on-a-tv), when the device shows the status panel instead of the game.
**Without a TV** goes back to the usual layout.

<p align="center"><img src="media/guide/size-and-layout.jpg" alt="Size and layout: the touch pad over a stand-in for the game, with the A button picked and a slider to resize it" width="480"></p>

### D-pad style

- **Where:** Settings › Controls › **D-pad style**, or the row of three in **Size and layout…**
- **Starts as:** Ring

| Style | What it looks like |
| --- | --- |
| **Ring** | Four arrows in a circle |
| **Cross** | One cross with four arms, like the D-pad of a controller |
| **Four buttons** | A separate button for each direction |

Only the look changes. All three take up the same space and work the same way: slide your thumb to
change direction, and touch between two directions to go diagonally. The direction you press lights up.

In Size and layout you see the style on the pad as you pick it. There, **Done** keeps it and **Cancel**
leaves it as it was. **Reset all** puts the buttons back in place but doesn't change the style.

### Choose which buttons show

- **Where:** Settings › Controls › **Buttons shown…**
- **Starts as:** every button shown

A switch for each: D-pad, OK, Back, Menu, Switch, L1, R1, Select and Start. **Show all** brings them
all back. A hidden button still works on a game controller.

### Show or hide the whole touch pad

- **Where:** Settings › Controls › **On-screen pad**
- **Starts as:** Hide with a controller

| Choice | What it does |
| --- | --- |
| **Hide with a controller** | The touch pad goes away when a controller connects and comes back when it disconnects |
| **Always show** | Stays up with a controller too. Both work at once. |
| **Never show** | Never drawn. You need a controller, though the status panel's and the battle tray's buttons still work. |

### Game controllers

Any controller that iOS supports works, such as Xbox, PlayStation and MFi controllers.

1. Put the controller in pairing mode.
2. On the device, open the iOS **Settings app › Bluetooth** and pick it.
3. Play. It also works when you connect it in the middle of a game.

The buttons go by their **place on the controller**, not by their letter:

| In the game | Place | Xbox | PlayStation |
| --- | --- | --- | --- |
| **OK** | Right | B | ○ |
| **Back** (hold to run) | Bottom | A | ✕ |
| **Menu** | Top | Y | △ |
| **Switch** | Left | X | □ |
| **L1** and **R1** | Shoulders | LB and RB | L1 and R1 |
| **Start** | Menu button, right of the middle | Menu ☰ | Options |
| **Select** | Options button, left of the middle | View ⧉ | Create or Share |

> [!IMPORTANT]
> On an Xbox controller, **B is OK and A is Back**. The letters on the touch pad are different: there,
> A is OK. The positions are the same on both: OK on the right, Back below it.

Sticks and triggers are passed to the game as well. What changes with a controller connected:

- The touch pad hides, unless you set it to Always show.
- The [battle tray](#battle-tray) doesn't come up. [Enemy HP](#enemy-hp) can still show, with
  **All battle long** on.
- The status panel takes the whole width when the device is upright.

You can also give speed, save states and a few more a button of their own: see
[Controller hotkeys](#controller-hotkeys).

### Controller hotkeys

One button of your controller for each of these, without reaching for the screen:

| Action | What a press does |
| --- | --- |
| **Speed up** | The next speed, as the [Speed button](#the-seven-buttons) does. You can [choose the steps](#speed). |
| **Slow motion** | Half speed, then quarter speed, then off |
| **Random battles on/off** | Turns random battles off, and on again |
| **Battle+ on/off** | Turns [Battle+](#battle) on, and off again |
| **Auto battle on/off** | Turns [auto battle](#auto-battle) on, and off again |
| **Save state** | Makes a [save state](#save-states) in the slot you're on |
| **Load state** | Loads the save state in that slot |
| **Open or close the side tray** | Brings out the [side tray](#side-tray), and puts it away again |

- **Where:** Settings › Controls › **Controller hotkeys**
- **Starts as:** None, for all eight
- **Works on:** any device with a game controller. The side tray's hotkey does something only where
  there is a side tray: the device held sideways, with the game on the whole screen and Side tray on.

To set one:

1. Connect the controller.
2. Go to Controller hotkeys and tap an action.
3. Press the button to use for it. Its name now shows beside the action.

To take one away, tap the action, then **Remove**. **Remove all** clears all eight.

Good to know:

- **The game no longer gets a button you use here.** If L1 is a hotkey, it doesn't page through menus any
  more, and combinations that need it (such as [Select + L1](#button-combinations), or L1 and R1 to run
  away) don't work on the controller. The touch pad's L1 still does what it always did.
- **L3 and R3** (pressing a stick in) do nothing else in the game, so they're the best ones to start with.
  Extra buttons that iOS passes on to apps, such as paddles on the back or a Share button, are good
  choices too. A Share button used as a hotkey doesn't take a screenshot while you play.
- **Each button does one thing.** Give it to another action and the first one is left without a button.
- **Some buttons can't be hotkeys:** the D-pad, OK, Back, Start, Select and the Home button. The game or
  iOS needs them.
- **One press, one action.** Holding the button doesn't repeat it.
- **Hotkeys wait while the game is paused,** such as with the full-screen guide open, and until the game
  has started.
- The small text at the bottom left of the game shows the new speed, whether battles are on, or that the
  state was saved.

### Always run

Moving runs, without holding Back. Holding Back walks instead.

- **Where:** Settings › Controls › **Always run**
- **Starts as:** Off

### Hold OK to repeat in battles

In battle, holding OK presses it about five times a second, to get through ordinary fights without
tapping. It does nothing outside battle.

- **Where:** Settings › Controls › **Hold OK to repeat in battles**
- **Starts as:** Off

### Rumble

The device vibrates when the ground shakes in the field and when a hit lands in battle. It's the
iPhone itself that vibrates, not a controller. iPads have nothing to vibrate with.

- **Where:** Settings › Controls › **Rumble**: Off, Light or Strong
- **Starts as:** Off

---

## Status panel

A second screen for the game, with the party, the enemies, the map, your items and buttons for saving
and speed. Everything on it is live.

- **Works on:** an iPhone Duo or iPad held upright, and any device held sideways with
  [Side by side](#side-by-side) on

<p align="center"><img src="media/guide/panel-tour.gif" alt="Animation: the status panel goes from Auto to Map, then Extras; No battles and Battle+ are switched on and turn gold" width="600"></p>

### The header

| When | What it shows |
| --- | --- |
| **Outside battle** | The name of the place you're in, your play time and your gil |
| **In battle** | Each enemy's name, HP and HP bar. With more than two enemies the row scrolls by itself. |

The panel dims during cutscenes, so it doesn't distract from them.

### Panel style

How the status panel, the [battle tray](#battle-tray) and the [side tray](#side-tray) look. Everything
is in the same place and works the same way in all three styles.

- **Where:** Settings › Status panel › **Panel style**
- **Starts as:** Remastered. If you picked a style before, yours stays.

| Style | What it looks like |
| --- | --- |
| **Remastered** | The game's windows as a new version of it would have them: shaded glass in a metal frame, portraits lit in each character's colour, slanted gauges, and each command in its own colour with a large symbol |
| **Classic** | The game's own blue windows with a light border |
| **Refined** | Flat dark surfaces, larger numbers, symbols on the buttons, a coloured dot for each spell's element, and portraits on the party's cards |

The rest of this guide describes Remastered, and its pictures show it.

In Remastered:

- **Window colours:** the windows take the four corner colours you set under **Window color** in the game's
  Config menu. Bright colours are made darker, so the words on them stay easy to read.
- **The glove:** the game's pointing glove marks what the cursor is on, with a gold frame around it. The
  [Hand cursor](#hand-cursor) switch turns the glove off on the commands, lists and targets; the frame
  stays.
- **Whose turn it is:** a green card in a green frame, with light passing over it.
- **ATB:** a gold gauge along the lower edge of each party member's box. The whole frame turns gold when
  a tap gives them the turn, and red while their command waits.
- **HP lost:** the part of the gauge that was just lost stays white for a moment.
- **Limit:** a full gauge and the Limit command run through all the colours.
- **Switched on:** gold on a gold tint.
- **Elements:** each has its own symbol, on the spells and in the enemies' details. Those of magic, such as
  Fire and Ice, have their own colour too.
- **Enemies' HP and the party's over the battle:** slanted gauges on a soft dark band, with the glove at
  the enemy the cursor is on.
- **Tabs:** a symbol over each name where the panel is tall enough. On a low or narrow panel two names are
  shorter: **Enemies** for Enemy Info and **Keys** for Key Items.
- **On a narrow panel**, such as the closed iPhone Duo's with Side by side on: an enemy's name has the line
  to itself, with only the HP it has left beside its gauge, and Speed and Slow show just the number (**2×**)
  while they're on.

What the other two styles show differently:

| | Classic | Refined |
| --- | --- | --- |
| **Windows** | Always blue, with red for enemies and pink for Limits | Always dark, with a red tint for enemies and a purple one for Limits |
| **Whose turn it is** | A pulsing green glow | A solid green card, which doesn't pulse |
| **ATB** | A gold line that goes round the box | The same |
| **Command waiting** | A red outline | The same |
| **Cursor** | A gold outline with a pointing hand | The same |
| **Switched on** | A gold outline | Gold on a gold tint |
| **The seven buttons** | Emoji | Drawn symbols |
| **Change and Defend** | With arrows: **‹ Change** and **Defend ›** | With symbols, where there's room |
| **Elements** | No mark on the spells | A coloured dot on the spells |
| **Party's cards outside battle** | No portraits | With portraits |
| **Tabs** | Names only | Names only |
| **Vehicles on the world map** | Emoji | Emoji |

With Refined and Remastered there are more switches under **Panel style**, all on at first:

| Switch | What it does |
| --- | --- |
| **Rolling numbers** | HP and MP roll to their new figure when they change. They change at once with Reduce Motion on in iOS Settings. |
| **Moving light** | Remastered only. Light passes over the window of whoever's turn it is, a full Limit runs through the colours, and the glove moves. It stops with Reduce Motion or Low Power Mode on. |
| **Feel the buttons** | A light tap you can feel when you press a button on the panel or the trays. Not on an iPad, which can't do it. |

### Auto tab

Shows what's useful at the moment. Leave it here if you don't want to change tabs.

| When | What it shows |
| --- | --- |
| **In the field** | The [area map](#area-map) of where you are |
| **On the world map** | The [world map](#map-tab) |
| **In the game's menu** | A card for each party member: portrait, level, HP, MP and Limit |
| **In battle, on your turn** | The commands, lists and targets to tap. See [Battles by touch](#battles-by-touch). |
| **In battle, between turns** | The [enemies' details](#enemy-info-tab), with the party above them and [what each member is about to do](#what-each-member-is-about-to-do) |
| **Where something can be missed** | The gold [missable strip](#missable-warnings) at the top |

If another tab is open when your turn comes, the Auto tab pulses gold.

### What each member is about to do

An action you choose often has to wait for others to finish. Until it starts, the panel shows it with whom it's
for, such as "Aerith: Fire2 → Grunt A". All the party's waiting actions are side by side in one strip.

- **Whose choices:** yours and [auto battle's](#auto-battle).
- **Where:** on the Auto and Enemy Info tabs, at the top of the window with the enemies' details. During
  somebody's turn it's at the top of the commands, where the panel is tall enough. In Single Screen Mode, on the
  [battle tray](#battle-tray).
- An action that starts at once still shows for 2 seconds.
- Tifa's and Cait Sith's Limits show only as Limit: their reels decide the rest.

### Enemy Info tab

Everything the game's Sense would tell you and more, without using Sense. Each kind of enemy is listed
once, with how many there are.

| Line | What it tells you |
| --- | --- |
| **LV**, beside the name | Its level |
| **HP** and **MP** | What each enemy has left, a line each. Enemies of the same kind get letters, such as A and B, the same as in [Enemy HP](#enemy-hp). |
| **Weak** | Elements that do extra damage, or None |
| **Absorbs** | Elements that heal it |
| **Void** | Elements that do nothing |
| **Halves** | Elements that do half damage |
| **Steal** | What you can steal from it |
| **Drops** | What it can leave behind |
| **Morph** | The item you get by finishing it with Morph |
| **Immune** | Statuses that don't work on it |
| **Status** | Statuses it has now |

Each element has its own symbol. **Steal** and **Drops** say Nothing when there's nothing to get; the lines
after Weak are otherwise left out when there's nothing to say. Outside battle the tab only explains what
it's for.

<p align="center"><img src="media/guide/enemy-info.jpg" alt="The Enemy Info tab on an iPhone Duo: the Custom Sweepers' level, weakness to Lightning, what to steal, drops, morph and immunities" width="300"></p>

### Materia tab

One party member at a time, with the materia in their weapon's and armor's slots, drawn as in the
game's menu. Slots that are linked are joined by a bar.

<p align="center"><img src="media/guide/materia-tab.jpg" alt="The Materia tab in Side by side: Cloud's Hardedge with All linked to Restore, his Mythril Armlet, and the details of All" width="600"></p>

- **Tap a face** at the top to see another member.
- **Tap a materia** to see what it is. The one you chose has a gold ring, and its link turns gold when
  there's a materia at the other end.

| In the details | What it tells you |
| --- | --- |
| **Stars** | Its level: two stars out of four is level 2 of 4 |
| **Linked with** | The materia in the slot joined to this one's |
| **To next level** | The AP it still needs, with a bar for how far it has come. **MASTER** when it's at its last level. |
| **Spells** | What a Magic materia teaches. Those not learned yet are grey. |
| **Description** | The game's own words, for the other kinds |

The orbs have the game's colours: **green** Magic, **red** Summon, **yellow** Command, **blue** Support,
**purple** Independent.

Below is a list of everything that member has equipped. Tap a line to see its details. It's for looking
only: move materia in the game's menu.

The slots need a game built by this version of the app or a newer one. With an older build, the tab is
a plain list with stars and AP until you [rebuild the game](#build-again-after-an-update).

### Items tab

Your whole inventory in the game's own order, in two columns, with how many you have of each. It's for
looking only: use items in the game's menu, or in battle with the Item command.

### Key Items tab

The key items you've found, in the game's own order.

### Map tab

In a town, building or dungeon, and in the menu you open there, the tab shows the
[area map](#area-map). Everywhere else it shows the world map.

The world map has a marker for the party and one for each vehicle the game has put on it: Buggy,
Tiny Bronco, Highwind, Submarine and a chocobo. Ultimate Weapon is marked too while it's out there. Each
has its own symbol and colour, and a key in the map's bottom left corner says which is which. On a small
panel the key shows the vehicles' symbols without their names.

**Close-up:** the world map starts as a close-up about seven map squares wide that follows the
party. A gold cone shows the way you last moved. Tap the map to see the whole world, and tap again
for the close-up. FF7Recomp remembers which one you chose.

**Towns and other places:** every place you can visit has a mark. It gets its name once you have been
there: from how far the story is, from what your save remembers, and from the places you walk into while
FF7Recomp is running. On a small panel a name shows only where there is room for it.

| Mark | What it is |
| --- | --- |
| **Orange dot** | A town |
| **Cream dot** | Another place, such as a mine, a mountain or a temple |
| **Light blue dot** | A cave or a house off the road |
| **Turquoise dot** | A wreck on the sea floor |
| **Yellow ▼** | Where the story goes next. In the close-up, when that place is further away, a yellow arrow at the edge points to it. |

**Story markers.** The yellow markers here and on the [area map](#area-map) hint at where the story goes.
To find your own way, turn them off.

- **Where:** Settings › Status panel › **Story markers**
- **Starts as:** On

**Under water:** in the submarine the map shows the sea floor, lighter where it is shallow, with the land
around it dark. The first dive takes a moment while it's drawn.

Away from the world map, your marker reads **You (last visit)**: the place you last stood on it.

#### Area map

A map of the place you're in, drawn when you enter it from the game's own data for that place.

| On the map | What it is |
| --- | --- |
| **Blue floor, white lines** | Where you can walk, and the walls |
| **Red dot with a white arrow** | You. The gold cone is the way you face, and gold dots show the path you just walked. |
| **Grey dots** | The other people here |
| **Gold bars** | Exits, each labelled with where it leads |
| **Chest, green orb, gold coin** | An item, a materia or gil you can pick up here |
| **Crystal** | A save point |
| **Gold ladder with an arrow** | A ladder, and whether it goes up or down from here |
| **Small yellow ▲ or ▼ on an exit** | The exit is a level above or below you |
| **Large yellow ▼** | A scene of the story waits here. It goes away once the scene has played. You can [turn these off](#map-tab). |

The place's name shows big as you arrive, then moves to the corner. Moving to a new place eases
the map over to it.

**Levels.** Some places have floors on top of each other, such as a walkway with a ring one
ladder up. Seen from above they would lie side by side, so the map draws the floor you're on as
usual and the floors above and below it faint, with their items, save points and story markers faint too.
When you climb a ladder, the map follows you to the new level. Places with one level look the
same as before.

<p align="center"><img src="media/guide/map-tab.jpg" alt="The Map tab on an iPhone Duo: the close-up around Midgar, with the party's marker and the yellow story marker" width="300"></p>

### Extras tab

- **Countdown:** the time left, while the game runs a timer.
- **Five switches:** Speed, Slow, No battles and Battle+, the same as
  [the buttons](#the-seven-buttons) but larger and with their state written out, and
  [Auto battle](#auto-battle), which has no button in the row.
- **Stances:** Attack only, Aggressive, Balanced, Defensive and Auto, for how
  [auto battle](#auto-battle) fights: the whole party, or one character.
- **Counters:** battles fought, escapes, enemies defeated, chocobo races won and key items.
- **[Date points](#date-points).**
- **[Enemy Skills](#enemy-skills):** how many you've learned; tap for all 24 and where to learn them.

<p align="center"><img src="media/guide/extras-tab.jpg" alt="The Extras tab on an iPhone Duo: the five switches and the first counters" width="300"></p>

### The seven buttons

A row below the panel. In Single Screen Mode, the same row is at the bottom of the
[side tray](#side-tray). Each has a symbol over its name. A button that's switched on turns **gold**, lit from
below with a gold line under it.

| Button | Its symbol | What it does |
| --- | --- | --- |
| **Menu** | Three lines, or two arrows in battle | Opens the game's main menu. In battle it reads **Switch** and passes the turn to the next party member who's ready. |
| **Save** | An arrow into a box | Makes a [save state](#save-states) in the slot you're on |
| **Load** | A folder | Loads the save state in that slot |
| **Speed** | Two arrowheads | Goes to the next speed: 1×, 2×, 3×, then back to 1×. You can [choose the steps](#speed). |
| **Slow** | A tortoise | Half speed, then quarter speed, then off. Helps with minigames that need quick presses. |
| **No battles** | A shield with a line through it | Turns random battles off, and on again. Story battles still happen. |
| **Battle+** | A cross | Keeps the party's HP and MP full in battle, revives anyone who falls and fills the Limit gauge |

Speed and Slow are the same control: choosing one ends the other. While one is on, its button shows how
fast, such as **Speed 2×** or **Slow ½×**.

### Missable warnings

Some items can only be had while the story is in a certain place. While you're in such a place, a gold
strip says **Can be missed here**, with how many things.

- **Where:** Settings › Status panel › **Missable warnings**
- **Starts as:** On

How to use it:

- **Tap the strip** for the list: what it is and roughly where. Tap again to close it.
- The list **opens by itself** the first time you reach each place.
- The strip goes away during battles, and once the story has moved on.

Where it shows:

| How you play | Where to look |
| --- | --- |
| **With the status panel** | At the top of the Auto tab |
| **Single Screen Mode** | The Auto tab of the [side tray](#side-tray). Its handle glows light yellow while there's something to see. |

It covers 12 parts of the story. It only names places you've already reached, and never says why
something will be gone. It goes by how far the story is, so it doesn't know what you've already picked
up. A few things are left out on purpose, because naming them would give the story away.

<p align="center"><img src="media/guide/missables.jpg" alt="The gold Can be missed here: 3 strip opened on Shinra Bldg. 67F, with the list under it" width="300"></p>

### Date points

The game counts how Cloud treats Aerith, Tifa, Yuffie and Barret. The highest number decides who comes
along on the date at the Gold Saucer. The Extras tab shows all four, with a heart on whoever leads.

### Enemy Skills

The Enemy Skill materia learns a skill when an enemy uses it on whoever holds the materia. The panel
tells you when an enemy in the battle has one your materia doesn't know yet, and keeps a list of all 24.

- **Where:** Settings › Status panel › **Enemy Skill alerts**
- **Starts as:** On

In battle:

- A **green sparkle** shows next to the enemy's name at the top of the panel.
- Its details (Auto tab between turns, and the Enemy Info tab) have an **E.Skill** line with the skill's
  name. **(Manipulate)** after it means the enemy only uses it while you control it with Manipulate.
- When the battle starts, a note over the game says **Enemy Skill to learn**, with the skill and the
  enemy. It shows once per skill per battle.
- If no one in the party has an Enemy Skill materia, the details say so.
- The sparkle and the note only show while someone in the party has an Enemy Skill materia equipped.

The panel reads what the enemy *can* use. Some enemies only use a skill now and then, or only in certain
conditions, and it has to hit the materia's holder to be learned. With more than one Enemy Skill
materia, a skill counts as new while any of the party's still lacks it.

On the **Extras tab**, **Enemy Skills** shows how many you have (out of 24). Tap it for the full list:

- A tick for each skill learned, and on which materia when you have more than one.
- For the rest: which enemies use it and where, whether it needs **Manipulate**, and a gold note for the
  two you can lose for good (**Trine** and **Pandora's Box**).
- The skill names come from the game, so a mod that renames them shows its names.

### The game's battle windows

The status panel has the commands and the party's numbers, so the game's own battle windows can stay off
the picture. You see the whole battle then, with a small status over it.

- **Where:** Settings › **Game screen** › the way you play › **Game's battle windows**
- **Starts as:** On
- **Works on:** any way of holding the device that shows the status panel, and [on a TV](#play-on-a-tv)

With the windows off, these show over the picture. Each has
[a switch of its own](#what-shows-over-the-game):

| Where | What it shows |
| --- | --- |
| **Top left**, under the box with a move's name | Each enemy's name and HP bar. The one you're aiming at turns gold. |
| **Bottom right** | Each party member's name, HP, MP and ATB |
| **Under a member's ATB** | What's left of **Barrier** (a full shield, red) and **MBarrier** (a half shield, orange), only while they last |

[Side by side](#side-by-side) on a small screen, such as an iPhone's or the closed iPhone Duo's, the
picture is too small for that: the party's status sits **under the picture** instead, in a row, so it
doesn't cover your party. If you've moved the pad's buttons there and leave no room, it stays over the
picture.

Switched off, the game's windows still come back when the panel isn't showing the same things, in place of
the party's small status:

| When | The game's windows |
| --- | --- |
| **Auto tab** | Hidden for the whole battle |
| **Enemy Info tab** | Hidden between turns, back while someone is choosing |
| **Any other tab, or the guide open in the panel** | Shown |
| **[Slot reels](#what-still-needs-the-buttons)** and other windows the panel can't show | Shown until they close |

For the game on the whole screen, the battle tray has a setting of its own:
[Minimal between turns](#battle-tray).

### When the panel is empty

The panel fills in once a game is running. On the title screen, the tabs say what they'll show.

---

## Single Screen Mode

The game on the whole screen: the device held sideways with Side by side off. Three tools lie over the
game in place of the status panel: the battle tray, Enemy HP and the side tray.

- **Where:** Settings › **Single Screen Mode**. This page is hidden while Side by side is on. **What shows
  over the game** there opens the switches for [each thing over the picture](#what-shows-over-the-game).
- **Works on:** every iPhone and iPad, held sideways

### Battle tray

A low panel along the bottom that stays up for the whole battle, with everything you need to fight
by tapping.

- **Where:** Settings › Single Screen Mode › **Battle tray**
- **Starts as:** On

| In the tray | What it does |
| --- | --- |
| **The party**, on the left | Portrait, name, HP, MP and Limit gauge of each member, with the ATB as a gold gauge along the lower edge. The frame shows where each one is: **green** for whose turn it is, **gold** with two small arrows by the name when you can give them the turn, **red** with an hourglass once a command is chosen and waiting. Barrier (red) and MBarrier (orange) show as thin bars under the Limit gauge while they last. Tap one with a gold frame to give them the turn. |
| **Back** | Goes back one step |
| **Switch** | Passes the turn to the next party member who's ready |
| **Party** / **Enemies**, in Switch's place while you pick a target | Changes which side is listed |
| **Commands, lists and targets**, on the right | Tap to choose. See [Battles by touch](#battles-by-touch). |

How it behaves:

- It comes up when the battle starts and stays up until it ends, so it doesn't rise and drop between
  turns. While nobody is choosing, the right side shows what you know about the enemies.
- It takes the place of the game's own battle windows, which are hidden while it's up and come back when you
  put it away. It never covers the fighters.
- The touch pad steps aside while it's up. **Start**, which pauses the battle, stays, and so do 📖 and ✕. If you
  hid Start in [Buttons shown](#choose-which-buttons-show), it stays hidden.
- **To run from the battle,** tap the round button with the running figure, beside 📖 at the top. It turns
  yellow and the party keeps trying to get away, as if you held L1 and R1, until the battle ends. Tap it
  again to stop; opening the [side tray](#side-tray) stops it too. [Auto battle](#auto-battle) waits meanwhile.
  Some battles, such as bosses, can't be run from. The button shows in every battle in Single Screen Mode, with
  the tray off too.
- **The game's box with a move's name stays clear.** While the touch pad is away, a button at the top that would
  cover it moves aside: Start to the right or below it, 📖 and the running figure under ✕.
- It makes way by itself for [slot reels](#what-still-needs-the-buttons), which you stop with a tap anywhere on
  the screen, and for any other window it can't show, where the touch pad comes back. It returns once that
  window closes.
- **To put it away for this turn,** tap or swipe down the small bar at its top. A small tab with an arrow
  stays at the bottom of the screen: tap it or swipe it up to bring the tray back. Otherwise it's back on
  the next turn. With [auto battle](#auto-battle) on it stays away until you bring it back, the battle
  ends, or the next turn after you switch auto battle off.
- It shows what each member [is about to do](#what-each-member-is-about-to-do) and for whom, "Cloud: Cure2 →
  Tifa", until the action starts: over the commands, or just above the tray on a low screen.
- It doesn't come up while a controller is connected.

**Minimal between turns**, set in under it, shows the tray only on a turn. It starts as Off. With it on:

- The tray drops once an action is chosen and nobody else is ready, and rises on the next turn.
- In between you see the whole battle: the game's own windows are hidden, and each party member's name,
  HP, MP and ATB are drawn small in the bottom right corner, with Barrier and MBarrier while they last.
  [Enemy HP](#enemy-hp) stays in the top left if it's on. Party information in
  [Settings › Game screen](#what-shows-over-the-game) switches the party's part off.
- **For the touch pad between turns,** tap the small bar at the bottom of the
  screen. The game's windows come back with it, until the next turn, or until you tap
  the tab with the arrow there.
- With [auto battle](#auto-battle) on, the tray stays up the whole battle all the same, so you can see
  what's being chosen.
- The enemies' details aren't shown between turns. The [side tray](#side-tray) has them.

<p align="center"><img src="media/guide/battle-tray.gif" alt="Animation on an iPhone Duo held sideways: in the battle tray Tifa picks Magic, then Bolt, both Custom Sweepers show Weak ×2, and OK casts it" width="520"></p>

### Enemy HP

Each enemy's name and HP bar, at the top left of the battle, under the box with a move's name. Enemies of the same kind get
letters, such as Grunt A and Grunt B, and the one you're aiming at turns gold.

- **Where:** Settings › **Game screen** › Single Screen Mode › **Enemy names and HP**
- **Starts as:** On. It shows while the battle tray is up.

**All battle long**, set in under it, keeps it up for the whole battle: between turns, with the tray put
away, with a controller and with the battle tray switched off. It starts as Off.

The status panel has the enemies at its top. To have them over the picture as well, switch on **Enemy names
and HP** for [that way to play](#what-shows-over-the-game).

<p align="center"><img src="media/guide/enemy-hp.jpg" alt="Enemy HP at the top left of a battle on an iPhone Duo, with the targeted Custom Sweeper in gold, the glove beside it, and the battle tray below" width="520"></p>

### Side tray

A tray over one side of the game, with what the status panel would show. Up to version 0.12 it was
called the side drawer.

- **Where:** Settings › Single Screen Mode › **Side tray**
- **Starts as:** On

**On the right side**, set in under it, moves the tray and its handle from the left edge to the right
one. It starts as Off.

**Open with**, under it, chooses what opens the tray besides the swipe:

| Choice | What it is |
| --- | --- |
| **Handle** | The small handle at the edge. This is how it starts. |
| **Round button** | A round button that you can put anywhere on the screen |

With the round button, **Place the button…** opens [Size and layout](#move-and-resize-the-buttons): drag the
button where you want it, and tap it to change its size. Each screen keeps its own place for it. In play it
moves aside by itself when it would cover ✕, 📖, Run, Start or the battle tray. If you move the tray to the
other side, the button is mirrored to that side too. Place the button… needs Side by side off.

| To | Do this |
| --- | --- |
| **Open it** | Swipe in from the screen's edge, or tap or pull the small handle halfway down it, or tap the round button |
| **Close it** | Swipe it back, tap or push its handle, tap its arrow (**‹** or **›**), or tap the game beside it |

A controller button can do both: see [Controller hotkeys](#controller-hotkeys).

What's in it:

| When | What you see |
| --- | --- |
| **In battle** | Each enemy's HP and MP in numbers, and the [enemies' details](#enemy-info-tab): weaknesses, what to steal, drops, morph and immunities. The [Auto battle](#auto-battle) switch is at the top, with its stance beside it while it is on. |
| **Outside battle, Auto** | [What can be missed here](#missable-warnings), and the map: the [area map](#area-map) in the field, the world map on the world map |
| **Outside battle, Extras** | The same as the panel's [Extras tab](#extras-tab) |
| **Always, at the bottom** | [The seven buttons](#the-seven-buttons). This is where Save, Load and Speed are in Single Screen Mode. |

With more than one enemy of a kind, each has its own line of HP and MP, with the same letter (A, B and so on) as in
[Enemy HP](#enemy-hp). You don't need Sense.

While the tray is open it comes first: the on-screen pad hides until you close it, and a tap on the game
beside it closes it rather than pressing anything. The game itself goes on.

<p align="center">
  <img src="media/guide/side-tray-battle.jpg" alt="The side tray in battle on an iPhone Duo: what Custom Sweeper is weak to and what it carries" width="400">
  <img src="media/guide/side-tray-missables.jpg" alt="The side tray outside battle: Can be missed here: 3, and the list" width="330">
</p>

The handle or the round button glows light yellow while something can be missed where you are. You can
[switch it off](#what-shows-over-the-game): the swipe still opens the tray, but you won't see the glow.

<p align="center"><img src="media/guide/side-tray-handle.jpg" alt="The side tray's handle on the left edge glowing light yellow" width="300"></p>

---

## Battles by touch

You can play whole battles by tapping. It works the same on the status panel's **Auto** tab and in the
[battle tray](#battle-tray).

### Choose an action

1. Wait until it's someone's turn: their card turns green.
2. Tap a **command**, such as Attack, Magic, Summon, Item, E.Skill or Steal.
3. If a **list** opens, scroll it and tap the spell, summon, skill, item or Limit. It shows the MP cost
   or how many you have.
4. Tap the **target**.

| Button | What it does |
| --- | --- |
| **Back** | Goes back one step: from the target to the list, from the list to the commands |
| **Change**, on the left | Moves this party member to the front or back row |
| **Defend**, on the right | Defends until their next turn |
| **OK**, at the targets | Uses the action on everyone the game is aiming at |

The touch pad and a controller keep working at the same time. The **gold frame** with the glove beside it
is the game's own cursor, so you can mix tapping and buttons freely.

### Pick a target

- **The likely side is large.** For Attack or Fire, the enemies get the big buttons; for Cure or a
  Potion, the party does. The other side is smaller but still there, to heal an undead enemy, for
  example.
- **Colours:** enemies are red, the party is blue.
- **Letters:** enemies of the same kind are marked A, B, C and so on, the same as in [Enemy HP](#enemy-hp).
- **In the battle tray:** one side is listed at a time, starting with the one your action is meant for.
  Tap **Party** to see the party instead, and **Enemies** to go back. Each enemy's button has its full
  name, the HP it has left and what your spell will do to it. Four or more enemies go in two columns.
  **OK** is the large green button at the right.
- **Spells that hit a whole side:** tap **OK** for everyone, or tap one target for just that one.

<p align="center"><img src="media/guide/pick-a-target.jpg" alt="Choosing a target on an iPhone Duo: large red buttons for the two enemies, small blue ones for the party, and a green OK" width="460"></p>

### Change whose turn it is

When more than one party member is ready, tap the card of the one you want. **Switch** goes to the next
one who's ready.

### What the colours mean

| You see | It means |
| --- | --- |
| **Green card**, with a yellow ▼ by the name | It's their turn |
| **Gold gauge along a card's lower edge** | Their ATB filling up |
| **Gold frame round a card** | Their ATB is full; tap the card to give them the turn |
| **Red frame round a card** | Their command is chosen and waiting to happen. Most cards show an hourglass too. |
| **NEXT** | Who's likely to be ready next |
| **Yellow HP or MP** | Half or less is left |
| **Red HP or MP** | A fifth or less is left |
| **Pink bar** | The Limit gauge filling up |
| **Rainbow Limit gauge**, and a rainbow edge on the portrait | The Limit is ready. The Limit command, in the same colours, takes Attack's place. |
| **Gold frame on a command, list or target**, with the glove | Where the game's cursor is |

<p align="center"><img src="media/guide/turn-card.jpg" alt="Tifa's green card on her turn, with her portrait, HP, MP and a full Limit gauge; Cloud and Aerith beside it in gold frames, ready, with NEXT on Cloud" width="520"></p>

### Weakness badges

When you aim something that has an element, such as Fire, each enemy's button says what it will do:

| Badge | What happens |
| --- | --- |
| **Weak ×2** | Double damage |
| **Half** | Half damage |
| **Immune** | No damage |
| **Absorbs** | Heals the enemy |
| **Can't reach** | The enemy is too far away for this attack: the turn would be lost |

**Can't reach** also shows for Attack, Steal and Limits. You can still choose that enemy.

No badge means normal damage. They show without having used Sense.

<p align="center"><img src="media/guide/weakness-badges.gif" alt="Animation on an iPhone Duo: Tifa picks Magic and Bolt, and both Custom Sweepers show Weak ×2 in gold" width="300"></p>

### Hand cursor

The game's pointing glove, drawn beside the gold frame on the commands, lists and targets.

- **Where:** Settings › Status panel › **Hand cursor in battle commands**
- **Starts as:** On. With it off, the gold frame stays, and so does the glove in [Enemy HP](#enemy-hp).

### What still needs the buttons

A few windows aren't drawn as touch buttons, such as the slot reels of Tifa's and Cait Sith's Limits.

| How you play | What happens |
| --- | --- |
| **With the status panel** | The panel says **Choose this one with the pad**. The reels are in the game's picture. |
| **In Single Screen Mode** | The battle tray goes down, so you can see the reels, and the whole screen is one big OK button: **tap anywhere**. The tray returns once the reels are done. |

Press **OK**, or tap in Single Screen Mode, to stop each reel, then once more to go on.

In Single Screen Mode, a tap counts from the moment your finger touches the screen. Only the Dynamic Island
doesn't count: iOS keeps those taps for itself. The touch pad and the
[side tray](#side-tray)'s handle or button are away until the reels are done; ✕, 📖, the Run button and Start keep
their own jobs. [Auto battle](#auto-battle) stops the reels of a Limit it chose; those of one you chose yourself are yours to
stop. With a controller connected, use its OK button.

---

## Saving

### Game saves and save states

| | Game saves | Save states |
| --- | --- | --- |
| **What it is** | The game's own saves: ten files, Save 1 to Save 10, of 15 saves each | A snapshot of the exact moment |
| **Where you can save** | At save points and on the world map, in the main menu. Everywhere with [Save anywhere](#save-anywhere). | Almost anywhere, also in battle |
| **How many** | 150 | 10 |
| **Syncs with Steam Cloud** | Yes, if you turn it on | No, they stay on this device |
| **Works with the PC game** | Yes | No |
| **After an update or other settings** | Keeps working | May stop loading |
| **Best for** | Your real progress | A quick stop, or right before something difficult |

> [!IMPORTANT]
> Keep making normal game saves. A save state can stop loading after an update, or after you change
> Picture or Frame rate.

### Save states

| To | With the buttons | With the touch pad or a controller |
| --- | --- | --- |
| **Save** | **Save** on the status panel, or at the bottom of the side tray | **Select + L1** |
| **Load** | **Load** in the same places | **Select + R1** |

On a controller, you can also [give each a button of its own](#controller-hotkeys).

A short message says what happened.

#### Ten slots

**Select + Right** goes to the next slot and **Select + Left** to the previous one. Small text at the
bottom left of the game shows the slot's number, the place, the play time and when it was saved, or
that it's empty. From then on, Save and Load use that slot, also after you restart the app. Saving
replaces what was in the slot.

#### Pick up where you left off

iOS can close FF7Recomp while it's in the background, for example when another app needs the memory.
Without this, everything since your last save point would be lost.

- **Where:** Settings › Saves › **Pick up where you left off** (on unless you turn it off)
- **When it saves:** each time FF7Recomp leaves the screen: going Home, opening the app switcher,
  locking the device, or pulling down Control Center. It saves in its own slot, not one of the ten,
  and shows no message. It doesn't save on the title screen or while a movie is playing.
- **Next time you open FF7Recomp:** if that save is there, [the main page](#the-main-page) says
  **Where you left off**, with your party, the place, the play time and how long ago it was.

| Button | What happens |
| --- | --- |
| **Continue** | The game starts and goes straight back to where you were |
| **Start at the title screen** | It asks first. The game then starts as usual, and that save is deleted. Your saves in the game stay. |

Quitting with **✕ › Quit** deletes it too, because you chose to stop. If the app closes
unexpectedly, the save from the last time it left the screen is still offered.

#### When a state can't be saved or loaded

| Message or situation | What to do |
| --- | --- |
| **A movie is playing**, or **the game is between scenes** | Wait a moment and save again |
| **The title screen is up** | Start or continue any game first, then load the state |
| **Saved with other graphics settings** | Set Picture and Frame rate back to what they were when you saved, then load it |
| **From an older version**, or **made by another version of FF7Recomp** | It can't be loaded in this version. Use a game save, then save the state again. States made from version 1.1 on usually keep working after updates. |
| **Empty slot** | Go to the right slot with Select + Left or Right |

### Save anywhere

Opens Save in the game's main menu everywhere, not only at save points. What gets saved is the same as
always.

- **Where:** Settings › Game boosters › **Save anywhere**
- **Starts as:** Off

### Steam Cloud saves

Keeps your game saves the same on your devices and, if you like, in the PC game, through Steam Cloud.

- **Where:** Settings › **Saves**
- **Starts as:** Off
- **Needs:** a [Steam sign-in](#steam-achievements) and the current FINAL FANTASY VII on Steam, the 2026
  re-release

#### Turn it on

1. Sign in to Steam in Settings › **Achievements**. [Steam achievements](#steam-achievements) has the
   steps.
2. Go to Settings › **Saves**.
3. Pick who to **Share with**:

   | Choice | What it does |
   | --- | --- |
   | **The PC game too** | Uses the same saves as FINAL FANTASY VII on Steam. The PC game picks them up the next time it starts. |
   | **FF7Recomp devices only** | Keeps them in a folder of their own in Steam Cloud, shared with FF7Recomp for Android. The PC game's saves are left alone. |

4. Turn on **Sync my saves with Steam Cloud**.

#### When it syncs

When FF7Recomp opens, before you play, when you leave the app and when you quit. **Sync now** does it
at once, and the line below it shows the last sync. While you play, saves are only sent, never
replaced.

#### If both sides changed

The newer save wins. The one it replaces is copied first to Files › FF7Recomp › Saves › **Steam Cloud
backups**, and FF7Recomp tells you which saves it was. To bring one back, copy it to the `Saves` folder
under its old name, such as `save00.ff7`.

---

## Game boosters

Shortcuts that change how the game plays: speed, random battles, stronger parties and bigger rewards.
All are off until you choose them.

### Two ways to use them

| | Where | What you can do |
| --- | --- | --- |
| **While you play** | [The seven buttons](#the-seven-buttons), or the Extras tab | Speed, Slow, No battles, Battle+, and Auto battle on the Extras tab |
| **Every time the game starts** | Settings › **Game boosters** | The same except Slow and Auto battle, plus auto battle's stance, EXP, AP, Gil and Save anywhere |

What you set in Settings is how each game **starts**. You can still switch it while you play. With a
controller, [a button of your choice](#controller-hotkeys) can do it too.

### Speed

- **Where:** Settings › Game boosters › **Speed**

| Setting | What it does | Starts as |
| --- | --- | --- |
| **Speed button** | What each tap on Speed goes through: 1×, 2×, 3×; or 1×, 1.5×, 2×, 3×; or 1.5×, 2× or 3× on and off | 1×, 2×, 3× |
| **Start at** | The speed the game starts at: 1×, 1.5×, 2× or 3× | 1× |
| **Draw fewer frames when sped up** | Draws only as many frames as at normal speed, so the device can keep up | On |

Movies always play at normal speed.

### No random battles

No more random encounters. Battles that belong to the story still happen.

- **Where:** Settings › Game boosters › **No random battles**, or the **No battles** button while you
  play
- **Starts as:** Off

> [!TIP]
> Without battles you don't gain levels, gil or AP. Turn them on again before a boss, or use the
> multipliers below.

### Battle+

In battle, keeps the whole party's HP and MP full, revives anyone who falls and fills the Limit gauge.

- **Where:** Settings › Game boosters › **Battle+**, or the **Battle+** button while you play
- **Starts as:** Off

### Auto battle

The party fights by itself. How it fights is its **stance**:

| Stance | On each turn, the first of these that applies |
|---|---|
| **Attack only** | A ready Limit, or Attack. No items, and no magic unless an attack can't reach or hurt anyone. |
| **Aggressive** | A ready Limit, then whichever does more damage: the best attack spell or Attack. Weaknesses and spells that hit everyone count, and when the two are about even it attacks and saves the MP. No healing. |
| **Balanced** | Revive someone, heal anyone under half their HP, cure bad statuses, then a ready Limit or Attack. |
| **Defensive** | Revive someone, heal anyone under 70% of their HP, cure bad statuses, keep up Barrier, MBarrier and Regen, then a ready Limit or Attack. It never spends two turns in a row on Barrier or Regen, so it still attacks, and it casts none when the enemies are about to fall. |
| **Auto** | One of the four above, picked for each character at each of their turns. |

- **Where:** the **Auto battle** switch on the [Extras tab](#extras-tab) while you play. In Single Screen
  Mode, open the [side tray](#side-tray): it's on Extras outside battle, and at the top during one. You can
  also give it [a controller button](#controller-hotkeys).
- **Its stance:** the keys under that switch. During a battle in Single Screen Mode, the key beside the
  switch at the top of the side tray. Before you play: Settings › Game boosters › **Auto battle**. The app
  remembers the stance you chose last.
- **A stance for one character:** tap their name above the keys, then a stance. **Same as party** takes it
  back. It's also in the side tray's stance key, and in Settings › Game boosters.
- **Item Use:** when auto battle may use them, **Never**, **Bosses and mini-bosses** or **Any fight**. Under the
  stances on the Extras tab, or in Settings › Game boosters.
- **Always keep:** how many of each item it never touches, from none to 99. With 3, it stops when 3 Potions are left,
  3 Phoenix Downs and so on. On the Extras tab, hold **−** or **+** to change it faster.
- **Starts as:** Off, every time the game starts. The stance starts as Attack only, for everyone, Item Use as
  Bosses and mini-bosses and Always keep as 3.

How **Auto** picks:

| What is happening | Who | Stance |
|---|---|---|
| Someone has fallen, is badly hurt or has a dangerous status | The best healer who can act | Balanced |
| It's a boss or a mini-boss, the party is losing a lot of HP, or the fight will be long | The best healer, or whoever can cast Barrier | Defensive |
| Nobody needs help | Anyone with good attack magic and enough MP | Aggressive |
| The fight is easy, or MP is low | Everyone else | Attack only (casters stay on Aggressive) |

- It goes by the materia each character has, not by who they are, and only one of them heals at a time. A
  second one helps when that isn't enough, or when the first can't.
- A long or an easy fight is judged by the HP the party is losing and how long the enemies will last.
- **Bosses** are recognized by the game's own battle data, so it works for a mod's bosses too, as long as the mod
  sets them up the way the game does. Against one, barriers go up from the first turn and attack magic is used more
  freely. In ordinary fights Auto saves MP.
- **Mini-bosses** count as bosses, too: enemies immune to Death that have at least 100 HP for each of their
  levels. Midgar Zolom, Dragon, Blue Dragon, Dark Dragon, Behemoth, Serpent, Iron Man, Sea Worm and Tonberry are
  some of them. In the Battle Square no enemy counts as a mini-boss.
- Characters with a stance of their own keep it, and Auto works around them.
- To see what it picked for someone, tap their name above the stance keys. In Single Screen Mode the line over the
  battle tray's menus tells it too, such as "Aerith: Balanced", while no action is waiting.

Good to know:

- **You always come first.** Press a game button, move the left stick or tap a battle command, and auto
  battle waits until you've done nothing for 3 seconds. The panel's tabs and switches don't make it wait.
  It leaves a list you opened alone, and a manipulated enemy's turn is yours. Switch it on with a list already open,
  and it takes over after those 3 seconds.
  Step in while it's choosing a spell or an item and that turn is yours too: it only goes on by itself if
  you leave the list open for 10 seconds.
- **Attack** is the first command, or what a materia put in its place, such as Slash-All.
- **Limits:** of the ones learned at that Limit level, auto battle uses the one that does the most right now.
  A healing one, such as Healing Wind, is for when the party is hurt. One that kills at once isn't used on enemies
  immune to it. A ready Limit takes Attack's place in the menu, so it's kept only when there is a spell to cast
  instead: a healing Limit while nobody is hurt, or a strong one when the enemies are nearly down. Against a boss
  you can't run from, and in Balanced and Defensive, one that does damage never waits. In Attack only, a ready Limit is always
  used, unless there is no enemy it can reach or hurt.
- **Casters:** a character who is clearly better at magic than with a weapon casts their best attack spell where another
  would attack. It goes by their Magic against their Strength, materia and accessories included, so it's Aerith, and
  anyone you equip as a mage. They attack when they can't cast: no MP, silenced, no attack spells, or enemies that take
  nothing from the ones they have. In Balanced and Defensive, and when they are the healer on Auto, they keep enough MP
  for one heal. They attack instead of spending it, or use a ready Limit, unless the spell ends the fight or their
  attack is no use. In Attack only they attack like everyone else.
- **Enemies out of reach:** some enemies, such as flying ones and Bottomswell, are too far away for swords,
  fists and other close-range weapons, and the turn would be lost. Auto battle attacks an enemy in reach
  instead. If there's none, the character casts an attack spell, in every stance, even when low on MP.
  With no spell they can pay for, they Defend. A Limit that can't reach is kept for later. Guns and the Long
  Range materia reach everyone.
- A stance uses only the spells and Enemy Skills **the character's own materia gives them**: Restore and Revive
  to heal, Barrier for Barrier, MBarrier and Wall, and White Wind or Big Guard with Enemy Skill. Without any
  that fit, the character uses an item, if the **Item Use** setting allows it, or attacks.
- **Items:** magic comes first. An item is used when the character has no spell for it, or can't cast it.

  | Item | When |
  |---|---|
  | **Potion**, **Hi-Potion** | Someone is under half their HP. The smaller one, if it heals about as much. Not when the character's turn is sure to end the fight. |
  | **Phoenix Down** | Someone has fallen |
  | **Antidote**, **Soft**, **Echo Screen** and the like | The status they cure. A **Remedy** only for the serious ones. |
  | **Ether** | The character's own MP is low and the stance needs it. Not when their turn is sure to end the fight. |

  Balanced and Defensive use all of these, and so does Auto when it picks one of them. Aggressive only drinks Ethers, and
  Attack only uses nothing. **X-Potions, Turbo Ethers, Elixirs and Megalixirs are never used**, whatever you set. A
  character with W-Item instead of Item uses none.
- **Whom they attack:** the enemy closest to falling. If someone's waiting action will already defeat an enemy,
  the next character picks another. A strong spell isn't spent on an enemy that is nearly down: a cheaper one or
  an Attack is used.
- **Statuses:** Balanced and Defensive cure them with Poisona, Esuna, White Wind or an item, the most dangerous first,
  such as Petrify and Slow-numb. Silence is only cured on characters with magic. Fury and Sadness are left alone. When
  a character's own Attack, Limit or attack spell is sure to end the fight, they do that instead, unless someone is
  turned to stone.
- With **All** linked, a spell goes to everyone when that does more.
- **MP:** under a quarter of their MP, a character stops casting attack spells, Barrier and Regen, and keeps
  what is left for healing. Two exceptions keep casting attack spells: a caster, down to the MP for one heal if they
  are the ones who heal (see **Casters** above), and a character on Auto in a boss fight, down to about 15% of theirs.
  If the **Item Use** setting allows it, they drink an Ether when the stance needs their MP.
- **Why it chose that:** where there is something to tell, the reason is beside the choice, such as "Tifa: Defend (can't
  reach)" or "Cure2 → Tifa (38% HP)". Your own choices have none, and it's left out when there is no room.
- **Not used by any stance:** summons and W-Magic. They are yours to choose.
- The party doesn't heal the same character twice at once, and doesn't cast a cure that Reflect would send to
  the enemy.
- With **Cait Sith** at Limit level 2, it plays his Slots too, and one rare result (Death Joker) knocks out
  the whole party. Set his Limit level to 1 before you leave auto battle running.

### EXP, AP and Gil

Multiplies what each battle gives: **1×, 2×, 3×, 5× or 10×**, set separately for each. The results
screen after the battle shows the larger amounts.

- **Where:** Settings › Game boosters › **After battle**
- **Starts as:** 1× for all three

---

## Picture and screen effects

All of these are in Settings › **Display**.

### Picture: widescreen or 4:3

- **Where:** Settings › Display › **Picture**
- **Starts as:** 16:9 widescreen

| Choice | What you get |
| --- | --- |
| **16:9 widescreen** | Battles, the world map and wide field screens fill a 16:9 picture. Menus stay 4:3 in the middle, and fields whose backgrounds aren't wide enough keep narrow bars at the sides. |
| **4:3 (original)** | The game as it was made, with bars at the sides |

> [!TIP]
> A widescreen field mod, such as **Cosmos Limit Break** in Get Mods, fills in the narrow fields.

### Stretch to fill

Widens the picture to the edges of the screen, so there are no bars. In 16:9 it fills a sideways
screen. Held upright, it widens the picture to the screen's sides.

- **Where:** Settings › Display › **Stretch to fill**
- **Starts as:** Off on iPhone, On on iPad

### Frame rate

- **Where:** Settings › Display › **Frame rate**
- **Starts as:** Original, fixed

| Choice | What you get |
| --- | --- |
| **Original** | As the PC game shipped: 30 FPS in the field, 15 in battle and 60 in menus, with the game's own timing bugs |
| **Original, fixed** | The same rates, with fixes for those timing bugs |
| **30 FPS battles** | Battles at 30 FPS instead of 15; the rest as it shipped |
| **60 FPS** | Everything at 60. Smoother, and uses more battery. |
| **60 FPS, battles at 30** | 60 in the field, on the world map and in minigames; battles at 30. For when battles slow down at 60. |
| **120 FPS (experimental)** | The field at 120 on a 120 Hz screen; the world map and battles at 60. Uses the most battery. |

> [!NOTE]
> [Save states](#when-a-state-cant-be-saved-or-loaded) made with one Picture or Frame rate don't load
> with another. Game saves always do.

### Keep normal speed

When the device can't draw every frame in time, such as during a big summon, a few frames are skipped
so the game doesn't go into slow motion. It never skips while the device keeps up.

- **Where:** Settings › Display › **Keep normal speed**
- **Starts as:** On

### Advanced lighting

Real-time lighting and shadows. It looks better, works the device harder and uses more battery.

- **Where:** Settings › Display › **Advanced lighting**
- **Starts as:** Off

Two more settings appear under it once it's on:

| Setting | What it does |
| --- | --- |
| **Off in battles** | Keeps the lighting in the field and on the world map, and turns it off in battles |
| **Shadow detail** | High, Medium or Low. Lower draws softer shadows with less heat. |

### HDR highlights

The brightest light in the game, such as spells, Mako, fire and flashes, goes brighter than white. The
rest of the picture stays as it is. Uses a little more battery.

- **Where:** Settings › Display › **HDR highlights**
- **Starts as:** Off
- **Works on:** devices with an HDR screen

### Screen glow

Fills the black bars around the picture with its own colours, blurred. It has nothing to fill where the
picture already reaches the edges.

- **Where:** Settings › Display › **Screen glow**
- **Starts as:** Off

<p align="center"><img src="media/guide/screen-glow.jpg" alt="An iPhone Duo held sideways with screen glow: the bars above and below the picture filled with its blurred colours" width="520"></p>

### Screen reflection

A soft, blurred mirror of the game below the picture, behind the status panel and the touch pad.

- **Where:** Settings › Display › **Screen reflection**
- **Starts as:** On, with **Reflection strength** at 150%. The slider goes from 10% to 200%.
- **Works on:** an iPhone Duo held upright, open or half-folded; an iPad held upright; and an iPad held
  sideways in 16:9, with Stretch to fill and Side by side off

It uses more battery, most of all at 120 FPS.

### Screen filter

A light retro look over the picture.

- **Where:** Settings › Display › **Screen filter**
- **Starts as:** Off

| Choice | What you get |
| --- | --- |
| **CRT** | Scanlines, a fine colour mask and darker corners, like an old TV |
| **Scanlines** | The lines alone |
| **LCD grid** | An outline around each of the game's pixels, like a handheld's screen |

You can't choose one while a RetroArch shader is on, because the shader draws the whole picture.

### Sharpen

Makes small details and text crisper, without the bright halos that ordinary sharpening leaves
around edges. It costs the device almost nothing.

- **Where:** Settings › Display › **Sharpen**
- **Starts as:** Off
- **Range:** Off, then 10% to 100%. Changes right away.

It's off while a RetroArch shader is on, because the shader draws the whole picture.

### RetroArch shaders

About 2,700 looks made for the RetroArch emulator, from CRT-Royale to handheld screens and smoothing.
Each has its own settings.

- **Where:** Settings › Display › **RetroArch shader**
- **Starts as:** Off

1. Tap **Download RetroArch shaders**. It's about 50 MB, once, and comes from libretro, the people
   behind RetroArch.
2. Tap **Preset** and search, for example "crt royale".
3. Optional: change the sliders under **Parameters**. **Reset all** puts them back.
4. Go back to the main page and start the game.

**Turn off** goes back to the normal picture. The page also says how it went last time: **the preset
ran**, or that it was off and why.

> [!NOTE]
> Heavy presets cost frame rate and battery. If the game slows down, try a simpler one, such as
> crt-geom.

<p align="center">
  <img src="media/0.10/shader-page.png" alt="Settings, RetroArch shader: the shader pack, the crt-geom preset and Turn off" width="360">
  <img src="media/0.10/shader-search.png" alt="The preset list searched for royale" width="360">
  <img src="media/0.10/shader-sliders.png" alt="Sliders for crt-geom's settings" width="360">
</p>

### Light or dark app

- **Where:** Settings › Display › **Appearance**: System, Light or Dark
- **Starts as:** System, which follows the device

It changes FF7Recomp's own pages, such as Settings and Mods. The main page is always dark, and the game
stays as it is.

### Save battery and heat

From the most to the least effect, as a rule:

1. Use **60 FPS** or lower instead of 120.
2. Turn off **RetroArch shaders**, or pick a light one.
3. Turn off **Advanced lighting**, or use Off in battles and a lower Shadow detail.
4. Turn off **Screen reflection**.
5. Turn off **HDR highlights**.

---

## Sound

### Music and sound effect volume

The game's own Config menu sets the volumes. To set them in the app instead:

- **Where:** Settings › Sound › **Set the volumes here**
- **Starts as:** Off

| Slider | Range |
| --- | --- |
| **Music** | 0 to 100% |
| **Sound effects** | 0 to 400%. Above 100% is for quiet speakers; loud peaks are held back so they don't crackle. |

### Silent mode

The game follows the device's silent switch or Silent Mode. **No sound at all? Check that first.**

---

## Mods

Mods change how the game looks, sounds or plays: voices, new character models, sharper backgrounds,
other music. FF7Recomp uses the same mods as 7th Heaven on the PC.

- **Where:** **Mods** on the main page. It's locked until your game files are confirmed.
- What you change takes effect the next time you tap Play.

### Ready-made setups

Complete sets that work well together, already in the right order. The easiest way to start.

1. Mods › **Ready-made Setups**.
2. Pick one and tap **Use This Setup**.
3. Wait for the downloads. Each mod switches on in its place when it's done.
4. Go back to the main page and tap **Play**.

| Setup | What you get | What's in it | Space |
| --- | --- | --- | --- |
| **Remastered** | The full modern look: voices, remastered music, new models, field textures and upscaled movies | Finishing Touch, Enhanced Stock UI, Arranged Soundtrack, Cosmo Memory, Echo-S, Cosmos Limit Break, ChaOS, SYW Unified FMV | Keep about 14 GB free |
| **Remastered Lite** | Sharper battles, spells and world map, with remastered menus and music. The field keeps its original look. | Enhanced Stock UI, Arranged Soundtrack, and the SYW Unified battle, spell, world map and minigame textures | About 1 GB |
| **Chibi** | The original's charm, redrawn: small characters in the field and in battle | NinoStyle Chibi Field Models, NinoStyle Battle Models, Enhanced Stock UI, Arranged Soundtrack | |
| **Original game** | The game as it shipped | Every mod switched off; they stay installed | None |

A setup becomes a [profile](#profiles) of its own. Your other profiles stay as they are, so you can
always switch back.

<p align="center">
  <img src="media/0.9/setups-use.gif" alt="Animation: using the Remastered Lite setup, which becomes a profile and starts its downloads" width="240">
  <img src="media/0.9/profiles-switch.gif" alt="Animation: switching mod profiles on the Mods page" width="240">
</p>

### Get mods from the catalogs

Mods › **Get Mods** lists the mods in 7th Heaven's own catalogs.

- **Find one:** search by name, author or tag, or pick a category with the filter button.
- **All, Installed and Updates** at the top narrow the list.
- **Open a mod** for its picture, size, description, what it needs, what's new and its web page.
- **Install** downloads it, along with any mod it needs, and switches it on.

<p align="center"><img src="screenshots/getmods.jpg" alt="Get Mods: the list of mods with All, Installed and Updates" width="280"> <img src="screenshots/moddetail.jpg" alt="A mod's page: its picture, size and the Install button" width="280"></p>

About downloads:

- You can keep browsing while they run. **Downloads** at the top shows how far they are, and lets you
  cancel one.
- If you leave FF7Recomp, a download that's cut off goes on the next time you open it.
- A mod needs about **twice its size** free while it installs.
- If a mod clashes with one you have, FF7Recomp says so first. You can still choose **Install
  anyway**.

More in the **⋯** menu: **Check for new mods** looks again now instead of once a day, and
**Catalogs…** adds another catalog by its link (`iros://…` or `https://…`).

### Mods that need a browser

Some mods are on sites that only work in a browser, such as Mega or a forum. They show **Download from
its page**.

1. Tap it and download the file in Safari.
2. Go back to Mods › **+** › **Import Mods…**
3. Pick the file in your Downloads folder.

### Add your own mods

Two ways:

- Mods › **+** › **Import Mods…** and pick `.iro` files or mod folders.
- Copy them to the **Files** app › On My iPhone (or iPad) › FF7Recomp › **Mods**.

RAR archives aren't supported. Unpack them first and import the folder.

### Switch on and put in order

Mods lists everything you have under **Load order**.

- **The switch** turns a mod on or off.
- **The order matters** when two mods change the same thing: the **higher** one wins. Under each mod
  you can see what it overrides or is overridden by.

To change the order:

| Your iOS version | How |
| --- | --- |
| **iOS 27 or later** | Touch and hold a mod, then drag it |
| **Before iOS 27** | Tap **Edit**, then drag |
| **Any** | Touch and hold a mod, then **Move to top**, **Move up** or **Move down** |

> [!TIP]
> As a rule, put small, specific mods above large ones that change everything. Many mods say where they
> belong on their page.

### Warnings between mods

A line above the list says how many mods overlap or miss something. Tap it for the details.

| It says | What it means |
| --- | --- |
| **Overrides** or **overridden by** | Both change the same files; the higher mod's are used. Usually fine. |
| **Needs** | Another mod is missing or switched off |
| **Does not work with** | Use only one of the two |
| **Loaded before** or **after** | The mod asks for a place in the order |

### A mod's options

Many mods let you choose between styles or parts.

- **Where:** Mods › touch and hold a mod › **Options…**

**Reset to defaults** puts them back. A mod shows how many options it has under its name.

<p align="center"><img src="screenshots/modoptions.jpg" alt="A mod's options: a switch for the mod and a menu to pick the battle UI style" width="280"></p>

### Profiles

Several mod lists to switch between, such as one with everything and one for the original look. Each
keeps its own order, switches and options.

- **Switch:** Mods › **Profile**
- **Make, copy, rename or delete:** Mods › **Manage Profiles**: New Profile…, Duplicate…, Rename… and
  Delete…

Good to know:

- Mods are stored once, so a profile takes no extra room.
- Deleting a profile deletes only the list. The mods and your saves stay.
- All profiles share your saves. A save made with a mod that changes the gameplay, such as Echo-S, may
  play differently without it.

### Storage, trim and delete

The Mods page shows how much room your mods take and how much is free, with the largest by name.

**Delete a mod:** touch and hold it › **Delete**. You can download it again from Get Mods.

**Trim a mod** to keep it but make it smaller:

1. Choose the mod's options first, the way you want them.
2. In its Options, tap **Trim…**
3. Look at what will be removed and how much that saves.
4. Tap **Trim** and confirm.

It deletes the files your options never use.

> [!WARNING]
> A trim can't be undone. The mod's options are locked as they are, in every profile, until you install
> the mod again.

---

## Achievements

There are two kinds, and you can use both at once.

| | Steam | RetroAchievements |
| --- | --- | --- |
| **Where they unlock** | On your Steam account, as on the PC | On your retroachievements.org account |
| **Which set** | FINAL FANTASY VII on Steam | The PlayStation game's set |
| **You need** | Your Steam account, and the Builder or a second phone | A free account on retroachievements.org |

- **Where:** Settings › **Achievements**
- **Starts as:** Off until you sign in

Sign in before you tap Play. A banner at the top shows each one you unlock. Without internet, unlocks
wait on your device and are sent later; **Waiting to be sent** shows how many.

<p align="center"><img src="screenshots/achievement-banner.jpg" alt="The banner at the top of the game: Achievement unlocked, First Blood" width="420"></p>

### Steam achievements

On your device: Settings › Achievements › **Sign In to Steam…** Then use one of these three ways.

#### Sign in with your Steam account

1. Type your Steam user name and password, then tap **Sign In**.
2. Do what Steam Guard asks, as when you sign in on a new PC: approve the sign-in in the Steam app
   (it can be on this device), or type the code from the Steam app or from Steam's email.

Your password goes only to Steam, encrypted with Steam's own key. FF7Recomp doesn't keep it: like the
Steam app, it keeps only Steam's sign-in, in your device's Keychain.

#### Sign in with the Builder

1. On your computer, open FF7Recomp Builder and choose **Steam Cloud Sync and Achievements Login…** If
   the Builder isn't signed in to Steam yet, it helps you do that first.
2. It shows a code that works for 10 minutes. **New Code** makes a fresh one.
3. On your device, in **Sign In to Steam…**: **Scan the Code from the Builder…**
4. Allow the camera and point it at the code.

> [!WARNING]
> The code carries your Steam sign-in. Don't photograph it or show it to anyone.

#### Sign in with another phone

1. On your device, in **Sign In to Steam…**: **Sign In with Another Phone…** A QR code appears.
2. On the other phone, open the Steam app › **Steam Guard** › **Scan a QR code**.
3. Scan the code and approve FF7Recomp.

#### Once you're signed in

| On the page | What it does |
| --- | --- |
| **Unlocked on Steam** | How many you have. Tap it for the whole list, with pictures. |
| **Waiting to be sent** | Earned here, but not on Steam yet |
| **Just sent** | What the last sync sent |
| **Sync now** | Sends what's waiting and gets the list again |
| **Sign out of Steam** | Stops unlocks on Steam, and [Steam Cloud saves](#steam-cloud-saves) too. Ones still waiting are sent after you sign in again. |

### RetroAchievements

1. Make an account on retroachievements.org, if you don't have one.
2. Go to Settings › Achievements › **RetroAchievements**.
3. Type your username and password and tap **Sign In**.

Only a sign-in token is kept on your device, never your password.

| On the page | What it does |
| --- | --- |
| **Can unlock here** | The ones this version can unlock, and how many you have. Tap it for the list with points. |
| **Waiting to be sent** | Earned, but not sent yet |
| **Update now** | Gets the set and your unlocks again |
| **Sign out of RetroAchievements** | The game goes back to its own offline achievements |

Good to know:

- Unlocks always count as **Casual**, never Hardcore.
- Some achievements check things FF7Recomp can't follow yet. They're listed separately and become
  available as later versions add them.
- The set is downloaded each time the game starts, so be online the first time.

---

## Guide reader

Reads a walkthrough right beside the game. This is for guides about the game itself; FF7Recomp doesn't
come with one.

- **Where:** **📖** beside ✕, while you play

### Add a guide

**From GameFAQs:**

1. Tap 📖, then **Find guides on GameFAQs**. If a guide is already open, tap its name at the top first.
2. Open the guide you like.
3. Tap **Save guide**. Guides split over several pages are saved as one.

It's then on your device and works without internet.

**Your own files:** tap **Add a guide from Files…** and pick TXT, HTML or PDF files. You can also copy
them to Files › FF7Recomp › **Guides**.

### Read it

| Button | What it does |
| --- | --- |
| **‹** | Goes back after you followed a link in the guide |
| **The guide's name** | Switches between your guides, or adds one |
| **Small A** and **large A** | Makes the text smaller or larger. Not for PDFs. |
| **Magnifying glass** | Finds a word in the guide |
| **✕** in the guide's bar | Closes the guide, not the game |

Each guide remembers where you were.

| How you play | Where the guide opens |
| --- | --- |
| **With the status panel** | In the panel's place. The game goes on, so you can read and play. |
| **Single Screen Mode** | On the whole screen. The game pauses until you close it. |

<p align="center"><img src="media/guide/guide-reader.jpg" alt="An iPhone Duo upright: the game on top, a walkthrough open in the status panel's place" width="300"></p>

---

## Updates

How you update depends on how you got FF7Recomp:

| You installed | You update |
| --- | --- |
| **FF7Recomp from the release** (`FF7Recomp-1.4.ipa`, builds the game on your device) | Through your app store. See [From your app store](#from-your-app-store). |
| **FF7Recomp you built with the Builder** | With a newer Builder. See [With the Builder](#with-the-builder). |

Either way the main page shows **Update Available** or **Builder Update Available** with the version
number when there's something new. It looks at most every six hours and needs no account.

### From your app store

**Once: add FF7Recomp's repo.** Then your app store shows each new FF7Recomp itself.

In FF7Recomp: Settings › **Get Updates in Your App Store**.

| Button | What it does |
| --- | --- |
| **Add to SideStore** | Opens SideStore, which adds the repo |
| **Add to AltStore** | Opens AltStore, which adds the repo |
| **Copy Repo Link for FlareStore** | Copies the link. In FlareStore, or any other app store, add it as a source or repo. |

If SideStore or AltStore isn't on your device, its button copies the link instead. The link is
`https://github.com/eepykith/ff7-recomp-ios/releases/latest/download/FF7Recomp-source.json`

**Each update:**

1. Install the new FF7Recomp from the repo, over the one you have. Or tap **Update Available** on
   FF7Recomp's main page: with SideStore it installs straight away; with another store, **Download the
   Update**, then **Open in Your App Store…** (or import the file from Files › On My iPhone ›
   FF7Recomp › Updates).
2. Open FF7Recomp. If the update changed the game's engine, Game setup shows **Build the game
   again**: see [Build again after an update](#build-again-after-an-update). Otherwise just play.
3. The first time after an update, the main page shows **What's New** in that version. **Continue**
   closes it, and it doesn't show again until the next update.

> [!WARNING]
> Don't delete the old app first. Installing over it keeps your game files, the game you built,
> saves, mods, guides and settings; deleting it deletes them all.

### With the Builder

1. **The app tells you.** The main page shows **Builder Update Available** with the version number.
   Tap it to read what's new. It looks at most every six hours and needs no account.
2. **Update the Builder.** Open it on your computer and choose **Update and Restart**. Your game folder,
   Steam sign-in and earlier work stay.
3. **Build again:** **Build FF7Recomp.ipa…**
4. **Install it over the app you have,** with the same signing tool and the same Apple ID.

> [!WARNING]
> Don't delete the old app first. Installing over it keeps your saves, mods, guides and settings;
> deleting it deletes them all.

### When the Builder can't update itself

| What you see | What to do |
| --- | --- |
| **The Builder is older than 0.12** | Download the new one from [Releases](https://github.com/eepykith/ff7-recomp-ios/releases/latest) by hand, this once |
| **Mac: it says to move it first** | Move FF7Recomp Builder to your Applications folder and open it from there |
| **Windows: it opens the release page instead** | The Builder is in a folder it can't write to, such as Program Files. Move it to one of yours, such as Documents. |

---

## Your files

### The FF7Recomp folder

In the **Files** app › **On My iPhone** (or iPad) › **FF7Recomp**:

| Folder | What's in it |
| --- | --- |
| `Saves` | Your game saves, `save00.ff7` (Save 1) to `save09.ff7` (Save 10), and `Steam Cloud backups` |
| `Save States` | Your save states, one file for each slot |
| `Mods` | Your mods, their order and your profiles |
| `Guides` | Your own walkthroughs for the guide reader |
| `Logs` | Logs for problem reports |

### Back up or move to another device

1. Quit the game.
2. Copy `Saves`, and any other folder you want to keep, to iCloud Drive or a USB drive, or send them
   with AirDrop.
3. On the other device, install FF7Recomp and open it once, so the folders exist.
4. Copy the files into the folders of the same name.

For game saves alone, [Steam Cloud saves](#steam-cloud-saves) does this for you.

### Free up space

| What | Where |
| --- | --- |
| **Mods** | [Delete or trim them](#storage-trim-and-delete) |
| **The game's files** | Settings › Game files › **Remove game files** |

Removing the game files deletes the game's program and data. Your mods, saves and save states stay,
but you can't play until the files are back, which means installing your IPA again.

---

## Help and problem reports

### The app and installing

| Problem | What to try |
| --- | --- |
| **The game doesn't start after installing** | Your signing tool may have dropped the extended virtual addressing entitlement. Sign and install again with it on; see [Install](../README.md#install-on-iphone-or-ipad). |
| **The app won't open any more** | With a free Apple ID, the signature runs out after a few days. Refresh it in your signing tool. Don't delete the app. |
| **There's no FF7Recomp folder in Files** | Sign it again with file sharing turned on, and install over the app you have. |
| **Mods is locked** | Your game files aren't confirmed. Open **Game files** on the main page to see why. |
| **"Not the game program Steam installs"** | The Builder was given a patched or different version. It needs the 2026 Steam re-release. Verify the files in Steam and build again. |

### Picture and speed

| Problem | What to try |
| --- | --- |
| **The game is slow, or the device is hot** | Follow [Save battery and heat](#save-battery-and-heat). |
| **Battles are slow but the field is fine** | Use **60 FPS, battles at 30**, or turn on **Off in battles** under Advanced lighting. |
| **There are bars at the sides in some places** | That's normal in 16:9: some backgrounds aren't wide enough. Turn on Screen glow, or use a widescreen field mod. |
| **People look too wide** | Turn off **Stretch to fill**. |
| **Screen filter can't be changed** | A RetroArch shader is on. Turn it off first. |
| **The RetroArch shader doesn't show** | Open its page: it says why it was off at the last start. Try another preset. |

### Controls and the panel

| Problem | What to try |
| --- | --- |
| **The touch buttons are gone** | A controller is connected, or On-screen pad is set to Never show. |
| **One touch button is missing** | Settings › Controls › Buttons shown… › **Show all** |
| **OK and Back are swapped on my controller** | They go by place: OK is on the right, Back at the bottom. See [Game controllers](#game-controllers). |
| **A controller button does nothing in the game** | It may be a hotkey: Settings › Controls › [Controller hotkeys](#controller-hotkeys). |
| **The status panel isn't there** | Hold an iPhone Duo or iPad upright, or turn on [Side by side](#side-by-side). |
| **The battle tray doesn't come up** | Hold the device sideways, with Side by side off, Battle tray on and no controller connected. If you put it away, tap the small tab at the bottom of the screen. |
| **Single Screen Mode isn't in Settings** | Side by side is on. Turn it off. |

### Saves, mods and sound

| Problem | What to try |
| --- | --- |
| **A save state doesn't load** | See [When a state can't be saved or loaded](#when-a-state-cant-be-saved-or-loaded). |
| **Steam Cloud doesn't sync** | Check that you're signed in under Settings › Achievements, then use **Sync now** in Settings › Saves. |
| **Something looks wrong, or the game crashes, with mods on** | Switch to the **Original game** setup. If that fixes it, turn mods back on a few at a time to find the one. |
| **A mod doesn't install** | Check free space: it needs about twice the mod's size. Google Drive also limits downloads per day; try again later. |
| **There's no sound** | Turn off Silent Mode, then check the volumes in the game's Config menu or in Settings › Sound. |

### Report a problem

**Report a problem** sends a report to FF7Recomp's page on GitHub with everything needed to look
into it. It's in three places:

- **Settings › Help › Report a problem**
- **In the game:** the ✕ button, then **Report a Problem**. The game pauses while you write.
- **After a crash:** the main page asks by itself.

1. Write a few words about what happened: the place or battle, and what you did just before. You
   can leave it empty.
2. Tap **Send Report**.

The report carries the version, your device model and iOS version, your settings, your mods, and
the game's logs. **What's sent** shows all of it before you send. It's posted publicly, with no
names, accounts or saves in it. Turn off **Include logs** to send only your words.

**The first time,** FF7Recomp asks you to sign in to GitHub (an account is free):

1. Tap **Sign In to GitHub and Send**. FF7Recomp copies a code and opens GitHub.
2. Sign in there, paste the code and approve. FF7Recomp may only open reports for you; it can't
   do anything else on your account.
3. Come back to FF7Recomp. The report sends by itself.

After that, a report is two taps. To sign out, tap your GitHub name under the Send button.

**Rather not sign in in the app?** **Open GitHub's Form Instead** fills in GitHub's report form in
Safari; sign in there and tap Submit. **Share Logs as a Zip** (also Settings › Help › **Share logs**)
packs the full logs to attach yourself. The logs are also in Files › On My iPhone › FF7Recomp ›
Logs.

**Is it about speed?** Turn on Settings › Help › **Performance stats** first and play for a few
minutes. It adds the frame rate to the logs every 5 seconds.

---

## Every setting

Settings has a page for each group in the first column. They are here in the same order, and the
middle column links to the details.

| Page | Setting | Starts as |
| --- | --- | --- |
| **User guide** | This guide | |
| **Display** | [Picture](#picture-widescreen-or-43) | 16:9 widescreen |
| | [Stretch to fill](#stretch-to-fill) | Off; On on iPad |
| | [Frame rate](#frame-rate) | Original, fixed |
| | [Keep normal speed](#keep-normal-speed) | On |
| | [Advanced lighting](#advanced-lighting) | Off |
| | [Off in battles](#advanced-lighting), under Advanced lighting | Off |
| | [Shadow detail](#advanced-lighting), under Advanced lighting | High |
| | [Screen filter](#screen-filter) | Off |
| | [Sharpen](#sharpen) | Off |
| | [RetroArch shader](#retroarch-shaders) | Off |
| | [HDR highlights](#hdr-highlights) | Off |
| | [Screen glow](#screen-glow) | Off |
| | [Screen reflection](#screen-reflection) | On |
| | [Reflection strength](#screen-reflection), under Screen reflection | 150% |
| | [Appearance](#light-or-dark-app): System, Light or Dark | System |
| **Game screen** | [Game's battle windows](#the-games-battle-windows), for each way with the status panel | On |
| | [Enemy names and HP](#what-shows-over-the-game), for each way to play | On in Single Screen Mode; in the others, once the game's windows are off |
| | [All battle long](#enemy-hp), under Enemy names and HP in Single Screen Mode | Off |
| | [Party information](#what-shows-over-the-game), for each way to play | On |
| | [Side tray handle or button](#side-tray), in Single Screen Mode | On |
| | [Enemy Skill notes](#enemy-skills), for each way to play | On |
| | [Achievement banners](#achievements), for each way to play | On |
| **Status panel** | [Side by side](#side-by-side) | Off |
| | [Swap sides](#side-by-side), under Side by side | Off |
| | [Panel style](#panel-style) | Remastered |
| | [Rolling numbers](#panel-style), under Panel style with Refined or Remastered | On |
| | [Moving light](#panel-style), under Panel style with Remastered | On |
| | [Feel the buttons](#panel-style), under Panel style with Refined or Remastered | On |
| | [Hand cursor in battle commands](#hand-cursor) | On |
| | [Missable warnings](#missable-warnings) | On |
| | [Enemy Skill alerts](#enemy-skills) | On |
| | [Story markers](#map-tab) | On |
| **Single Screen Mode** | [Battle tray](#battle-tray) | On |
| | [Minimal between turns](#battle-tray), under Battle tray | Off |
| | [Side tray](#side-tray) | On |
| | [On the right side](#side-tray), under Side tray | Off |
| | [Open with](#side-tray), under Side tray | Handle |
| **Controls** | [On-screen pad](#show-or-hide-the-whole-touch-pad) | Hide with a controller |
| | [Buttons shown…](#choose-which-buttons-show) | All |
| | [Size and layout…](#move-and-resize-the-buttons) | |
| | [D-pad style](#d-pad-style) | Ring |
| | [Controller hotkeys](#controller-hotkeys) | None |
| | [Always run](#always-run) | Off |
| | [Hold OK to repeat in battles](#hold-ok-to-repeat-in-battles) | Off |
| | [Rumble](#rumble) | Off |
| **Sound** | [Set the volumes here](#music-and-sound-effect-volume) | Off |
| | [Music](#music-and-sound-effect-volume) and [Sound effects](#music-and-sound-effect-volume), under it | 100% |
| **Game boosters** | [Speed button, Start at, Draw fewer frames](#speed) | 1×, 2×, 3×; 1×; On |
| | [No random battles](#no-random-battles) | Off |
| | [Battle+](#battle) | Off |
| | [EXP, AP and Gil](#exp-ap-and-gil) | 1× |
| | [Save anywhere](#save-anywhere) | Off |
| **Saves** | [Pick up where you left off](#pick-up-where-you-left-off) | On |
| | [Steam Cloud saves](#steam-cloud-saves) | Off |
| **Achievements** | [Steam achievements](#steam-achievements) | Signed out |
| | [RetroAchievements](#retroachievements) | Signed out |
| **Game files** | [Game files…](#the-main-page) and [Remove game files](#free-up-space) | |
| **Get Updates in Your App Store** | [Add FF7Recomp's repo](#from-your-app-store), in the app that builds on the device | |
| **Help** | [Report a problem](#report-a-problem) and [Share logs](#report-a-problem) | |
| | [Performance stats](#report-a-problem) | Off |
| **About** | The version you have | |

---

## A-Z index

| | Look under |
| --- | --- |
| **A** | Absorb: [Enemy Info tab](#enemy-info-tab)<br>Accounts: [Achievements](#achievements)<br>Airship: [Map tab](#map-tab)<br>Area map: [Area map](#area-map)<br>Always run: [Always run](#always-run)<br>Android: [Steam Cloud saves](#steam-cloud-saves)<br>AP multiplier: [EXP, AP and Gil](#exp-ap-and-gil)<br>ATB gauge: [What the colours mean](#what-the-colours-mean)<br>Auto battle: [Auto battle](#auto-battle)<br>Auto-repeat: [Hold OK to repeat](#hold-ok-to-repeat-in-battles) |
| **B** | Backup: [Back up or move](#back-up-or-move-to-another-device)<br>Bare picture: [What shows over the game](#what-shows-over-the-game)<br>Battery: [Save battery and heat](#save-battery-and-heat)<br>Battle windows: [The game's battle windows](#the-games-battle-windows)<br>Black bars: [Stretch to fill](#stretch-to-fill), [Screen glow](#screen-glow)<br>Bluetooth: [Game controllers](#game-controllers)<br>Boosters: [Game boosters](#game-boosters)<br>Brightness: [HDR highlights](#hdr-highlights)<br>Build on the device: [Build the game on your device](#build-the-game-on-your-device)<br>Button layout: [Move and resize the buttons](#move-and-resize-the-buttons) |
| **C** | Calls: [Pause, calls and other apps](#pause-calls-and-other-apps)<br>Certificate: [Add your signing certificate](#2-add-your-signing-certificate)<br>Cheats: [Game boosters](#game-boosters)<br>Cloud: [Steam Cloud saves](#steam-cloud-saves)<br>Conflicts: [Warnings between mods](#warnings-between-mods)<br>Controller: [Game controllers](#game-controllers)<br>Countdown: [Extras tab](#extras-tab)<br>Crash: [Report a problem](#report-a-problem)<br>Cross: [D-pad style](#d-pad-style)<br>CRT: [Screen filter](#screen-filter), [RetroArch shaders](#retroarch-shaders) |
| **D** | Dark mode: [Light or dark app](#light-or-dark-app)<br>Dating: [Date points](#date-points)<br>D-pad: [D-pad style](#d-pad-style)<br>Drawer: [Side tray](#side-tray)<br>Drops: [Enemy Info tab](#enemy-info-tab) |
| **E** | Elements: [Weakness badges](#weakness-badges)<br>Enemy health: [Enemy HP](#enemy-hp)<br>Encounters: [No random battles](#no-random-battles)<br>Escape: [Button combinations](#button-combinations)<br>EXP multiplier: [EXP, AP and Gil](#exp-ap-and-gil) |
| **F** | Fast forward: [Speed](#speed)<br>Files app: [Your files](#your-files)<br>FlareStore: [From your app store](#from-your-app-store)<br>Fold: [What each device shows](#what-each-device-shows)<br>FPS: [Frame rate](#frame-rate)<br>French: [Language](#language)<br>Full screen: [Single Screen Mode](#single-screen-mode) |
| **G** | Game screen: [What shows over the game](#what-shows-over-the-game)<br>GameFAQs: [Add a guide](#add-a-guide)<br>Gelnika: [Map tab](#map-tab)<br>Gamepad: [Game controllers](#game-controllers)<br>German: [Language](#language)<br>Gil multiplier: [EXP, AP and Gil](#exp-ap-and-gil)<br>God mode: [Battle+](#battle)<br>Graphics: [Picture and screen effects](#picture-and-screen-effects) |
| **H** | Haptics: [Rumble](#rumble)<br>HDR: [HDR highlights](#hdr-highlights)<br>Heat: [Save battery and heat](#save-battery-and-heat)<br>Hide buttons: [Choose which buttons show](#choose-which-buttons-show)<br>Hotkeys: [Controller hotkeys](#controller-hotkeys)<br>HP bars: [Enemy HP](#enemy-hp) |
| **I** | Immunities: [Enemy Info tab](#enemy-info-tab)<br>Import: [Add your own mods](#add-your-own-mods)<br>Inventory: [Items tab](#items-tab)<br>IRO files: [Add your own mods](#add-your-own-mods) |
| **K** | Key items: [Key Items tab](#key-items-tab) |
| **L** | L3 and R3: [Controller hotkeys](#controller-hotkeys)<br>Landscape: [What each device shows](#what-each-device-shows)<br>LCD: [Screen filter](#screen-filter)<br>Lighting: [Advanced lighting](#advanced-lighting)<br>Limit Breaks: [What the colours mean](#what-the-colours-mean)<br>Load order: [Switch on and put in order](#switch-on-and-put-in-order)<br>Logs: [Report a problem](#report-a-problem) |
| **M** | Map: [Map tab](#map-tab), [Area map](#area-map)<br>Minimal between turns: [Battle tray](#battle-tray)<br>Minigames: [The seven buttons](#the-seven-buttons)<br>Missables: [Missable warnings](#missable-warnings)<br>Morph: [Enemy Info tab](#enemy-info-tab)<br>Music: [Music and sound effect volume](#music-and-sound-effect-volume)<br>Mute: [Silent mode](#silent-mode) |
| **N** | Next place to go: [Map tab](#map-tab)<br>New version: [Updates](#updates)<br>No sound: [Silent mode](#silent-mode) |
| **O** | Offline: [Achievements](#achievements), [Guide reader](#guide-reader)<br>Options: [A mod's options](#a-mods-options) |
| **P** | P12 file: [Add your signing certificate](#2-add-your-signing-certificate)<br>Paddles: [Controller hotkeys](#controller-hotkeys)<br>Pause: [Pause, calls and other apps](#pause-calls-and-other-apps)<br>PC saves: [Steam Cloud saves](#steam-cloud-saves)<br>PlayStation controller: [Game controllers](#game-controllers)<br>Portrait: [What each device shows](#what-each-device-shows)<br>Profiles: [Profiles](#profiles) |
| **Q** | Quick save: [Save states](#save-states)<br>Quit: [Quit the game](#quit-the-game) |
| **R** | Random battles: [No random battles](#no-random-battles)<br>Rebuild: [Build again after an update](#build-again-after-an-update)<br>Reflection: [Screen reflection](#screen-reflection)<br>Remaster: [Ready-made setups](#ready-made-setups)<br>Repo: [From your app store](#from-your-app-store)<br>Rotate: [What each device shows](#what-each-device-shows)<br>Row: [Choose an action](#choose-an-action)<br>Run: [Always run](#always-run) |
| **S** | Scanlines: [Screen filter](#screen-filter)<br>Second screen: [Status panel](#status-panel)<br>Sense: [Enemy Info tab](#enemy-info-tab)<br>Shaders: [RetroArch shaders](#retroarch-shaders)<br>Shadows: [Advanced lighting](#advanced-lighting)<br>Shortcuts: [Controller hotkeys](#controller-hotkeys)<br>Sharpen: [Sharpen](#sharpen)<br>SideStore: [From your app store](#from-your-app-store)<br>Slot reels: [What still needs the buttons](#what-still-needs-the-buttons)<br>Slots: [Ten slots](#ten-slots)<br>Slow motion: [The seven buttons](#the-seven-buttons)<br>Spanish: [Language](#language)<br>Steal: [Enemy Info tab](#enemy-info-tab)<br>Story markers: [Map tab](#map-tab), [Area map](#area-map)<br>Submarine: [Map tab](#map-tab)<br>Steam download: [Download your game from Steam](#1-download-your-game-from-steam)<br>Storage: [Storage, trim and delete](#storage-trim-and-delete), [Free up space](#free-up-space)<br>Sync: [Steam Cloud saves](#steam-cloud-saves) |
| **T** | Targets: [Pick a target](#pick-a-target)<br>Textures: [Mods](#mods)<br>Timer: [Extras tab](#extras-tab)<br>Towns: [Map tab](#map-tab)<br>Touch controls: [The touch buttons](#the-touch-buttons)<br>Trophies: [Achievements](#achievements) |
| **U** | Update: [Updates](#updates) |
| **V** | Vehicles: [Map tab](#map-tab)<br>Vibration: [Rumble](#rumble)<br>Voice acting: [Ready-made setups](#ready-made-setups)<br>Volume: [Music and sound effect volume](#music-and-sound-effect-volume) |
| **W** | Walkthrough: [Guide reader](#guide-reader)<br>Weakness: [Weakness badges](#weakness-badges), [Enemy Info tab](#enemy-info-tab)<br>Widescreen: [Picture](#picture-widescreen-or-43)<br>World map: [Map tab](#map-tab) |
| **X** | Xbox controller: [Game controllers](#game-controllers) |

---

[Back to the README](../README.md) ·
[Releases](https://github.com/eepykith/ff7-recomp-ios/releases) ·
[Report a problem](https://github.com/eepykith/ff7-recomp-ios/issues)
