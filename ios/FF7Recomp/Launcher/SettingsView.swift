import SwiftUI

/// Settings: a page for each group (SettingsPages.swift), with what's in it under its name.
struct SettingsView: View {
    @ObservedObject var model: AppModel
    @AppStorage(GameOptions.Key.sideBySide) private var sideBySide = false

    var body: some View {
        List {
            Section {
                NavigationLink { UserGuideView() } label: {
                    SettingsRow("User guide", "Every feature, with a search", "book")
                }
            }

            Section {
                NavigationLink { DisplaySettingsView(model: model) } label: {
                    SettingsRow("Display", "Picture, frame rate, filters, appearance", "sparkles.tv")
                }
                NavigationLink { GameScreenSettingsView() } label: {
                    SettingsRow("Game screen", "What shows over the game, for each way to play", "slider.horizontal.below.rectangle")
                }
                NavigationLink { StatusPanelSettingsView() } label: {
                    SettingsRow("Status panel", "Side by side, style, alerts, markers", "rectangle.split.2x1")
                }
                if !sideBySide {
                    NavigationLink { SingleScreenSettingsView() } label: {
                        SettingsRow("Single Screen Mode", "Battle tray, side tray", "rectangle.landscape.rotate")
                    }
                }
                NavigationLink { ControlsSettingsView() } label: {
                    SettingsRow("Controls", "On-screen pad, controller hotkeys, rumble", "gamecontroller")
                }
                NavigationLink { SoundSettingsView() } label: {
                    SettingsRow("Sound", "Music and sound effect volume", "speaker.wave.2")
                }
            }

            Section {
                NavigationLink { GameBoostersView() } label: {
                    SettingsRow("Game boosters", "Speed, random battles, EXP, AP, Gil", "hare")
                }
                NavigationLink { SavesSettingsView(model: model) } label: {
                    SavesStatusRow(cloud: model.cloud)
                }
                NavigationLink { AchievementsSettingsView(model: model) } label: {
                    AchievementsStatusRow(steam: model.steam, ra: model.ra)
                }
            }

            Section {
                NavigationLink { GameFilesSettingsView(model: model) } label: {
                    SettingsRow("Game files", "Check, build or remove the game", "externaldrive")
                }
                #if FF7_ONDEVICE_BUILDER
                NavigationLink { UpdatesSettingsView() } label: {
                    SettingsRow("Get Updates in Your App Store", "SideStore, AltStore, FlareStore", "arrow.down.app")
                }
                #endif
                NavigationLink { HelpSettingsView() } label: {
                    SettingsRow("Help", "Report a problem, share logs", "questionmark.circle")
                }
                NavigationLink { AboutSettingsView(model: model) } label: {
                    SettingsRow("About", "Version \(model.engineVersion)", "info.circle")
                }
            }
        }
        .navigationTitle("Settings")
    }

    #if FF7_ONDEVICE_BUILDER
    static var builtText: String { "Built on this \(Device.name)" }
    #else
    static var builtText: String { "Built in" }
    #endif
}

/// A page's row in Settings: its icon, its name, and what's in it or how it's set.
private struct SettingsRow: View {
    let title: String, detail: String, symbol: String

    init(_ title: String, _ detail: String, _ symbol: String) {
        self.title = title
        self.detail = detail
        self.symbol = symbol
    }

    var body: some View {
        Label {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                Text(detail).font(.footnote).foregroundStyle(.secondary)
            }
        } icon: {
            Image(systemName: symbol)
        }
    }
}

/// A small ⓘ beside a setting; tapping it shows what the setting does in a popover, in place of
/// a long explanation under the section.
struct InfoButton: View {
    let title: String
    let text: String
    @State private var shown = false

    var body: some View {
        Button { shown = true } label: {
            Image(systemName: "info.circle")
                .imageScale(.medium)
                .foregroundStyle(.tint)
        }
        .buttonStyle(.borderless)
        .accessibilityLabel("About \(title)")
        .popover(isPresented: $shown) {
            VStack(alignment: .leading, spacing: 8) {
                Text(title).font(.headline)
                Text(text).font(.subheadline)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding()
            .frame(width: 320)
            .presentationCompactAdaptation(.popover)
        }
    }
}

/// Settings > Share logs: zips the logs (LogBundle) and opens the share sheet.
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
        SettingsRow("Achievements", on.isEmpty ? "Steam and RetroAchievements: signed out" : "Signed in to " + on.joined(separator: " and "), "trophy")
    }
}

/// Settings' Saves row: where the saves sync.
private struct SavesStatusRow: View {
    @ObservedObject var cloud: SteamCloudSaves
    var body: some View {
        SettingsRow("Saves", cloud.active ? "Synced with Steam Cloud" : "On this \(Device.name) only", "tray.full")
    }
}
