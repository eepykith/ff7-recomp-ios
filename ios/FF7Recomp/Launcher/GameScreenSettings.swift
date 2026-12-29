import SwiftUI

// Settings › Game screen: what lies over the game's picture, chosen for each way to play.

extension PlayWay {
    var title: String {
        switch self {
        case .upright: "Upright with the status panel"
        case .beside: "Side by side"
        case .single: "Single Screen Mode"
        case .tv: "On a TV"
        }
    }
    var detail: String {
        switch self {
        case .upright: "The game on top, the status panel under it."
        case .beside: "Held sideways, with the status panel beside the game."
        case .single: "Held sideways, with the game on the whole screen."
        case .tv: "The game on the TV, the status panel on this screen."
        }
    }
}

extension ScreenPart {
    var title: String {
        switch self {
        case .windows: "Game's battle windows"
        case .enemies: "Enemy names and HP"
        case .party: "Party information"
        case .handle: "Side tray handle"
        case .skills: "Enemy Skill notes"
        case .awards: "Achievement banners"
        }
    }
    /// On its outline in the picture.
    var spot: String {
        switch self {
        case .windows: "Windows"
        case .enemies: "Enemies"
        case .party: "Party"
        case .handle: "Handle"
        case .skills: "Skills"
        case .awards: "Achievements"
        }
    }
}

/// Settings › Game screen: the ways to play, each as it looks now, and a page for each.
struct GameScreenSettingsView: View {
    @StateObject private var setup = GameScreenSetup()
    @AppStorage(GameOptions.Key.sideBySide) private var sideBySide = false
    @AppStorage(GameOptions.Key.battleTray) private var battleTray = true
    @AppStorage(GameOptions.Key.battleMinimal) private var battleMinimal = false

    var body: some View {
        List {
            Section {
                ForEach(setup.ways) { way in
                    NavigationLink { GameScreenWayView(way: way) } label: { row(way) }
                }
            } footer: {
                Text("Choose what lies over the game while you play. The status panel and the trays show most of it too, so you can leave the picture as bare as you like.")
            }
        }
        .navigationTitle("Game screen")
        .gameScreenSetup(setup)
    }

    private func row(_ way: PlayWay) -> some View {
        HStack(spacing: 14) {
            // the same room for each, whatever its shape
            GameScreenPreview(way: way, parts: setup.parts, window: setup.window, hingeOpen: setup.hingeOpen, colors: setup.colors)
                .frame(width: 116, height: 84)
            VStack(alignment: .leading, spacing: 3) {
                Text(way.title).font(.headline)
                Text(summary(way)).font(.footnote).foregroundStyle(.secondary)
                if (way == .single && sideBySide) || (way == .beside && !sideBySide) {
                    Text("Not in use now").font(.footnote.weight(.semibold)).foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }

    /// What lies over a battle in it: "Enemies and party".
    private func summary(_ way: PlayWay) -> String {
        let windows = setup.parts.shows(.windows, way)
        let party = setup.parts.shows(.party, way) && (way == .single ? battleTray && battleMinimal : !windows)
        let on = (windows ? ["the game's windows"] : []) + (setup.parts.shows(.enemies, way) ? ["enemies"] : []) + (party ? ["party"] : [])
        guard !on.isEmpty else { return "Nothing over the battle" }
        let text = on.formatted(.list(type: .and))
        return text.prefix(1).uppercased() + text.dropFirst()
    }
}

/// One way to play: how a battle looks in it, and a switch for each thing over the picture.
struct GameScreenWayView: View {
    let way: PlayWay
    @StateObject private var setup = GameScreenSetup()
    @AppStorage(GameOptions.Key.battleTray) private var battleTray = true
    @AppStorage(GameOptions.Key.battleMinimal) private var battleMinimal = false
    @AppStorage(GameOptions.Key.battleHudAlways) private var battleHudAlways = false
    @AppStorage(GameOptions.Key.sideTray) private var sideTray = true
    @AppStorage(GameOptions.Key.sideBySide) private var sideBySide = false
    @AppStorage(GameOptions.Key.sideTrayOpener) private var sideTrayOpener = SideTrayOpener.handle
    @AppStorage(EnemySkills.alertsKey) private var eskillAlerts = true
    /// The banner just switched on, shown in the picture for a moment.
    @State private var banner: ScreenPart?

    var body: some View {
        Form {
            Section {
                GameScreenPreview(way: way, parts: setup.parts, window: setup.window, hingeOpen: setup.hingeOpen, colors: setup.colors,
                                  onTap: { flip($0) }, banner: banner)
                    // on a short screen the switches still show under it
                    .frame(maxWidth: .infinity, maxHeight: min(way == .upright ? 430 : 300, setup.window.height * 0.6))
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                    .accessibilityHidden(true)      // the switches say the same
            } footer: {
                Text("\(way.detail)\nTap a part of the picture to switch it on or off.")
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
            }

            Section {
                if way != .single {
                    toggle(.windows, "The game's own windows at the bottom of the picture: the party's HP, MP, Limit and Time, and the commands. The status panel has all of it, so with this off you see the whole battle and pick commands on the panel. The windows come back for anything the panel can't show, such as slot reels, and while another tab or the guide is open.")
                }
                toggle(.enemies, way == .single
                       ? "Each enemy's name and HP bar over the battle in the top-left corner, while the battle tray is up (\"Grunt A\", \"Grunt B\" for twins). The one you're targeting turns gold."
                       : "Each enemy's name and HP bar over the battle in the top-left corner (\"Grunt A\", \"Grunt B\" for twins). The one you're targeting turns gold. The status panel has them too, at its top.")
                if way == .single && setup.parts.shows(.enemies, way) {
                    // under Enemy names and HP, set in to show it belongs to it
                    Toggle(isOn: $battleHudAlways) {
                        SettingInfo("All battle long", "Enemy names and HP stay up for the whole battle, not only while the battle tray is up: between turns, with the tray put away, with a controller, and with the battle tray off.")
                    }
                    .padding(.leading, 20)
                }
                toggle(.party, "Each member's HP, MP, ATB and barriers, small in the bottom-right corner of the picture, or in a row under it where the picture is small.")
                    .disabled(!partyCounts)
            } header: {
                Text("In battle")
            } footer: {
                if let partyNote { Text(partyNote) }
            }

            Section {
                if way == .single {
                    toggle(.handle, title: sideTrayOpener == .button ? "Side tray button" : nil,
                           (sideTrayOpener == .button ? "The round button that opens the side tray. With this off, a swipe in from the tray's edge still opens it. The button"
                                                      : "The small handle at the edge of the screen. With this off, a swipe in from that edge still opens the side tray. The handle")
                           + " also glows while something in this part of the story can be missed, so you won't see that.")
                        .disabled(!sideTray)
                }
                toggle(.skills, "A note at the start of a battle when an enemy has an Enemy Skill your party can still learn.")
                    .disabled(!eskillAlerts)
                toggle(.awards, "A banner at the top of the picture when you unlock an achievement. With this off you still get the achievement.")
            } header: {
                Text("Also over the game")
            } footer: {
                if !eskillAlerts { Text("Enemy Skill alerts are off in Settings › Status panel.") }
            }

            if way == .single && sideBySide {
                Section { } footer: { Text("Side by side is on, so the game isn't played this way now. It's in Settings › Status panel.") }
            } else if way == .beside && !sideBySide {
                Section { } footer: { Text("Side by side is off, so the game isn't played this way now. It's in Settings › Status panel.") }
            }
        }
        .navigationTitle(way.title)
        .navigationBarTitleDisplayMode(.inline)
        .gameScreenSetup(setup)
    }

    /// Whether there is a place for the party's status: the game's own windows have it, and in Single
    /// Screen Mode the battle tray, unless it drops between turns.
    private var partyCounts: Bool { way == .single ? battleTray && battleMinimal : !setup.parts.shows(.windows, way) }

    private var partyNote: String? {
        if partyCounts { return nil }
        return way == .single ? "Party information shows while the battle tray is down: turn on Battle tray and Minimal between turns in Settings › Single Screen Mode."
                              : "Party information takes the place of the game's battle windows, so it shows when they're off."
    }

    private func toggle(_ part: ScreenPart, title: String? = nil, _ about: String) -> some View {
        Toggle(isOn: Binding(get: { setup.parts.shows(part, way) }, set: { _ in flip(part) })) {
            SettingInfo(title ?? part.title, about)
        }
    }

    private func flip(_ part: ScreenPart) {
        let on = !setup.parts.shows(part, way)
        withAnimation(.easeInOut(duration: 0.25)) { setup.set(part, way, on) }
        guard part == .skills || part == .awards else { return }
        withAnimation(on ? .spring(duration: 0.4) : .easeIn(duration: 0.3)) { banner = on ? part : nil }
        guard on else { return }
        Task {
            try? await Task.sleep(for: .seconds(2.5))
            withAnimation(.easeIn(duration: 0.3)) { if banner == part { banner = nil } }
        }
    }
}

/// What both pages need: the choices, this device's screen, and the colours of the game's windows.
@MainActor final class GameScreenSetup: ObservableObject {
    @Published fileprivate(set) var parts = GameScreenSetup.read()
    @Published fileprivate(set) var window = CGSize(width: 669, height: 951)
    @Published fileprivate(set) var hingeOpen: Bool?
    @Published fileprivate(set) var colors: [UInt32] = []

    /// The ways this device can be played: upright only an iPhone Duo and an iPad.
    var ways: [PlayWay] {
        PlayWay.allCases.filter { $0 != .upright || hingeOpen != nil || PlayOrientation.allowsPortrait(window, hingeOpen: nil) }
    }

    fileprivate func set(_ part: ScreenPart, _ way: PlayWay, _ on: Bool) {
        parts.set(part, way, on)
        UserDefaults.standard.set(parts.text, forKey: ScreenParts.key)
    }

    fileprivate func reload() {
        let now = Self.read()
        if now != parts { parts = now }
    }

    private static func read() -> ScreenParts {
        let d = UserDefaults.standard
        return ScreenParts(d.string(forKey: ScreenParts.key) ?? "", minimal: d.bool(forKey: GameOptions.Key.panelMinimal),
                           enemyHP: d.object(forKey: GameOptions.Key.battleHud) as? Bool ?? true)
    }
}

private extension View {
    /// Keeps `setup` to the screen the page is on.
    func gameScreenSetup(_ setup: GameScreenSetup) -> some View {
        background {
            GeometryReader { g in
                Color.clear
                    .onAppear { setup.window = g.size }
                    .onChange(of: g.size) { _, size in setup.window = size }
            }
            .ignoresSafeArea()
        }
        .watchHinge { if setup.hingeOpen != $0 { setup.hingeOpen = $0 } }
        .onAppear { setup.reload() }       // back from a way's page
        .task {
            let found = await Task.detached { GameSaves.newest()?.colors ?? [] }.value
            if found.count == 4 { setup.colors = found }
        }
    }
}
