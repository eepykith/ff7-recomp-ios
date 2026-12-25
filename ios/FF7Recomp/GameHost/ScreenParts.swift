import Foundation

/// A way to play: what lies over the game's picture is chosen for each (Settings › Game screen).
enum PlayWay: String, CaseIterable, Identifiable {
    /// Held upright, the status panel under the picture (an iPhone Duo, an iPad).
    case upright
    /// Held sideways, the status panel beside the picture.
    case beside
    /// Held sideways, the game on the whole screen: the trays instead of the panel.
    case single
    /// The game on a TV, the panel on this screen.
    case tv

    var id: String { rawValue }

    /// The parts there are to choose from.
    var parts: [ScreenPart] {
        self == .single ? [.enemies, .party, .handle, .skills, .awards] : [.windows, .enemies, .party, .skills, .awards]
    }
}

/// Something over the game's picture that can be left off.
enum ScreenPart: String, CaseIterable {
    /// The game's own battle windows. Off, they are back for what the panel can't show (PanelWindows).
    case windows
    /// The enemies' names and HP, top left (BattleHud).
    case enemies
    /// The party's HP, MP, ATB and barriers, small (PartyHud, PartyRow): only where the game's own
    /// windows, which have them, are off the picture.
    case party
    /// The side tray's grab handle; a swipe in from the edge opens the tray without it.
    case handle
    /// "Enemy Skill to learn", as a battle starts.
    case skills
    /// "Achievement unlocked".
    case awards
}

/// What shows over the picture in each way to play. Only what the player chose is kept, so the rest
/// follows the switches there were before.
struct ScreenParts: Equatable {
    static let key = "ff7.screenParts"

    private var chosen: [String: Bool] = [:]
    /// Minimal battle windows (GameOptions.Key.panelMinimal), one switch for every way with a panel.
    private let minimal: Bool
    /// Single Screen Mode's Enemy HP (GameOptions.Key.battleHud).
    private let enemyHP: Bool

    /// `text`: "tv.party=0 upright.windows=0".
    init(_ text: String = "", minimal: Bool = false, enemyHP: Bool = true) {
        self.minimal = minimal
        self.enemyHP = enemyHP
        for word in text.split(separator: " ") {
            let half = word.split(separator: "=")
            if half.count == 2 { chosen[String(half[0])] = half[1] == "1" }
        }
    }

    var text: String { chosen.sorted { $0.key < $1.key }.map { "\($0.key)=\($0.value ? 1 : 0)" }.joined(separator: " ") }

    func shows(_ part: ScreenPart, _ way: PlayWay) -> Bool {
        guard way.parts.contains(part) else { return false }
        if let on = chosen[Self.name(part, way)] { return on }
        switch part {
        case .windows: return !minimal
        // with the game's windows off the enemies' HP comes in their place, until told otherwise
        case .enemies: return way == .single ? enemyHP : !shows(.windows, way)
        case .party, .handle, .skills, .awards: return true
        }
    }

    mutating func set(_ part: ScreenPart, _ way: PlayWay, _ on: Bool) { chosen[Self.name(part, way)] = on }

    private static func name(_ part: ScreenPart, _ way: PlayWay) -> String { "\(way.rawValue).\(part.rawValue)" }
}
