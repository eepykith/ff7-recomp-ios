import SwiftUI

struct SettingsView: View {
    @ObservedObject var model: AppModel
    @State private var confirmRemove = false
    @AppStorage(TouchPadMode.key) private var touchPadMode = TouchPadMode.auto
    @AppStorage(LauncherAppearance.key) private var appearance = LauncherAppearance.system
    @State private var showButtons = false
    @State private var editLayout = false
    @AppStorage("ff7.fpsStats") private var fpsStats = false
    @AppStorage("screenReflection") private var screenReflection = true
    @AppStorage("reflectionStrength") private var reflectionStrength = 1.5
    @AppStorage("screenGlow") private var screenGlow = false
    @AppStorage(GameOptions.Key.stretch) private var stretch = false
    @AppStorage(GameOptions.Key.screenFilter) private var screenFilter = ScreenFilter.off
    @AppStorage(GameOptions.Key.hdr) private var hdr = false
    @AppStorage(GameOptions.Key.lighting) private var lighting = false
    @AppStorage(GameOptions.Key.lightingOffInBattle) private var lightingOffInBattle = false
    @AppStorage(GameOptions.Key.shadowDetail) private var shadowDetail = 4096
    @AppStorage(GameOptions.Key.catchUp) private var catchUp = true
    @AppStorage(Missables.enabledKey) private var missables = true
    @AppStorage(BattleMenuView.handKey) private var battleHand = true
    @AppStorage(GameOptions.Key.alwaysRun) private var alwaysRun = false
    @AppStorage(GameOptions.Key.autofire) private var autofire = false
    @AppStorage(GameOptions.Key.rumble) private var rumble = 0
    @AppStorage(GameOptions.Key.ownVolumes) private var ownVolumes = false
    @AppStorage(GameOptions.Key.musicVolume) private var musicVolume = 100
    @AppStorage(GameOptions.Key.sfxVolume) private var sfxVolume = 100

    var body: some View {
        Form {
            Section {
                Picker("Appearance", selection: $appearance) {
                    ForEach(LauncherAppearance.allCases) { Text($0.label).tag($0) }
                }
                .pickerStyle(.segmented)
            } header: {
                Text("Appearance")
            } footer: {
                Text("System follows your \(Device.name)'s light or dark setting.")
            }

            Section {
                Picker("Picture", selection: $model.aspect) {
                    ForEach(AspectMode.allCases) { Text($0.label).tag($0) }
                }
                Picker("Frame rate", selection: $model.frameRate) {
                    ForEach(FrameRate.allCases) { Text($0.label).tag($0) }
                }
                Toggle("Keep normal speed", isOn: $catchUp)
                Toggle("Stretch to fill", isOn: $stretch)
                Toggle("Advanced lighting", isOn: $lighting)
                if lighting {
                    Toggle("Off in battles", isOn: $lightingOffInBattle)
                    Picker("Shadow detail", selection: $shadowDetail) {
                        Text("High").tag(4096)
                        Text("Medium").tag(2048)
                        Text("Low").tag(1024)
                    }
                }
                Picker("Screen filter", selection: $screenFilter) {
                    ForEach(ScreenFilter.allCases) { Text($0.label).tag($0) }
                }
                .onChange(of: screenFilter) { _, f in ff7_ios_set_screen_filter(Int32(f.rawValue)) }
                Toggle("HDR highlights", isOn: $hdr)
                Toggle("Screen glow", isOn: $screenGlow)
                Toggle("Screen reflection", isOn: $screenReflection)
                if screenReflection {
                    LabeledContent("Reflection strength") {
                        Slider(value: $reflectionStrength, in: 0.1...2.0)
                            .frame(maxWidth: 180)
                        Text("\(Int((reflectionStrength * 100).rounded()))%")
                            .monospacedDigit()
                            .lineLimit(1)
                            .fixedSize()
                            .frame(minWidth: 48, alignment: .trailing)
                    }
                }
            } header: {
                Text("Display")
            } footer: {
                Text(model.aspect.detail + " " + model.frameRate.detail + " Both apply the next time the game starts. Keep normal speed: when the \(Device.name) can't draw every frame in time (a heavy spell, a warm phone at 120 FPS), a few frames are skipped so the game doesn't slow down; it never skips while it keeps up. Stretch to fill: in 16:9 the picture is widened to the whole screen, on its side, with no bars; in 4:3 the game also draws into the black bands it keeps at the top and bottom, so the picture meets the screen glow; held upright with the status panel, the picture is widened to the screen's sides. Advanced lighting is FFNx's real-time lighting and shadows: it looks better and works the GPU harder; Off in battles keeps it for the field and the world map. Shadow detail: Medium and Low draw softer shadows for less GPU work and heat. Screen filter: CRT draws scanlines, a fine RGB mask and darker corners like an old TV; Scanlines draws the lines alone; LCD grid outlines each of the game's pixels like a handheld's screen. HDR highlights: the brightest light in the game, such as spells, Mako, fire and flashes, goes brighter than white on the \(Device.name)'s screen; the rest of the picture stays as it is. It applies the next time the game starts and uses a little more battery. Screen glow fills the black bars beside the picture with its blurred colours. Screen reflection shows a soft mirror of the game below it on an iPhone Duo held upright, open or half-folded, and on an iPad held upright, or sideways in 16:9, where the picture then keeps to the top; its strength sets how bright it is. Screen filter, glow and reflection change right away.")
            }

            Section {
                Toggle("Missable warnings", isOn: $missables)
                Toggle("Hand cursor in battle commands", isOn: $battleHand)
            } header: {
                Text("Status panel")
            } footer: {
                Text("When the story reaches a place with things you can't get later, a gold strip on the status panel says how many; tap it for the list. It opens by itself the first time. No spoilers: it only names places you're already in. In battle, the Auto tab shows the commands on each turn, and the game's cursor is a gold outline there; the hand points at it too when it's on. The status panel shows on an iPhone Duo held upright and on an iPad.")
            }

            Section {
                Picker("On-screen pad", selection: $touchPadMode) {
                    ForEach(TouchPadMode.allCases) { Text($0.label).tag($0) }
                }
                Button("Buttons shown…") { showButtons = true }
                Button("Size and layout…") { editLayout = true }
                Toggle("Always run", isOn: $alwaysRun)
                Toggle("Hold OK to repeat in battles", isOn: $autofire)
                Picker("Rumble", selection: $rumble) {
                    Text("Off").tag(0)
                    Text("Light").tag(1)
                    Text("Strong").tag(2)
                }
            } header: {
                Text("Controls")
            } footer: {
                Text("A connected game controller plays the game either way; the on-screen pad and any controller work together. Size and layout is kept for each way you hold the \(Device.name). Always run: moving runs, and holding the run button walks. Hold OK to repeat: in battle, keeping OK held presses it about five times a second. Rumble: the iPhone vibrates for quakes in the field and hits in battle. These apply the next time the game starts.")
            }

            Section {
                Toggle("Set the volumes here", isOn: $ownVolumes)
                if ownVolumes {
                    volume("Music", $musicVolume, upTo: 100)
                    volume("Sound effects", $sfxVolume, upTo: 400)
                }
            } header: {
                Text("Sound")
            } footer: {
                Text("Off: the game's own Config menu sets the volumes. Sound effects go up to 400% for quiet speakers; loud peaks are held back instead of crackling. Applies the next time the game starts.")
            }

            Section {
                NavigationLink("Game boosters") { GameBoostersView() }
            } footer: {
                Text("Speed, random battles, Battle+, EXP, AP and Gil after battle, and Save anywhere.")
            }

            Section {
                NavigationLink { AchievementsSettingsView(model: model) } label: {
                    AchievementsStatusRow(steam: model.steam, ra: model.ra)
                }
                NavigationLink { SavesSettingsView(model: model) } label: {
                    SavesStatusRow(cloud: model.cloud)
                }
            } footer: {
                Text("Achievements: Steam and RetroAchievements. Saves: sync with Steam Cloud.")
            }

            Section("Game files") {
                LabeledContent("Files", value: model.hasFiles ? "Here" : "Not here")
                LabeledContent("Game build", value: model.hasGameCode ? "Built in" : "Not built")
                Button("Game files…") { model.showSetup() }
                Button("Remove game files", role: .destructive) { confirmRemove = true }
                    .disabled(model.filesState == .missing)
            }

            Section {
                LogShareButton()
                Toggle("Performance stats", isOn: $fpsStats)
                Link(destination: LogBundle.reportURL()) {
                    Label("Report a problem", systemImage: "exclamationmark.bubble")
                }
            } header: {
                Text("Help")
            } footer: {
                Text("Share logs packs the game's logs, this \(Device.name)'s model and iOS version, and your mods into a zip: attach it to a report on GitHub. Nothing is sent unless you share it. The logs are also in Files › On My iPhone › FF7Recomp › Logs. Performance stats adds the frame rate and the game's CPU time per frame to the log every 5 seconds, from the next time the game starts.")
            }

            Section("About") {
                LabeledContent("Version", value: model.engineVersion)
                Text("Sideload only. You need your own Steam copy of FINAL FANTASY VII. Not affiliated with Square Enix.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Settings")
        .sheet(isPresented: $showButtons) { ButtonsShownView() }
        .fullScreenCover(isPresented: $editLayout) { PadLayoutEditor() }
        .confirmationDialog("Remove the game files?", isPresented: $confirmRemove, titleVisibility: .visible) {
            Button("Remove game files", role: .destructive) { model.removeFiles() }
        } message: {
            Text("ff7_en.exe and the data folder are deleted from this \(Device.name). Mods, saves and save states are kept.")
        }
    }
}

/// Settings > Share logs: zips the logs (LogBundle) and opens the share sheet.
extension SettingsView {
    func volume(_ name: String, _ value: Binding<Int>, upTo top: Int) -> some View {
        LabeledContent(name) {
            Slider(value: Binding(get: { Double(value.wrappedValue) }, set: { value.wrappedValue = Int($0.rounded()) }),
                   in: 0...Double(top), step: 5)
                .frame(maxWidth: 180)
            Text("\(value.wrappedValue)%")
                .monospacedDigit()
                .frame(width: 48, alignment: .trailing)
        }
    }
}

struct LogShareButton: View {
    var title = "Share logs"
    @State private var zip: URL?
    @State private var error: String?

    var body: some View {
        Button {
            do { zip = try LogBundle.makeZip() } catch { self.error = error.localizedDescription }
        } label: {
            Label(title, systemImage: "square.and.arrow.up")
        }
        .sheet(item: $zip) { url in
            ShareSheet(items: [url]).ignoresSafeArea()
        }
        .alert("Couldn't pack the logs", isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } })) {
            Button("OK", role: .cancel) {}
        } message: { Text(error ?? "") }
    }
}

extension URL: @retroactive Identifiable { public var id: String { absoluteString } }

/// The system share sheet (AirDrop, Save to Files, Mail, Messages, ...).
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}

/// Settings > Buttons shown: which parts of the on-screen pad are drawn. A hidden button still
/// works on a game controller.
struct ButtonsShownView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(PadSettings.shownKey) private var hiddenList = ""

    var body: some View {
        let shown = PadSettings.shown(hiddenList)
        NavigationStack {
            List {
                Section {
                    ForEach(PadElement.allCases) { el in
                        Toggle(el.label, isOn: Binding {
                            shown.contains(el)
                        } set: { on in
                            var s = shown
                            if on { s.insert(el) } else { s.remove(el) }
                            hiddenList = PadSettings.hiddenList(s)
                        })
                    }
                } footer: {
                    Text("Hidden buttons still work on a game controller.")
                }
            }
            .navigationTitle("Buttons shown")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Show all") { hiddenList = "" }.disabled(hiddenList.isEmpty)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

/// Settings' Achievements row: what's signed in.
private struct AchievementsStatusRow: View {
    @ObservedObject var steam: SteamAchievements
    @ObservedObject var ra: RetroAchievements
    var body: some View {
        let on = [steam.signedIn ? "Steam" : nil, ra.signedIn ? "RetroAchievements" : nil].compactMap { $0 }
        LabeledContent("Achievements", value: on.isEmpty ? "Off" : on.joined(separator: ", "))
    }
}

/// Settings' Saves row: where the saves sync.
private struct SavesStatusRow: View {
    @ObservedObject var cloud: SteamCloudSaves
    var body: some View {
        LabeledContent("Saves", value: cloud.active ? "Steam Cloud" : "This \(Device.name) only")
    }
}
