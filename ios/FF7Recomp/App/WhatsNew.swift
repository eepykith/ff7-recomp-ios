import SwiftUI

/// What's New: after an update (FF7Recomp installed over an older one), the main menu shows once
/// what this version brings. A new install gets the welcome screen instead and never this.
///
/// Each release adds its own entry to `notes`, keyed by CFBundleShortVersionString; a version
/// with no entry shows nothing.
enum WhatsNew {
    struct Point: Identifiable {
        let symbol: String
        let tint: Color
        let title: String
        let detail: String
        var id: String { title }
    }

    static let notes: [String: [Point]] = [
        "1.4": [
            Point(symbol: "shield.lefthalf.filled", tint: .indigo, title: "Battle Tactics",
                  detail: "Auto battle has five stances now: Attack only, Aggressive, Balanced, Defensive, and Auto, which picks for you. Set one for the party or for each character, on the Extras tab under Auto battle."),
            Point(symbol: "cross.vial.fill", tint: .orange, title: "Item Use",
                  detail: "Choose when auto battle may use items, and how many of each it always keeps."),
            Point(symbol: "list.bullet.rectangle.fill", tint: .teal, title: "See what's coming",
                  detail: "The actions waiting to start show in one line on the status panel and in the battle tray, with auto battle's reason beside its choice."),
            Point(symbol: "figure.run", tint: .green, title: "A Run button",
                  detail: "In Single Screen Mode, tap the running figure beside 📖 and the party tries to get away until the battle ends. Tap it again to stop."),
            Point(symbol: "pause.circle.fill", tint: .blue, title: "Start stays in battle",
                  detail: "Start, which pauses the battle, stays on screen while the battle tray is up. The buttons move aside when the game shows a move's name."),
            Point(symbol: "sidebar.left", tint: .cyan, title: "A button for the side tray",
                  detail: "In Single Screen Mode, a round button can open the side tray instead of the handle, anywhere on the screen. Settings › Single Screen Mode › Open with."),
            Point(symbol: "number", tint: .red, title: "Enemy HP and MP in numbers",
                  detail: "The enemies' details, on the status panel and in the side tray, show how much HP and MP each enemy has left, without Sense."),
            Point(symbol: "hand.tap.fill", tint: .yellow, title: "Tap anywhere to stop the reels",
                  detail: "In Single Screen Mode, the whole screen is OK while the slot reels of Tifa's or Cait Sith's Limits run."),
            Point(symbol: "textformat.size", tint: .purple, title: "Less over the picture",
                  detail: "The names, HP and bars drawn over the game are smaller, so you see more of the battle."),
            Point(symbol: "music.note", tint: .pink, title: "Music after a paused save",
                  detail: "A save state taken while a battle was paused plays its music again when you resume."),
            Point(symbol: "wrench.and.screwdriver.fill", tint: .gray, title: "Party fix",
                  detail: "After somebody is blown out of the battle, the panel shows the right character's turn and picks the right one."),
        ],
        "1.3.1": [
            Point(symbol: "wrench.and.screwdriver.fill", tint: .green, title: "Auto battle fix",
                  detail: "Auto battle no longer stops and waits when a Limit gauge fills just as Attack is being chosen. It uses the Limit."),
        ],
        "1.3": [
            Point(symbol: "paintpalette.fill", tint: .purple, title: "A Remastered look",
                  detail: "The status panel and the trays look like the game's own windows now, in your window colours. For Classic, or the new Refined, go to Settings › Status panel › Panel style."),
            Point(symbol: "house.fill", tint: .cyan, title: "A new main page",
                  detail: "See your party, the place and your play time, and go straight back with Continue. Mods, Saves, Achievements and the guide are one tap away."),
            Point(symbol: "play.circle.fill", tint: .green, title: "Auto battle",
                  detail: "The party attacks and uses its Limits by itself. Switch it on in the Extras tab or the side tray; your own presses always come first."),
            Point(symbol: "mappin.and.ellipse", tint: .orange, title: "Where to go next",
                  detail: "The world map marks every place and names those you've visited, and a yellow marker shows where the story goes on. Settings › Status panel › Story markers turns it off."),
            Point(symbol: "rectangle.bottomhalf.inset.filled", tint: .blue, title: "Minimal between turns",
                  detail: "Settings › Single Screen Mode: the battle tray and the game's battle windows go away while nobody is choosing, so you see the whole battle."),
            Point(symbol: "slider.horizontal.below.rectangle", tint: .teal, title: "Choose what shows over the game",
                  detail: "Settings › Game screen: switch the game's battle windows, enemy HP, party information and more on or off, for each way to play. Enemy HP moved there too."),
            Point(symbol: "link", tint: .pink, title: "Your materia, slot by slot",
                  detail: "The Materia tab shows weapon and armor slots with their links. Tap a materia for its level, spells and partner."),
            Point(symbol: "gearshape.fill", tint: .indigo, title: "Settings in pages",
                  detail: "A short menu, with a page for each group. Appearance is under Display now, and Pick up where you left off under Saves."),
            Point(symbol: "wrench.and.screwdriver.fill", tint: .gray, title: "Fixes",
                  detail: "The D-pad staying pressed after a battle tap, the camera after loading a save state taken in battle, a crash at a movie, and more."),
        ],
        "1.2": [
            Point(symbol: "sparkles", tint: .green, title: "Enemy Skill alerts",
                  detail: "With E.Skill materia in your party, a note says when an enemy has a skill you don't know yet, and the status panel marks it. Extras › Enemy Skills lists all 24."),
            Point(symbol: "map.fill", tint: .blue, title: "More on the area map",
                  detail: "Floors above and below show faint, with ladders marked. Hidden finds glow gold, and what you've taken leaves the map."),
            Point(symbol: "gamecontroller.fill", tint: .indigo, title: "Controller hotkeys",
                  detail: "Settings › Controls › Controller hotkeys gives a button to speed, random battles, Battle+, save states and the side tray."),
            Point(symbol: "dpad.fill", tint: .orange, title: "D-pad styles",
                  detail: "Settings › Controls › D-pad style draws the on-screen D-pad as a ring, a cross or four buttons."),
            Point(symbol: "arrow.uturn.backward.circle.fill", tint: .teal, title: "A cleaner way back in",
                  detail: "After Continue where you left off, one screen covers the logos and the load until you're back."),
            Point(symbol: "forward.fill", tint: .pink, title: "3× on or off",
                  detail: "Settings › Game boosters › Speed button can now switch straight between normal speed and 3×."),
            Point(symbol: "wrench.and.screwdriver.fill", tint: .gray, title: "Fixes",
                  detail: "Battle gauges that stayed frozen, music after loading a save state taken in battle, New Threat 1.5 at the Yuffie fight, and more."),
        ],
        "1.1.1": [
            Point(symbol: "wrench.and.screwdriver.fill", tint: .green, title: "TV mode and battle music fixes",
                  detail: "The TV no longer stays black, and picking up where you left off in a battle now brings the battle music back."),
        ],
        "1.1": [
            Point(symbol: "tv.fill", tint: .pink, title: "Play on your TV",
                  detail: "Turn on Screen Mirroring (or plug in a cable) and the game plays on the TV, while your device shows the status panel full screen with the touch pad at its sides."),
            Point(symbol: "arrow.uturn.backward.circle.fill", tint: .green, title: "Pick up where you left off",
                  detail: "If iOS closes FF7Recomp while it's in the background, Play offers to continue right where you were, a few seconds after the logos."),
            Point(symbol: "map.fill", tint: .blue, title: "A map of where you are",
                  detail: "In towns and dungeons the Auto and Map tabs show the place's own map, with you on it: exits and where they lead, items and save points."),
            Point(symbol: "location.north.circle.fill", tint: .orange, title: "World map close-up",
                  detail: "The world map follows the party up close. Tap it for the whole world."),
            Point(symbol: "rectangle.bottomhalf.inset.filled", tint: .accentColor, title: "The battle tray stays up",
                  detail: "It no longer rises and drops between turns. Outlines show whose turn it is (green), whose ATB is filling (gold) and who has a command waiting (red)."),
            Point(symbol: "exclamationmark.bubble.fill", tint: .red, title: "Report a problem in two taps",
                  detail: "Settings › Help › Report a Problem, or ✕ during the game. Sign in to GitHub once, in a card over the game; after that, what you write and the logs are sent straight away."),
            Point(symbol: "camera.filters", tint: .purple, title: "Sharpen",
                  detail: "Settings › Display › Sharpen makes small details crisper, without halos."),
            Point(symbol: "square.stack.3d.down.right.fill", tint: .teal, title: "Save states that last",
                  detail: "States you save from now on still load after an update. One made by an older version says so instead of stopping the game."),
            Point(symbol: "gamecontroller.fill", tint: .indigo, title: "Game Mode",
                  detail: "iOS now treats FF7Recomp as a game: Game Mode turns on while you play, for steadier frames and less lag from controllers and AirPods."),
        ],
    ]

    /// The last version whose What's New was shown (or skipped, on a new install).
    static let seenKey = "ff7.whatsNewSeen"

    static var version: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
    }

    /// This version's points, when they haven't been shown yet and the app was set up before
    /// (an update). -FF7WhatsNew (debug builds) shows the newest entry every time.
    static var pending: (version: String, points: [Point])? {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-FF7WhatsNew"),
           let newest = notes.keys.max(by: { $0.compare($1, options: .numeric) == .orderedAscending }),
           let points = notes[newest] {
            return (newest, points)
        }
        #endif
        guard AppModel.filesConfirmed,
              UserDefaults.standard.string(forKey: seenKey) != version,
              let points = notes[version] else { return nil }
        return (version, points)
    }

    static func markSeen() {
        UserDefaults.standard.set(version, forKey: seenKey)
    }
}

/// The What's New sheet over the main menu.
struct WhatsNewView: View {
    let version: String
    let points: [WhatsNew.Point]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("What's New in \(version)")
                        .font(.largeTitle.bold())
                        .padding(.top, 36)
                    ForEach(points) { p in
                        FeatureRow(symbol: p.symbol, tint: p.tint, title: p.title, detail: p.detail)
                    }
                    Link(destination: URL(string: "https://github.com/eepykith/ff7-recomp-ios/releases/tag/v\(version)")!) {
                        Label("All the release notes", systemImage: "arrow.up.right.square")
                    }
                    .padding(.top, 4)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
                .frame(maxWidth: 640, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
            .safeAreaInset(edge: .bottom) {
                Button {
                    dismiss()
                } label: {
                    Text("Continue")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .padding(.horizontal, 24)
                .padding(.bottom, 12)
                .frame(maxWidth: 640)
            }
        }
    }
}

/// A point on the welcome or What's New screen: a coloured symbol, a title and a line or two.
struct FeatureRow: View {
    let symbol: String
    let tint: Color
    let title: String
    let detail: String
    /// The detail's colour (on a coloured ground, grey is hard to read).
    var soft: Color = .secondary

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: symbol)
                .font(.title2)
                .foregroundStyle(tint)
                .frame(width: 30)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.headline)
                Text(detail).font(.subheadline).foregroundStyle(soft)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
