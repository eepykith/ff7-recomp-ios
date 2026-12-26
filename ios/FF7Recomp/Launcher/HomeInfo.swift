import Foundation
import Observation

/// Where the player is in the game, for the home screen's window: the place the app was left at
/// (ResumeState), else the newest of the game's own saves, as its load screen tells them.
struct HomeGame: Equatable {
    struct Member: Codable, Equatable {
        var id = -1, name = "", lv = 0, hp = 0, mhp = 0
    }
    /// The app was left here: Continue picks up at this very spot. Else a save, which the game's
    /// own Continue loads.
    var resumes = false
    var place = ""
    var seconds = 0
    /// nil: not known (left with an FF7Recomp that didn't keep it).
    var gil: Int?
    var party: [Member] = []
    /// The game's windows as this game has them (Remaster.gameColors' order); empty: not known.
    var colors: [UInt32] = []
    var date = Date.distantPast
}

/// The game's own saves, save00.ff7 to save09.ff7 (Files › FF7Recomp › Saves), each with 15 places.
enum GameSaves {
    private static let headerSize = 9, slotSize = 0x10F4, slots = 15

    static var folder: URL { AppPaths.documents.appendingPathComponent(UserFolders.saves, isDirectory: true) }

    /// The last save made: the newest file's, at the place its header says the game's cursor waits.
    static func newest(in folder: URL = GameSaves.folder) -> HomeGame? {
        let files = (0..<10).compactMap { n -> (url: URL, date: Date)? in
            let url = folder.appendingPathComponent("save0\(n).ff7")
            guard let date = try? url.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate else { return nil }
            return (url, date)
        }
        for f in files.sorted(by: { $0.date > $1.date }) {
            if let data = try? Data(contentsOf: f.url), var game = newest(in: data) {
                game.date = f.date
                return game
            }
        }
        return nil
    }

    /// The last save in one file. The header: a magic number, the place the game saved to last, then
    /// a bit for each place in use.
    static func newest(in file: Data) -> HomeGame? {
        let b = [UInt8](file)
        guard b.count >= headerSize + slotSize, b[0..<4].elementsEqual([0x71, 0x73, 0x27, 0x06]) else { return nil }
        let last = Int(b[4])
        if last < slots, let game = slot(last, of: b) { return game }
        return (0..<slots).compactMap { slot($0, of: b) }.max { $0.seconds < $1.seconds }
    }

    private static func slot(_ n: Int, of b: [UInt8]) -> HomeGame? {
        let at = headerSize + n * slotSize
        guard at + slotSize <= b.count else { return nil }
        func u16(_ o: Int) -> Int { Int(b[at + o]) | Int(b[at + o + 1]) << 8 }
        func u32(_ o: Int) -> Int { u16(o) | u16(o + 2) << 16 }
        // an empty place is all zeroes: no checksum, and nobody at level 0
        guard u32(0) != 0, b[at + 4] > 0 else { return nil }
        // the characters: 9 records of 0x84 bytes from 0x54, by the number each starts with
        let party = (0..<3).compactMap { p -> HomeGame.Member? in
            let id = Int(b[at + 5 + p])
            guard id != 0xFF else { return nil }
            guard let r = (0..<9).map({ 0x54 + $0 * 0x84 }).first(where: { Int(b[at + $0]) == id }) else {
                return p == 0 ? .init(id: id, name: text(b[(at + 8)..<(at + 0x18)]), lv: Int(b[at + 4]), hp: u16(0x18), mhp: u16(0x1A)) : nil
            }
            return .init(id: id, name: text(b[(at + r + 0x10)..<(at + r + 0x1C)]), lv: Int(b[at + r + 1]), hp: u16(r + 0x2C), mhp: u16(r + 0x38))
        }
        let colors = (0..<4).map { c in (0..<3).reduce(UInt32(0)) { $0 << 8 | UInt32(b[at + 0x48 + c * 3 + $1]) } }
        return HomeGame(place: text(b[(at + 0x28)..<(at + 0x48)]), seconds: u32(0x24), gil: u32(0x20), party: party,
                        colors: colors.contains { $0 != 0 } ? colors : [])
    }

    /// The game's letters: ASCII less 0x20 up to 0x5E, then its font's accented ones; 0xFF ends the text.
    static func text(_ bytes: ArraySlice<UInt8>) -> String {
        var out = ""
        for c in bytes {
            if c == 0xFF { break }
            if c <= 0x5E { out.unicodeScalars.append(Unicode.Scalar(c + 0x20)) }
            else if c >= 0x60, c < 0xC0 { let l = high[Int(c) - 0x60]; if l != "\0" { out.append(l) } }
        }
        return out.trimmingCharacters(in: .whitespaces)
    }

    /// 0x60 to 0xBF, as the engine's ff7_text_utf8.h has them; \0 where the font has none.
    private static let high: [Character] = Array(
        "ÄÁÇÉÑÖÜáàâäãåçéè" + "êëíìîïñóòôöõúùûü" + "\0°¢£ÙÛ¶ß®©™´¨≠ÆØ" + "∞±≤≥¥µ∂ΣΠπ\0ªºΩæø" + "¿¡¬√ƒ≈∆«»…\0ÀÃÕŒœ" + "–—“”‘’÷◊ÿŸ\0\0‹›\0\0")
}

/// Who was in the party where the app was left, kept beside the resume state (whose own header has
/// only the place and the time).
struct ResumeParty: Codable {
    var seconds = 0, gil = 0
    var party: [HomeGame.Member] = []
    var colors: [UInt32] = []

    static func file(_ paths: AppPaths) -> URL { paths.root.appendingPathComponent("resume-party.json") }

    /// As the app leaves the screen (GameHostView.saveResumeState).
    static func keep(_ s: CompanionSnapshot, paths: AppPaths = .standard) {
        let party = s.party.filter { $0.id >= 0 }.map { HomeGame.Member(id: $0.id, name: $0.name, lv: $0.lv, hp: $0.hp, mhp: $0.mhp) }
        try? JSONEncoder().encode(ResumeParty(seconds: s.time, gil: s.gil, party: party, colors: s.wc)).write(to: file(paths), options: .atomic)
    }

    /// Nil unless it was kept with this state (the same play time).
    static func of(_ info: ResumeState.Info, paths: AppPaths) -> ResumeParty? {
        guard let data = try? Data(contentsOf: file(paths)), let p = try? JSONDecoder().decode(ResumeParty.self, from: data),
              abs(p.seconds - Int(info.playSeconds)) <= 5 else { return nil }
        return p
    }
}

/// What the home screen tells about the game and the mods, read when it opens and when the player
/// comes back to it.
@MainActor @Observable final class HomeInfo {
    private(set) var game: HomeGame?
    /// The home screen has looked: nil above means there is no save, not that it isn't known yet.
    private(set) var known = false
    private(set) var modsOn = 0
    private(set) var profile = ModProfiles.defaultName

    func refresh(_ paths: AppPaths) async {
        let found = await Task.detached(priority: .userInitiated) { Self.read(paths) }.value
        if game != found.game { game = found.game }
        if modsOn != found.modsOn { modsOn = found.modsOn }
        if profile != found.profile { profile = found.profile }
        if !known { known = true }
    }

    nonisolated private static func read(_ paths: AppPaths) -> (game: HomeGame?, modsOn: Int, profile: String) {
        var game = GameSaves.newest()
        if ResumeState.enabled, let info = ResumeState.info(paths) {
            let kept = ResumeParty.of(info, paths: paths)
            game = HomeGame(resumes: true, place: info.location, seconds: Int(info.playSeconds), gil: kept?.gil, party: kept?.party ?? [],
                            colors: kept?.colors.count == 4 ? kept?.colors ?? [] : game?.colors ?? [], date: info.savedAt)
        }
        let mods = (try? Data(contentsOf: paths.modProfile)).flatMap { try? ModProfileXML.parse($0) }?.mods ?? []
        let on = mods.filter { $0.enabled && FileManager.default.fileExists(atPath: paths.mods.appendingPathComponent($0.path).path) }
        return (game, on.count, ModProfiles(paths: paths).active)
    }
}
