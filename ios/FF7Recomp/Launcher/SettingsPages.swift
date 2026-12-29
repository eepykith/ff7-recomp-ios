import SwiftUI

// The pages of Settings (SettingsView.swift), one for each group of settings.

/// Settings › Display: the picture, lighting, filters and what the screen shows around the picture.
struct DisplaySettingsView: View {
    @ObservedObject var model: AppModel
    @AppStorage(GameOptions.Key.stretch) private var stretch = false
    @AppStorage(GameOptions.Key.catchUp) private var catchUp = true
    @AppStorage(GameOptions.Key.lighting) private var lighting = false
    @AppStorage(GameOptions.Key.lightingOffInBattle) private var lightingOffInBattle = false
    @AppStorage(GameOptions.Key.shadowDetail) private var shadowDetail = 4096
    @AppStorage(GameOptions.Key.screenFilter) private var screenFilter = ScreenFilter.off
    @AppStorage(GameOptions.Key.sharpen) private var sharpen = 0
    @ObservedObject private var shaders = RetroArchShaders.shared
    @AppStorage(GameOptions.Key.hdr) private var hdr = false
    @AppStorage("screenGlow") private var screenGlow = false
    @AppStorage("screenReflection") private var screenReflection = true
    @AppStorage("reflectionStrength") private var reflectionStrength = 1.5
    @AppStorage(LauncherAppearance.key) private var appearance = LauncherAppearance.system

    var body: some View {
        Form {
            Section {
                Picker(selection: $model.aspect) {
                    ForEach(AspectMode.allCases) { Text($0.label).tag($0) }
                } label: {
                    info("Picture", AspectMode.allCases.map { "\($0.label): \($0.detail)" }.joined(separator: "\n\n")
                         + "\n\nApplies the next time the game starts.")
                }
                Toggle(isOn: $stretch) {
                    info("Stretch to fill", "In 16:9 the picture is widened to the whole screen, on its side, with no bars. In 4:3 the game also draws into the black bands it keeps at the top and bottom, so the picture meets the screen glow. Held upright with the status panel, the picture is widened to the screen's sides.")
                }
                Picker(selection: $model.frameRate) {
                    ForEach(FrameRate.allCases) { Text($0.label).tag($0) }
                } label: {
                    info("Frame rate", FrameRate.allCases.map { "\($0.label): \($0.detail)" }.joined(separator: "\n\n")
                         + "\n\nApplies the next time the game starts.")
                }
                Toggle(isOn: $catchUp) {
                    info("Keep normal speed", "When the \(Device.name) can't draw every frame in time (a heavy spell, a warm phone at 120 FPS), a few frames are skipped so the game doesn't slow down. It never skips while it keeps up.")
                }
            } header: {
                Text("Picture")
            }

            Section {
                Toggle(isOn: $lighting) {
                    info("Advanced lighting", "FFNx's real-time lighting and shadows. It looks better and works the GPU harder.")
                }
                if lighting {
                    // under Advanced lighting, set in to show it belongs to it
                    Toggle(isOn: $lightingOffInBattle) {
                        info("Off in battles", "Keeps advanced lighting for the field and the world map, and turns it off in battles.")
                    }
                    .padding(.leading, 20)
                    Picker(selection: $shadowDetail) {
                        Text("High").tag(4096)
                        Text("Medium").tag(2048)
                        Text("Low").tag(1024)
                    } label: {
                        info("Shadow detail", "Medium and Low draw softer shadows for less GPU work and heat.")
                    }
                }
            } header: {
                Text("Lighting")
            }

            Section {
                Picker(selection: $screenFilter) {
                    ForEach(ScreenFilter.allCases) { Text($0.label).tag($0) }
                } label: {
                    info("Screen filter", "CRT draws scanlines, a fine RGB mask and darker corners like an old TV. Scanlines draws the lines alone. LCD grid outlines each of the game's pixels like a handheld's screen. Changes right away. Off while a RetroArch shader is on: the shader draws the whole picture, and its presets have CRT, scanline and LCD looks of their own.")
                }
                .disabled(!shaders.preset.isEmpty)
                .onChange(of: screenFilter) { _, f in ff7_ios_set_screen_filter(Int32(f.rawValue)) }
                VStack(alignment: .leading, spacing: 4) {
                    LabeledContent {
                        Text(sharpen == 0 ? "Off" : "\(sharpen * 10)%").monospacedDigit()
                    } label: {
                        info("Sharpen", "Makes small details and text crisper without bright halos around edges, for hardly any work. Changes right away. Off while a RetroArch shader is on.")
                    }
                    Slider(value: Binding(get: { Double(sharpen) }, set: { sharpen = Int($0.rounded()) }), in: 0...10, step: 1)
                }
                .disabled(!shaders.preset.isEmpty)
                .onChange(of: sharpen) { _, v in ff7_ios_set_sharpen(Int32(v)) }
                NavigationLink {
                    RetroArchShadersView()
                } label: {
                    LabeledContent {
                        Text(shaders.preset.isEmpty ? "Off" : RetroArchShaders.label(shaders.preset))
                            .lineLimit(1)
                    } label: {
                        info("RetroArch shader", "RetroArch's shader presets from libretro's slang pack, such as CRT-Royale, on the game's picture. Download the pack and pick a preset there; each preset's own settings have sliders. Applies the next time the game starts.")
                    }
                }
            } header: {
                Text("Filters")
            }

            Section {
                Toggle(isOn: $hdr) {
                    info("HDR highlights", "The brightest light in the game, such as spells, Mako, fire and flashes, goes brighter than white on the \(Device.name)'s screen; the rest of the picture stays as it is. Uses a little more battery. Applies the next time the game starts.")
                }
                Toggle(isOn: $screenGlow) {
                    info("Screen glow", "Fills the black bars beside the picture with its blurred colours. Changes right away.")
                }
                Toggle(isOn: $screenReflection) {
                    info("Screen reflection", "A soft mirror of the game below it, on an iPhone Duo held upright (open or half-folded) and on an iPad held upright, or sideways in 16:9, where the picture then keeps to the top. Reflection strength sets how bright it is. Changes right away.")
                }
                if screenReflection {
                    LabeledContent("Reflection strength") {
                        HStack {
                            Slider(value: $reflectionStrength, in: 0.1...2.0)
                                .frame(maxWidth: 180)
                            Text("\(Int((reflectionStrength * 100).rounded()))%")
                                .monospacedDigit()
                                .lineLimit(1)
                                .fixedSize()
                                .frame(minWidth: 48, alignment: .trailing)
                        }
                    }
                }
            } header: {
                Text("Screen effects")
            }

            Section {
                Picker("Appearance", selection: $appearance) {
                    ForEach(LauncherAppearance.allCases) { Text($0.label).tag($0) }
                }
                .pickerStyle(.segmented)
            } header: {
                Text("Appearance")
            } footer: {
                Text("System follows your \(Device.name)'s light or dark setting. It changes FF7Recomp's own pages. The main page is always dark, and the game stays as it is.")
            }
        }
        .navigationTitle("Display")
    }
}

/// Settings › Status panel.
struct StatusPanelSettingsView: View {
    @AppStorage(GameOptions.Key.sideBySide) private var sideBySide = false
    @AppStorage(GameOptions.Key.swapSides) private var swapSides = false
    @AppStorage(PanelLook.key) private var panelStyle = PanelLook.standard
    @AppStorage(PanelLook.rollingKey) private var panelRolling = true
    @AppStorage(PanelLook.tapsKey) private var panelTaps = true
    @AppStorage(PanelLook.motionKey) private var panelMotion = true
    @AppStorage(BattleMenuView.handKey) private var battleHand = true
    @AppStorage(Missables.enabledKey) private var missables = true
    @AppStorage(EnemySkills.alertsKey) private var eskillAlerts = true
    @AppStorage(WorldPlaces.storyKey) private var storyMarkers = true

    var body: some View {
        Form {
            Section {
                Toggle(isOn: $sideBySide) {
                    info("Side by side", "Held sideways, the game sits on one side and the status panel with its buttons on the other, so you can play in landscape with it. The picture gets smaller to make room. The on-screen pad keeps a layout of its own for each side.")
                }
                if sideBySide {
                    Toggle(isOn: $swapSides) {
                        info("Swap sides", "The status panel on the left and the game on the right.")
                    }
                }
            } header: {
                Text("Layout")
            } footer: {
                Text("The status panel shows on an iPhone Duo held upright, on an iPad, and with Side by side. Single Screen Mode's settings are hidden while Side by side is on.")
            }

            Section {
                Picker(selection: $panelStyle) {
                    ForEach(PanelLook.allCases) { Text($0.label).tag($0) }
                } label: {
                    info("Panel style", "How the status panel, the battle tray and the side tray look. Classic: the game's own blue windows. Refined: flat dark surfaces, larger numbers, symbols on the buttons and portraits on the party's cards. Remastered: the game's windows as a new version of it would have them, with metal frames, lit portraits, each command in its own color, and the glove. Everything is in the same place in all three.")
                }
                if panelStyle != .classic {
                    // under Panel style, set in to show they belong to it
                    Toggle(isOn: $panelRolling) {
                        info("Rolling numbers", "HP and MP roll to their new figure when they change. Off when Reduce Motion is on in iOS Settings.")
                    }
                    .padding(.leading, 20)
                    if panelStyle == .remastered {
                        Toggle(isOn: $panelMotion) {
                            info("Moving light", "Light passes over the window of whoever's turn it is, a full Limit runs through the colors, and the glove moves. Off when Reduce Motion or Low Power Mode is on.")
                        }
                        .padding(.leading, 20)
                    }
                    if Device.name != "iPad" {
                        Toggle(isOn: $panelTaps) {
                            info("Feel the buttons", "A light tap you can feel when you press a button on the panel or the trays.")
                        }
                        .padding(.leading, 20)
                    }
                }
            } header: {
                Text("Look")
            }

            Section {
                NavigationLink { GameScreenSettingsView() } label: { Text("What shows over the game") }
                Toggle(isOn: $battleHand) {
                    info("Hand cursor in battle commands", "In battle, the Auto tab shows the commands on each turn, and the game's cursor is a gold outline there. With this on, the hand points at it too.")
                }
            } header: {
                Text("In battle")
            }

            Section {
                Toggle(isOn: $missables) {
                    info("Missable warnings", "When the story reaches a place with things you can't get later, a gold strip on the status panel says how many; tap it for the list. It opens by itself the first time. No spoilers: it only names places you're already in.")
                }
                Toggle(isOn: $eskillAlerts) {
                    info("Enemy Skill alerts", "In battle, with E.Skill materia equipped in the party, an enemy with a skill it hasn't learned gets a green mark on the status panel and the skill in its details, and a note shows over the game when the battle starts. The Extras tab lists all 24 and where to learn each.")
                }
                Toggle(isOn: $storyMarkers) {
                    info("Story markers", "A yellow marker on the world map and the area map hints at where the story goes next. Turn it off to find your own way.")
                }
            } header: {
                Text("Alerts and markers")
            }
        }
        .navigationTitle("Status panel")
    }
}

/// Settings › Single Screen Mode: the game on the whole screen, held sideways with Side by side off.
struct SingleScreenSettingsView: View {
    @AppStorage(GameOptions.Key.battleTray) private var battleTray = true
    @AppStorage(GameOptions.Key.battleMinimal) private var battleMinimal = false
    @AppStorage(GameOptions.Key.sideTray) private var sideTray = true
    @AppStorage(GameOptions.Key.sideTrayRight) private var sideTrayRight = false
    @AppStorage(GameOptions.Key.sideTrayOpener) private var sideTrayOpener = SideTrayOpener.handle
    @AppStorage(GameOptions.Key.sideBySide) private var sideBySide = false
    @AppStorage(ScreenParts.key) private var screenParts = ""
    @State private var editLayout = false

    var body: some View {
        Form {
            Section {
                Toggle(isOn: $battleTray) {
                    info("Battle tray", "The battle menu along the bottom, up for the whole battle: the party, Back and Switch, and the commands, spells and targets to tap, with enemies listed by name. The on-screen pad steps aside while it's up. Swipe down the small bar at its top to put it away; the tab with the arrow brings it back. Not shown with a controller.")
                }
                if battleTray {
                    // under Battle tray, set in to show it belongs to it
                    Toggle(isOn: $battleMinimal) {
                        info("Minimal between turns", "The battle tray drops once an action is chosen and rises on the next turn. In between, the game's own windows are hidden too, so you see the whole battle, with only the party's names, HP, MP, ATB and barriers small in the bottom-right corner. For the on-screen pad, tap the small bar at the bottom. With auto battle on, the tray stays up all battle.")
                    }
                    .padding(.leading, 20)
                }
            }

            Section {
                NavigationLink { GameScreenWayView(way: .single) } label: { Text("What shows over the game") }
            } footer: {
                Text("Enemy names and HP, the party's information, and more.")
            }

            Section {
                Toggle(isOn: $sideTray) {
                    info("Side tray", "Swipe in from the edge, or tap the small handle or the round button, for a tray over the side of the game. In battle it shows each enemy's weaknesses and what can be stolen or dropped; outside battle, what can be missed here and the map, with Extras on a second tab. The status panel's buttons (Save, Load, Speed and the rest) sit at its bottom. Swipe it back or tap the game to close it.")
                }
                if sideTray {
                    Toggle(isOn: $sideTrayRight) {
                        info("On the right side", "The side tray opens from the right edge of the screen instead of the left. Its handle or round button changes sides with it.")
                    }
                    .padding(.leading, 20)
                    Picker(selection: $sideTrayOpener) {
                        ForEach(SideTrayOpener.allCases) { Text($0.label).tag($0) }
                    } label: {
                        info("Open with", "Handle: a small handle at the edge of the screen. Round button: a button you can put anywhere on the screen and resize. A swipe in from the edge opens the side tray either way.")
                    }
                    .padding(.leading, 20)
                    if sideTrayOpener == .button {
                        Button("Place the button…") { editLayout = true }
                            .disabled(sideBySide || !ScreenParts(screenParts).shows(.handle, .single))
                            .padding(.leading, 20)
                    }
                }
            } footer: {
                Text("Held sideways with Side by side off, with the game on the whole screen.")
            }
        }
        .navigationTitle("Single Screen Mode")
        .fullScreenCover(isPresented: $editLayout) { PadLayoutEditor() }
    }
}

/// Settings › Controls: the on-screen pad and game controllers.
struct ControlsSettingsView: View {
    @AppStorage(TouchPadMode.key) private var touchPadMode = TouchPadMode.auto
    @AppStorage(DpadStyle.key) private var dpadStyle = DpadStyle.ring
    @State private var showButtons = false
    @State private var editLayout = false
    @AppStorage(HotkeyMap.key) private var hotkeys = ""
    @AppStorage(GameOptions.Key.alwaysRun) private var alwaysRun = false
    @AppStorage(GameOptions.Key.autofire) private var autofire = false
    @AppStorage(GameOptions.Key.rumble) private var rumble = 0

    var body: some View {
        Form {
            Section {
                Picker(selection: $touchPadMode) {
                    ForEach(TouchPadMode.allCases) { Text($0.label).tag($0) }
                } label: {
                    info("On-screen pad", "A connected game controller plays the game either way; the on-screen pad and any controller work together.")
                }
                Button("Buttons shown…") { showButtons = true }
                HStack {
                    Button("Size and layout…") { editLayout = true }
                    Spacer()
                    InfoButton(title: "Size and layout", text: "Drag the pad's buttons where you want them and set their size. The layout is kept for each way you hold the \(Device.name), for each side with Side by side, and for playing on a TV.")
                }
                .buttonStyle(.borderless)
                Picker(selection: $dpadStyle) {
                    ForEach(DpadStyle.allCases) { Text($0.label).tag($0) }
                } label: {
                    info("D-pad style", "What the on-screen D-pad looks like: a ring, a cross, or four separate buttons. It works the same in each: slide your thumb to change direction, and between two directions for a diagonal.")
                }
            } header: {
                Text("On-screen pad")
            }

            Section {
                NavigationLink { HotkeysView() } label: {
                    LabeledContent {
                        let count = HotkeyMap(json: hotkeys).buttons.count
                        Text(count == 0 ? "None" : "\(count) set")
                    } label: {
                        info("Controller hotkeys", "One button of a game controller each for speed, slow motion, random battles, Battle+, auto battle, saving and loading a state, and the side tray. The game no longer gets a button used here.")
                    }
                }
            } header: {
                Text("Game controller")
            }

            Section {
                Toggle(isOn: $alwaysRun) {
                    info("Always run", "Moving runs, and holding the run button walks. Applies the next time the game starts.")
                }
                Toggle(isOn: $autofire) {
                    info("Hold OK to repeat in battles", "In battle, keeping OK held presses it about five times a second. Applies the next time the game starts.")
                }
                Picker(selection: $rumble) {
                    Text("Off").tag(0)
                    Text("Light").tag(1)
                    Text("Strong").tag(2)
                } label: {
                    info("Rumble", "The \(Device.name) vibrates for quakes in the field and hits in battle. Applies the next time the game starts.")
                }
            } header: {
                Text("In the game")
            }
        }
        .navigationTitle("Controls")
        .sheet(isPresented: $showButtons) { ButtonsShownView() }
        .fullScreenCover(isPresented: $editLayout) { PadLayoutEditor() }
    }
}

/// Settings › Sound.
struct SoundSettingsView: View {
    @AppStorage(GameOptions.Key.ownVolumes) private var ownVolumes = false
    @AppStorage(GameOptions.Key.musicVolume) private var musicVolume = 100
    @AppStorage(GameOptions.Key.sfxVolume) private var sfxVolume = 100

    var body: some View {
        Form {
            Section {
                Toggle(isOn: $ownVolumes) {
                    info("Set the volumes here", "Off: the game's own Config menu sets the volumes. On: set music and sound effects here. Sound effects go up to 400% for quiet speakers; loud peaks are held back instead of crackling. Applies the next time the game starts.")
                }
                if ownVolumes {
                    volume("Music", $musicVolume, upTo: 100)
                    volume("Sound effects", $sfxVolume, upTo: 400)
                }
            }
        }
        .navigationTitle("Sound")
    }
}

/// Settings › Saves: Steam Cloud, and picking up where the game was left.
struct SavesSettingsView: View {
    @ObservedObject var model: AppModel
    @AppStorage(ResumeState.key) private var resumeState = true

    var body: some View {
        Form {
            Section {
                Toggle(isOn: $resumeState) {
                    info("Pick up where you left off", "When FF7Recomp leaves the screen (Home, the app switcher, locking the \(Device.name)), the game makes a save state. If iOS closes the app while it's away, the main page shows where you were, with Continue. Quitting from the game's ✕ deletes it.")
                }
            }

            SteamCloudSavesSection(cloud: model.cloud, steam: model.steam)
        }
        .navigationTitle("Saves")
    }
}

/// Settings › Achievements: Steam and RetroAchievements.
struct AchievementsSettingsView: View {
    @ObservedObject var model: AppModel

    var body: some View {
        Form {
            SteamAchievementsSection(steam: model.steam)
            RetroAchievementsSection(ra: model.ra)
        }
        .navigationTitle("Achievements")
    }
}

/// Settings › Game files.
struct GameFilesSettingsView: View {
    @ObservedObject var model: AppModel
    @State private var confirmRemove = false

    var body: some View {
        Form {
            Section {
                LabeledContent("Files", value: model.hasFiles ? "Here" : "Not here")
                LabeledContent("Game build", value: model.hasGameCode ? SettingsView.builtText : "Not built")
                Button("Game files…") { model.showSetup() }
                Button("Remove game files", role: .destructive) { confirmRemove = true }
                    .disabled(model.filesState == .missing)
            }
        }
        .navigationTitle("Game files")
        .confirmationDialog("Remove the game files?", isPresented: $confirmRemove, titleVisibility: .visible) {
            Button("Remove game files", role: .destructive) { model.removeFiles() }
        } message: {
            Text("ff7_en.exe and the data folder are deleted from this \(Device.name). Mods, saves and save states are kept.")
        }
    }
}

/// Settings › Help: the logs and reporting a problem.
struct HelpSettingsView: View {
    @AppStorage("ff7.fpsStats") private var fpsStats = false
    @State private var reporting = false

    var body: some View {
        Form {
            Section {
                Button { reporting = true } label: {
                    Label("Report a problem", systemImage: "exclamationmark.bubble")
                }
                HStack {
                    LogShareButton()
                    Spacer()
                    InfoButton(title: "Share logs", text: "Packs the game's logs, this \(Device.name)'s model and iOS version, and your mods into a zip: attach it to a report on GitHub. Nothing is sent unless you share it. The logs are also in Files › On My iPhone › FF7Recomp › Logs.")
                }
                .buttonStyle(.borderless)
                Toggle(isOn: $fpsStats) {
                    info("Performance stats", "Adds the frame rate and the game's CPU time per frame to the log every 5 seconds, from the next time the game starts.")
                }
            }
        }
        .navigationTitle("Help")
        .sheet(isPresented: $reporting) { ReportView() }
    }
}

/// Settings › About.
struct AboutSettingsView: View {
    @ObservedObject var model: AppModel

    var body: some View {
        Form {
            Section {
                LabeledContent("Version", value: model.engineVersion)
            } footer: {
                Text("Sideload only. You need your own Steam copy of FINAL FANTASY VII. Not affiliated with Square Enix.")
            }
        }
        .navigationTitle("About")
    }
}

#if FF7_ONDEVICE_BUILDER
/// Settings › Get Updates in Your App Store: FF7Recomp's repo for SideStore, AltStore, FlareStore.
struct UpdatesSettingsView: View {
    var body: some View {
        Form {
            Section {
                RepoButtons()
            } footer: {
                Text("Adds FF7Recomp's repo to your app store, so it shows each new FF7Recomp and installs it over this one. Your game files, saves and mods stay; when an update changes the engine, FF7Recomp asks you to build the game again.")
            }
        }
        .navigationTitle("Get Updates")
    }
}
#endif

/// A setting's name with its ⓘ: tap it for what the setting does.
struct SettingInfo: View {
    let title: String, text: String
    init(_ title: String, _ text: String) { self.title = title; self.text = text }
    var body: some View {
        HStack(spacing: 6) {
            Text(title)
            InfoButton(title: title, text: text)
        }
    }
}

private func info(_ title: String, _ text: String) -> some View { SettingInfo(title, text) }

private func volume(_ name: String, _ value: Binding<Int>, upTo top: Int) -> some View {
    LabeledContent(name) {
        HStack {
            Slider(value: Binding(get: { Double(value.wrappedValue) }, set: { value.wrappedValue = Int($0.rounded()) }),
                   in: 0...Double(top), step: 5)
                .frame(maxWidth: 180)
            Text("\(value.wrappedValue)%")
                .monospacedDigit()
                .lineLimit(1)
                .fixedSize()
                .frame(minWidth: 48, alignment: .trailing)
        }
    }
}
