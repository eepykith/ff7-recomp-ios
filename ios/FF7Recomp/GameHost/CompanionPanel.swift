import SwiftUI

/// The game's live state for the status panel (the companion screen), from the snapshot the game thread builds ten times a second, twenty in battle
/// (src/ffnx_port/companion.cpp, ff7_ios_companion_json).
struct CompanionSnapshot: Decodable, Equatable {
    struct Member: Decodable, Equatable {
        var name = "", id = -1, lv = 0, hp = 0, mhp = 1, mp = 0, mmp = 1, limit = 0, limlv = 1, atb = -1
        /// In battle: a command is chosen and waits its turn (ATB full, out of the game's ready line).
        var queued = false
        /// In battle: what is left of Barrier and MBarrier, 0...1 (0 without one).
        var barrier = 0.0, mbarrier = 0.0
        /// Auto battle: their own stance; nil: the party's.
        var own: AutoStance?
        /// In battle: the stance Auto has them in now.
        var now: AutoStance?
        /// Equipped weapon, armor and accessory names, and the materia in them.
        var wpn = "", arm = "", acc = ""
        var mat: [Materia] = []
        /// The weapon's eight slots, then the armor's (MateriaTab.swift); empty from an older engine.
        var slots: [Int] = []
    }
    /// An enemy on the battle screen, with what Sense would tell (the core's enemy_details).
    struct Enemy: Decodable, Equatable {
        var slot = 0, name = "", hp = 0, mhp = 1, lv = 0
        /// nil from a game built by an engine that doesn't send them.
        var mp: Int?, mmp: Int?
        var weak: [String] = [], absorb: [String] = [], void: [String] = [], half: [String] = []
        var steal: [String] = [], drop: [String] = [], morph = ""
        var immune: [String] = [], status: [String] = []
        /// Enemy Skills it has, one bit per skill (0 Frog Song .. 23 Pandora's Box): in its attack
        /// list, and only on its Manipulate list.
        var esk = 0, eskm = 0
    }
    /// An inventory line: name, count, and whether it is equipment (weapon, armor, accessory).
    struct Item: Decodable, Equatable, Hashable {
        var name = "", count = 0, gear = false
        init(from decoder: Decoder) throws {
            var c = try decoder.unkeyedContainer()   // ["Potion", 12, 0]
            name = try c.decode(String.self)
            count = try c.decode(Int.self)
            gear = (try? c.decode(Int.self)) == 1
        }
    }
    var ready = 0
    var mode = ""
    var loc = ""
    var gil = 0
    var time = 0
    var speed = 1
    var noenc = 0
    var bplus = 0
    /// Auto battle: the party fights by itself, by its stance (nil from an engine without stances).
    var auto = 0
    var stance: AutoStance?
    /// When it may use items (nil from an engine without the setting).
    var items: AutoItems?
    var cine = 0
    /// The Game Moment, the story's progress (savemap +0xBA4), for the missable warnings;
    /// -1 before a game is loaded.
    var gm = -1
    var party: [Member] = []
    var enemies: [Enemy] = []
    /// The inventory in the game's order, and the key items.
    var inv: [Item] = []
    var keys: [String] = []
    /// Enemy Skill materia: the skills' names from the game's text, and every E.Skill materia
    /// the player has (EnemySkills.swift).
    var esk = ESkills()
    /// The latest achievement unlocked this session (Steam's or the built-in set's): its number
    /// (0: none yet), name and points (0 for Steam's).
    var achseq = 0
    var ach = ""
    var achpts = 0
    /// The battle menu (battle only; `st` -1 while nobody is choosing).
    var bm = BattleMenuState()
    /// The colours of the game's windows, as set in its Config menu: 0xRRGGBB for the upper left, upper
    /// right, lower left and lower right corners (empty from an older engine).
    var wc: [UInt32] = []
    /// The world map: the party's place there now (only while on it), where it was last (from
    /// the savemap), and the vehicles, each ["buggy", x, z].
    var wx: Int?, wz: Int?
    /// Which map that is: 0 the surface, 2 under water, 3 the snowstorm on the Great Glacier.
    var wt = 0
    /// The world map's places this game has been to, from the save's own flags (WorldPlaces.swift).
    var been: [String] = []
    /// The party holds the Key to the Ancients (nil: the engine doesn't say).
    var akey: Int?
    var wlead: [Int] = []
    var veh: [Vehicle] = []
    /// The live area map in a field (AreaMap.swift; the core's areamap.cpp): its revision, the
    /// player [x, z, degrees] and the other characters [[x, z], ...].
    var map: AreaLive?
    struct AreaLive: Decodable, Equatable {
        var rev = 0
        /// the field's name in the game's files
        var id: String?
        var p: [Int]?
        /// the level (walkmesh piece) the player stands on, when the core knows it
        var lv: Int?
        var a: [[Int]]?
        /// shapes (by their place in the geometry) not there now: taken, or their line switched off
        var off: [Int]?
        /// taken with the model still shown: an opened chest, drawn as an outline
        var open: [Int]?
        /// items that are not where the geometry has them (a body that fell elsewhere): [shape, x, z, level]
        var at: [[Int]]?
    }
    struct Vehicle: Decodable, Equatable {
        var kind = "", x = 0, z = 0
        init(from decoder: Decoder) throws {
            var c = try decoder.unkeyedContainer()   // ["highwind", 123456, 98765]
            kind = try c.decode(String.self)
            x = try c.decode(Int.self)
            z = try c.decode(Int.self)
        }
    }
    /// Extras: slow motion (percent, 0 off), the speed as the game shows it ("2", "1.5"), the
    /// save's counters and the date points ([name, points] for Aerith, Tifa, Yuffie, Barret).
    var slow = 0
    var speedx = ""
    var stats = Stats()
    var love: [DatePoints] = []
    struct Stats: Decodable, Equatable {
        var battles = 0, escapes = 0, kills = 0, races = 0, countdown = 0
        init() {}
        private enum CodingKeys: String, CodingKey { case battles, escapes, kills, races, countdown }
        init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            battles = try c.decodeIfPresent(Int.self, forKey: .battles) ?? 0
            escapes = try c.decodeIfPresent(Int.self, forKey: .escapes) ?? 0
            kills = try c.decodeIfPresent(Int.self, forKey: .kills) ?? 0
            races = try c.decodeIfPresent(Int.self, forKey: .races) ?? 0
            countdown = try c.decodeIfPresent(Int.self, forKey: .countdown) ?? 0
        }
    }
    struct DatePoints: Decodable, Equatable {
        var name = "", points = 0
        init(from decoder: Decoder) throws {
            var c = try decoder.unkeyedContainer()   // ["Aerith", 50]
            name = try c.decode(String.self)
            points = try c.decode(Int.self)
        }
    }
    /// Where to put the party on the map: now, or on its last visit.
    var you: (x: Int, z: Int)? {
        // the snowstorm's map counts from its own corner: on the world map that is the Great Glacier
        if wx != nil, wt == 3, let g = WorldPlaces.of("glacier") { return (g.x, g.z) }
        if let x = wx, let z = wz { return (x, z) }
        return wlead.count == 2 ? (wlead[0], wlead[1]) : nil
    }

    static let empty = CompanionSnapshot()

    /// The current snapshot, or `empty` before a game is under way (title screen) or when no
    /// game is linked (the launcher-only target).
    static func read() -> CompanionSnapshot {
        guard let s = SnapshotCache.shared.read(ff7_ios_companion_json) else { return .empty }
        AreaMapModel.shared.note(s)
        WorldVisits.shared.visit(s)
        return s
    }
}

/// The last snapshot, decoded. The trays, the panel and the rest each read the state for themselves,
/// more often between them than the game thread makes a new one: the same text isn't decoded again.
final class SnapshotCache: @unchecked Sendable {
    static let shared = SnapshotCache()
    private let lock = NSLock()
    // a long battle inventory (320 items) alone can pass 10 KB
    private var buffer = [CChar](repeating: 0, count: 65536)
    private var last = Data()
    private var snapshot = CompanionSnapshot.empty
    /// How often it was decoded (tests).
    private(set) var decoded = 0

    /// `source` writes the text and gives its length (ff7_ios_companion_json); nil when there is none.
    func read(_ source: (UnsafeMutablePointer<CChar>?, Int32) -> Int32) -> CompanionSnapshot? {
        lock.lock(); defer { lock.unlock() }
        let n = min(Int(source(&buffer, Int32(buffer.count))), buffer.count)
        guard n > 0 else { return nil }
        let same = n == last.count && last.withUnsafeBytes { memcmp($0.baseAddress!, buffer, n) == 0 }
        if !same {
            last = Data(bytes: buffer, count: n)
            snapshot = (try? JSONDecoder().decode(CompanionSnapshot.self, from: last)) ?? .empty
            decoded += 1
        }
        return snapshot
    }
}

extension CompanionSnapshot.Member {
    private enum CodingKeys: String, CodingKey { case name, id, lv, hp, mhp, mp, mmp, limit, limlv, atb, own, now, queued, bar, mbar, wpn, arm, acc, mat, ws, `as` }
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? ""
        id = try c.decodeIfPresent(Int.self, forKey: .id) ?? -1
        lv = try c.decodeIfPresent(Int.self, forKey: .lv) ?? 0
        hp = try c.decodeIfPresent(Int.self, forKey: .hp) ?? 0
        mhp = max(1, try c.decodeIfPresent(Int.self, forKey: .mhp) ?? 1)
        mp = try c.decodeIfPresent(Int.self, forKey: .mp) ?? 0
        mmp = max(1, try c.decodeIfPresent(Int.self, forKey: .mmp) ?? 1)
        limit = try c.decodeIfPresent(Int.self, forKey: .limit) ?? 0
        limlv = try c.decodeIfPresent(Int.self, forKey: .limlv) ?? 1
        atb = try c.decodeIfPresent(Int.self, forKey: .atb) ?? -1
        own = (try? c.decodeIfPresent(Int.self, forKey: .own)).flatMap { AutoStance(rawValue: $0) }
        now = (try? c.decodeIfPresent(Int.self, forKey: .now)).flatMap { AutoStance(rawValue: $0) }
        queued = (try c.decodeIfPresent(Int.self, forKey: .queued) ?? 0) != 0
        barrier = min(1, Double(try c.decodeIfPresent(Int.self, forKey: .bar) ?? 0) / 254)
        mbarrier = min(1, Double(try c.decodeIfPresent(Int.self, forKey: .mbar) ?? 0) / 254)
        wpn = try c.decodeIfPresent(String.self, forKey: .wpn) ?? ""
        arm = try c.decodeIfPresent(String.self, forKey: .arm) ?? ""
        acc = try c.decodeIfPresent(String.self, forKey: .acc) ?? ""
        mat = (try? c.decodeIfPresent([CompanionSnapshot.Materia].self, forKey: .mat)) ?? []
        if let w = try? c.decodeIfPresent([Int].self, forKey: .ws), let a = try? c.decodeIfPresent([Int].self, forKey: .`as`),
           w.count == 8, a.count == 8 { slots = w + a }
    }
}

extension CompanionSnapshot.Enemy {
    private enum CodingKeys: String, CodingKey {
        case slot, name, hp, mhp, mp, mmp, lv, weak, absorb, void, half, steal, drop, morph, immune, status, esk, eskm
    }
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        slot = try c.decodeIfPresent(Int.self, forKey: .slot) ?? 0
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? ""
        hp = try c.decodeIfPresent(Int.self, forKey: .hp) ?? 0
        mhp = max(1, try c.decodeIfPresent(Int.self, forKey: .mhp) ?? 1)
        mp = try c.decodeIfPresent(Int.self, forKey: .mp)
        mmp = try c.decodeIfPresent(Int.self, forKey: .mmp)
        lv = try c.decodeIfPresent(Int.self, forKey: .lv) ?? 0
        func list(_ k: CodingKeys) -> [String] { (try? c.decodeIfPresent([String].self, forKey: k)) ?? [] }
        weak = list(.weak); absorb = list(.absorb); void = list(.void); half = list(.half)
        steal = list(.steal); drop = list(.drop); immune = list(.immune); status = list(.status)
        morph = try c.decodeIfPresent(String.self, forKey: .morph) ?? ""
        esk = try c.decodeIfPresent(Int.self, forKey: .esk) ?? 0
        eskm = try c.decodeIfPresent(Int.self, forKey: .eskm) ?? 0
    }
}

extension CompanionSnapshot {
    private enum CodingKeys: String, CodingKey {
        case ready, mode, loc, gil, time, speed, noenc, bplus, auto, stance, items, cine, gm, party, enemies, inv, keys, achseq, ach, achpts, bm
        case wx, wz, wt, been, akey, wlead, veh, slow, speedx, stats, love, map, esk, wc
    }
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        ready = try c.decodeIfPresent(Int.self, forKey: .ready) ?? 0
        mode = try c.decodeIfPresent(String.self, forKey: .mode) ?? ""
        loc = try c.decodeIfPresent(String.self, forKey: .loc) ?? ""
        gil = try c.decodeIfPresent(Int.self, forKey: .gil) ?? 0
        time = try c.decodeIfPresent(Int.self, forKey: .time) ?? 0
        speed = try c.decodeIfPresent(Int.self, forKey: .speed) ?? 1
        noenc = try c.decodeIfPresent(Int.self, forKey: .noenc) ?? 0
        bplus = try c.decodeIfPresent(Int.self, forKey: .bplus) ?? 0
        auto = (try? c.decodeIfPresent(Int.self, forKey: .auto)) ?? 0
        stance = (try? c.decodeIfPresent(Int.self, forKey: .stance)).flatMap { AutoStance(rawValue: $0) }
        items = (try? c.decodeIfPresent(Int.self, forKey: .items)).flatMap { AutoItems(rawValue: $0) }
        cine = try c.decodeIfPresent(Int.self, forKey: .cine) ?? 0
        gm = try c.decodeIfPresent(Int.self, forKey: .gm) ?? -1
        party = try c.decodeIfPresent([Member].self, forKey: .party) ?? []
        enemies = try c.decodeIfPresent([Enemy].self, forKey: .enemies) ?? []
        inv = (try? c.decodeIfPresent([Item].self, forKey: .inv)) ?? []
        keys = (try? c.decodeIfPresent([String].self, forKey: .keys)) ?? []
        esk = (try? c.decodeIfPresent(ESkills.self, forKey: .esk)) ?? ESkills()
        achseq = try c.decodeIfPresent(Int.self, forKey: .achseq) ?? 0
        ach = try c.decodeIfPresent(String.self, forKey: .ach) ?? ""
        achpts = try c.decodeIfPresent(Int.self, forKey: .achpts) ?? 0
        bm = (try? c.decodeIfPresent(BattleMenuState.self, forKey: .bm)) ?? BattleMenuState()
        wx = try c.decodeIfPresent(Int.self, forKey: .wx)
        wz = try c.decodeIfPresent(Int.self, forKey: .wz)
        wt = (try? c.decodeIfPresent(Int.self, forKey: .wt)) ?? 0
        been = (try? c.decodeIfPresent([String].self, forKey: .been)) ?? []
        akey = try? c.decodeIfPresent(Int.self, forKey: .akey)
        wlead = (try? c.decodeIfPresent([Int].self, forKey: .wlead)) ?? []
        veh = (try? c.decodeIfPresent([Vehicle].self, forKey: .veh)) ?? []
        slow = try c.decodeIfPresent(Int.self, forKey: .slow) ?? 0
        speedx = (try? c.decodeIfPresent(String.self, forKey: .speedx)) ?? ""
        stats = (try? c.decodeIfPresent(Stats.self, forKey: .stats)) ?? Stats()
        love = (try? c.decodeIfPresent([DatePoints].self, forKey: .love)) ?? []
        map = try? c.decodeIfPresent(AreaLive.self, forKey: .map)
        wc = (try? c.decodeIfPresent([UInt32].self, forKey: .wc)) ?? []
    }
}

/// An FF7 menu window: blue gradient (red for enemies, Limit pink), light border, rounded corners.
struct FF7Window: ViewModifier {
    var highlight: Color? = nil
    var enemy = false
    var limit = false
    static let blue = [Color(red: 0.17, green: 0.29, blue: 0.66), Color(red: 0.04, green: 0.10, blue: 0.31)]
    static let red = [Color(red: 0.66, green: 0.15, blue: 0.15), Color(red: 0.31, green: 0.04, blue: 0.06)]
    /// the game's Limit colours: its gauge's pink and magenta
    static let limitColors = [Color(red: 0.78, green: 0.22, blue: 0.62), Color(red: 0.33, green: 0.05, blue: 0.30)]
    /// What it is, which Refined tells apart: a window, the ground behind a group of buttons, or
    /// a button or row on one. Classic draws all three alike.
    enum Kind { case window, group, cell }
    var kind = Kind.window
    @Environment(\.refined) private var refined
    @Environment(\.remastered) private var remastered

    @ViewBuilder
    func body(content: Content) -> some View {
        if remastered { remaster(content) } else if refined { flat(content) } else { classic(content) }
    }

    @ViewBuilder
    private func remaster(_ content: Content) -> some View {
        let colors = limit ? Remaster.limitColors : enemy ? Remaster.foeColors : nil
        if kind == .cell {
            content.background { RemasterGround(kind: .cell, colors: colors, highlight: highlight.map { _ in Remaster.gold.opacity(0.2) }) }
        } else {
            content.modifier(RemasterWindow(kind: kind, colors: colors, highlight: highlight))
        }
    }

    private func flat(_ content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: kind == .cell ? Refined.cellCorner : Refined.corner)
        let fill: Color
        switch kind {
        case .window: fill = limit ? Refined.limitGround : enemy ? Refined.foeSurface : Refined.surface
        case .group: fill = limit ? Refined.limitGround : Refined.ground
        case .cell: fill = limit ? Refined.limitCell : enemy ? Refined.foe : Refined.raised
        }
        return content.background {
            shape.fill(fill)
            if let highlight { shape.fill(kind == .cell ? Refined.gold.opacity(0.12) : highlight) }
        }
    }

    private func classic(_ content: Content) -> some View {
        content
            .background {
                RoundedRectangle(cornerRadius: 7)
                    .fill(LinearGradient(colors: limit ? Self.limitColors : enemy ? Self.red : Self.blue,
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
                if let highlight {
                    RoundedRectangle(cornerRadius: 7).fill(highlight)
                }
            }
            .overlay {
                RoundedRectangle(cornerRadius: 7)
                    .strokeBorder(Color(red: 0.86, green: 0.86, blue: 0.94), lineWidth: 2)
            }
    }
}

extension View {
    func ff7Window(highlight: Color? = nil, enemy: Bool = false, limit: Bool = false, _ kind: FF7Window.Kind = .window) -> some View {
        modifier(FF7Window(highlight: highlight, enemy: enemy, limit: limit, kind: kind))
    }
}

/// The status panel: where the party is, play time and gil, and each member's HP / MP / Limit
/// (ATB in battle, with the enemies' HP on top). While a party member chooses in battle, the
/// party shrinks to a strip and the touch battle menu (BattleMenuView) takes the rest. Outside
/// battle, while the story is in a stretch with things that can be missed (Missables), a gold
/// strip under the header says how many; a tap shows the list in the party's place, and a
/// stretch seen for the first time opens it by itself once. Dims during cutscenes, as the
/// core's port's bottom screen does.
struct CompanionPanel: View {
    let state: CompanionSnapshot
    @Environment(\.remastered) private var remastered
    var reserveTrailing: CGFloat = 0      // room kept free at the top right (the quit and guide buttons)
    var reserveOutside = false            // side by side: the top window ends before the buttons, not under them
    @AppStorage(Missables.enabledKey) private var missablesOn = true
    @State private var missOpen = false
    @AppStorage(EnemySkills.alertsKey) private var eskillOn = true

    /// The missable stretch to show: not in battle, and only with the warnings on.
    private var stretch: Missables.Stretch? {
        missablesOn && state.mode != "battle" ? Missables.at(state.gm) : nil
    }

    @AppStorage(PanelTab.key) private var tab = PanelTab.auto
    /// Remastered: there is height for symbols on the tabs and a larger turn card.
    @State private var tall = false

    private var battle: Bool { state.mode == "battle" }

    var body: some View {
        VStack(spacing: 6) {
            if battle {
                enemies
            } else {
                header
            }
            PanelTabBar(tab: $tab, alert: tab != .auto && battle && state.bm.choosing, tall: tall)
            Group { switch tab {
            case .auto: auto
            case .enemies: enemyInfo
            case .materia: PanelMateria(party: state.party)
            case .items: PanelItems(items: state.inv)
            case .keys: PanelKeyItems(keys: state.keys)
            case .map:
                if AreaMapModel.shared.shows(state) { PanelAreaMap(state: state) } else { PanelWorldMap(state: state) }
            case .extras: PanelExtras(state: state)
            } }
            .windowOpens(tab)
        }
        .onGeometryChange(for: Bool.self) { $0.size.height >= 350 } action: { tall = $0 }
        .foregroundStyle(.white)
        .clipped()   // never drawn outside its place (over the picture or the buttons)
        .onAppear { noteStretch(stretch); Portraits.shared.load() }
        .onChange(of: stretch) { _, ms in noteStretch(ms) }
        .overlay {
            Color.black.opacity(state.cine == 1 ? 0.75 : 0)
                .animation(.easeInOut(duration: 0.8), value: state.cine)
                .allowsHitTesting(false)
        }
    }

    /// Auto: in battle, the commands on a party member's turn and the enemies (as Sense would
    /// tell them) in between; elsewhere the party, with the missable strip when the story is in
    /// such a stretch.
    @ViewBuilder
    private var auto: some View {
        if battle {
            if state.bm.choosing {
                GeometryReader { g in
                    VStack(spacing: 6) {
                        if state.bm.who < state.party.count {
                            // two rows only where the four commands still fit under them (not an iPhone SE)
                            turnStrip(slim: g.size.width < 280 && g.size.height >= 292)
                        } else {
                            partyStrips
                        }
                        BattleMenuView(menu: state.bm, party: state.party, enemies: state.enemies,
                                       pending: tall ? state : nil)     // lower panels need the room for the commands
                    }
                }
            } else {
                partyStrips
                PanelEnemyDetails(enemies: state.enemies, esk: state.esk, pending: state, numbers: true)
            }
        } else {
            if let ms = stretch {
                Self.missStrip(ms, open: $missOpen)
            }
            if let ms = stretch, missOpen {
                Self.missList(ms, open: $missOpen)
            } else if state.mode == "world" {
                PanelWorldMap(state: state)
            } else if state.mode == "field" && AreaMapModel.shared.shows(state) {
                PanelAreaMap(state: state)
            } else {
                ForEach(0..<3, id: \.self) { i in
                    member(i < state.party.count ? state.party[i] : nil)
                }
            }
        }
    }

    /// Enemy Info: the enemies as Sense would tell them, all through the battle.
    @ViewBuilder
    private var enemyInfo: some View {
        if battle {
            partyStrips
            PanelEnemyDetails(enemies: state.enemies, esk: state.esk, pending: state, numbers: true)
        } else {
            PanelNote(text: "In battle, each enemy's HP, weaknesses and what it can drop or be stolen show here. The Auto tab shows them too between turns, and the battle commands on each turn.")
        }
    }

    /// Whose turn it is, as Android's bottom screen has it: "Cloud's turn" with their HP and MP
    /// and this battle's Limit gauge, and the other two beside it (HP over MP; their ATB in gold around them, full when ready,
    /// a tap gives them the menu; red when their command waits its turn).
    private func turnStrip(slim: Bool) -> some View {
        let who = state.bm.who
        let me = state.party[who]
        let lim = state.bm.limit(who)
        // next up: a ready one first (gold, a tap gives them the menu), else the fullest ATB
        let others = (0..<min(3, state.party.count)).filter { $0 != who }
        let next = others.filter { !state.party[$0].queued }
            .max { (Self.ready(state.party[$0]) ? 70000 : state.party[$0].atb) < (Self.ready(state.party[$1]) ? 70000 : state.party[$1].atb) }
        return Looks { if slim {
            slimTurn(me, lim, others, next)
        } else {
            GeometryReader { g in
                classicTurn(me, lim, others, next, width: g.size.width)
            }
            .frame(height: 60)
        } } new: { RefinedTurnCard(state: state, others: others, next: next, slim: slim) } top: {
            RemasterTurnCard(state: state, others: others, next: next, slim: slim, height: 60)
        }
    }

    /// Classic's turn strip. On a panel narrower than its pieces need (Side by side, small
    /// iPhones) HP and MP go under the name, and the others' boxes give way, so nothing is cut off.
    private func classicTurn(_ me: CompanionSnapshot.Member, _ lim: Double, _ others: [Int], _ next: Int?, width: CGFloat) -> some View {
        let narrow = width < 380 && !others.isEmpty
        let name = Text("\(me.name)'s turn")
            .font(.system(size: 13, weight: .bold))
            .lineLimit(1).minimumScaleFactor(0.6)
        let hp = Text("HP \(me.hp)/\(me.mhp)").foregroundStyle(Self.levelColor(me.hp, me.mhp, .white))
        let mp = Text("MP \(me.mp)/\(me.mmp)").foregroundStyle(Self.levelColor(me.mp, me.mmp, Self.soft))
        return HStack(spacing: 8) {
            PortraitView(member: me, limitReady: lim >= 1)
            // the name over the Limit bar, and beside them HP over MP, both in full, as the
            // battle tray has them
            if narrow {
                VStack(alignment: .leading, spacing: 1) {
                    HStack(spacing: 6) {
                        name.layoutPriority(1)
                        LimitBar(fraction: lim).frame(minWidth: 14)
                            .accessibilityLabel(lim >= 1 ? "Limit ready" : "Limit \(Int(lim * 100)) percent")
                    }
                    VStack(alignment: .leading, spacing: 1) { hp; mp }
                        .font(.system(size: 11, weight: .semibold).monospacedDigit())
                        .lineLimit(1).minimumScaleFactor(0.7)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else { HStack(alignment: .center, spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    name
                    HStack(spacing: 6) {
                        Text(lim >= 1 ? "LIMIT!" : "Limit")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(lim >= 1 ? Self.gold : Self.soft)
                            .frame(width: 36, alignment: .leading)
                        LimitBar(fraction: lim)
                    }
                }
                .frame(maxWidth: .infinity)
                VStack(alignment: .trailing, spacing: 1) {
                    hp
                    mp
                }
                .font(.system(size: 11, weight: .semibold).monospacedDigit())
                .lineLimit(1).minimumScaleFactor(0.7)
                .fixedSize()
            }
            .frame(maxWidth: .infinity) }

            // the others, inside the same window (as Android's): face, name and HP, the ATB around them
            if !others.isEmpty { VStack(spacing: 2) {
                ForEach(others, id: \.self) { i in
                    let m = state.party[i]
                    HStack(spacing: 4) {
                        PortraitView(member: m, limitReady: state.bm.limit(i) >= 1)
                            .frame(maxHeight: narrow ? 22 : .infinity)      // a lone other's box is twice as high
                        // name and HP, then NEXT and MP: HP over MP, in full, as the tray has them
                        VStack(alignment: .leading, spacing: 0) {
                            HStack(alignment: .firstTextBaseline, spacing: 3) {
                                Text(m.name).font(.system(size: 10, weight: .bold)).foregroundStyle(Self.soft)
                                    .lineLimit(1).minimumScaleFactor(0.6)
                                Spacer(minLength: 1)
                                (narrow ? Text("\(m.hp)/\(m.mhp)") : Text("HP \(m.hp)/\(m.mhp)"))
                                    .font(.system(size: 9, weight: .semibold).monospacedDigit())
                                    .foregroundStyle(Self.levelColor(m.hp, m.mhp, .white))
                                    .lineLimit(1).minimumScaleFactor(0.7)
                            }
                            HStack(alignment: .firstTextBaseline, spacing: 3) {
                                if i == next {
                                    Text("NEXT").font(.system(size: 8, weight: .heavy)).foregroundStyle(Self.gold)
                                }
                                Spacer(minLength: 1)
                                Text("MP \(m.mp)/\(m.mmp)")
                                    .font(.system(size: 9, weight: .semibold).monospacedDigit())
                                    .foregroundStyle(Self.levelColor(m.mp, m.mmp, Self.soft))
                                    .lineLimit(1).minimumScaleFactor(0.7)
                            }
                        }
                    }
                    .padding(.horizontal, 3).padding(.vertical, 1)
                    .frame(maxHeight: .infinity)
                    .modifier(TurnSwitch(member: m, slot: i, next: i == next))
                }
            }
            .frame(width: narrow ? min(156, max(118, (width - 75) * 0.42)) : 156) }
        }
        .padding(.leading, 6).padding(.trailing, others.isEmpty ? 10 : 4).padding(.vertical, 5)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ff7Window(highlight: nil)
        .overlay { ActiveTurnGlow() }
    }

    /// Classic's turn strip on a narrow, tall enough panel (Side by side on the closed Duo): the member
    /// whose turn it is has the whole width, and the other two are in a row under them.
    private func slimTurn(_ me: CompanionSnapshot.Member, _ lim: Double, _ others: [Int], _ next: Int?) -> some View {
        VStack(spacing: 4) {
            HStack(spacing: 8) {
                PortraitView(member: me, limitReady: lim >= 1)
                VStack(alignment: .leading, spacing: 1) {
                    HStack(spacing: 6) {
                        Text("\(me.name)'s turn").font(.system(size: 13, weight: .bold))
                            .lineLimit(1).minimumScaleFactor(0.6).layoutPriority(1)
                        LimitBar(fraction: lim).frame(minWidth: 24)
                            .accessibilityLabel(lim >= 1 ? "Limit ready" : "Limit \(Int(lim * 100)) percent")
                    }
                    Group {
                        Text("HP \(me.hp)/\(me.mhp)").foregroundStyle(Self.levelColor(me.hp, me.mhp, .white))
                        Text("MP \(me.mp)/\(me.mmp)").foregroundStyle(Self.levelColor(me.mp, me.mmp, Self.soft))
                    }
                    .font(.system(size: 11, weight: .semibold).monospacedDigit())
                    .lineLimit(1).minimumScaleFactor(0.7)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.leading, 2).padding(.trailing, 6)
            .frame(height: 48)
            if !others.isEmpty {
                HStack(spacing: 4) { ForEach(others, id: \.self) { slimOther($0, next: $0 == next) } }
                    .frame(height: 38)
            }
        }
        .padding(.horizontal, 4).padding(.vertical, 5)
        .frame(maxWidth: .infinity)
        .ff7Window(highlight: nil)
        .overlay { ActiveTurnGlow() }
    }

    private func slimOther(_ i: Int, next: Bool) -> some View {
        let m = state.party[i]
        return HStack(spacing: 4) {
            PortraitView(member: m, limitReady: state.bm.limit(i) >= 1)
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text(m.name).font(.system(size: 10, weight: .bold)).foregroundStyle(Self.soft)
                        .lineLimit(1).minimumScaleFactor(0.6)
                    Spacer(minLength: 0)
                    if next { Text("NEXT").font(.system(size: 8, weight: .heavy)).foregroundStyle(Self.gold).fixedSize() }
                }
                Group {
                    Text("\(m.hp)/\(m.mhp)").foregroundStyle(Self.levelColor(m.hp, m.mhp, .white))
                        .accessibilityLabel("HP \(m.hp)/\(m.mhp)")
                    Text("MP \(m.mp)/\(m.mmp)").foregroundStyle(Self.levelColor(m.mp, m.mmp, Self.soft))
                }
                .font(.system(size: 9, weight: .semibold).monospacedDigit())
                .lineLimit(1).minimumScaleFactor(0.7)
            }
        }
        .padding(.horizontal, 3).padding(.vertical, 2)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .modifier(TurnSwitch(member: m, slot: i, next: next))
    }

    private var partyStrips: some View {
        HStack(spacing: 6) {
            ForEach(0..<3, id: \.self) { i in
                let m = i < state.party.count ? state.party[i] : nil
                let canSwitch = state.bm.choosing && i != state.bm.who && Self.ready(m)
                Self.strip(m, active: state.bm.choosing && i == state.bm.who, ready: canSwitch)
                    .contentShape(Rectangle())
                    .onTapGesture { if canSwitch { PanelTaps.tap(); BattleTap.switchTo(slot: i) } }
            }
        }
        .frame(height: 50)
    }

    /// A member whose ATB is full and who can act (HP left), with no command waiting yet.
    static func ready(_ m: CompanionSnapshot.Member?) -> Bool {
        guard let m else { return false }
        return m.hp > 0 && m.atb >= CompanionSnapshot.Member.full && !m.queued
    }

    /// A new stretch closes the list; one seen for the first time opens it once.
    private func noteStretch(_ ms: Missables.Stretch?) {
        guard let ms else { missOpen = false; return }
        missOpen = Missables.firstSeen(ms)
    }

    private static let gold = Color(red: 1, green: 0.82, blue: 0.29)

    /// The gold "Can be missed here" strip; a tap opens or closes the list (the panel's Auto tab
    /// and the side tray's).
    static func missStrip(_ ms: Missables.Stretch, open: Binding<Bool>) -> some View {
        let missOpen = open.wrappedValue
        let label = HStack {
            Text("Can be missed here: \(ms.things.count)")
                .font(.system(size: 14, weight: .bold))
            Spacer(minLength: 8)
            Image(systemName: missOpen ? "chevron.up" : "chevron.down")
                .font(.system(size: 12, weight: .bold))
        }
        .foregroundStyle(Self.gold)
        .padding(.horizontal, 12)
        .frame(maxWidth: .infinity, minHeight: 30)
        return Button {
            withAnimation(.easeInOut(duration: 0.2)) { open.wrappedValue.toggle() }
        } label: {
            Looks {
                label.background {
                    RoundedRectangle(cornerRadius: 7).fill(Color(red: 0.35, green: 0.27, blue: 0.06))
                        .overlay(RoundedRectangle(cornerRadius: 7).strokeBorder(Self.gold, lineWidth: 1.5))
                }
            } new: {
                label.background(RoundedRectangle(cornerRadius: Refined.cellCorner).fill(Refined.rgb(0x3A3218)))
            } top: {
                RemasterNotice(text: "Can be missed here: \(ms.things.count)", symbol: "exclamationmark.triangle.fill", open: missOpen)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PanelKeyStyle())
        .accessibilityHint(missOpen ? "Shows the party again" : "Lists what can be missed here")
    }

    static func missList(_ ms: Missables.Stretch, open: Binding<Bool>) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Text(ms.heading)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Self.gold)
                ForEach(ms.things, id: \.self) { thing in
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text("•").foregroundStyle(Self.gold)
                        Text(thing).fixedSize(horizontal: false, vertical: true)
                    }
                    .font(.system(size: 14, weight: .semibold))
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .scrollFade()
        .ff7Window()
        .onTapGesture { withAnimation(.easeInOut(duration: 0.2)) { open.wrappedValue = false } }
    }

    private var plainHeader: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(state.loc.isEmpty ? "–" : state.loc)
                .font(.system(size: 15, weight: .bold))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Spacer(minLength: 8)
            Text("\(Self.clock(state.time))   \(state.gil) G")
                .font(.system(size: 13, weight: .semibold).monospacedDigit())
                .foregroundStyle(Self.soft)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
    }

    private var header: some View {
        Looks { plainHeader } new: { plainHeader } top: { RemasterHeader(loc: state.loc, time: state.time, gil: state.gil) }
        .padding(.horizontal, 12)
        .padding(.vertical, 5)                 // text kept off the window's top and bottom edges
        .padding(.trailing, reserveOutside ? 0 : reserveTrailing)
        .frame(maxWidth: .infinity, minHeight: 34)
        .ff7Window(.group)
        .padding(.trailing, reserveOutside ? reserveTrailing : 0)
    }

    /// The enemies in one row, two to a row's width as before; with more than two the row
    /// scrolls on its own like a ticker, so the header never grows.
    private var enemies: some View {
        GeometryReader { geo in
            let tileW = max(1, (geo.size.width - Self.enemyGap) / 2)
            let stacked = remastered && RemasterFoe.stacks(state.enemies, width: tileW)
            if state.enemies.count <= 2 {
                HStack(spacing: 0) {
                    enemyRow(tileW, stacked)
                    Spacer(minLength: 0)
                }
            } else {
                EnemyTicker(row: enemyRow(tileW, stacked))
            }
        }
        // Remastered's two lines, where a narrow panel needs them, take what the margins leave
        .frame(height: remastered ? RemasterFoe.stackedHeight : 21)
        .padding(.horizontal, 12)
        .padding(.vertical, remastered ? 4 : 6)
        .padding(.trailing, reserveOutside ? 0 : reserveTrailing)
        .frame(maxWidth: .infinity, minHeight: 34)
        .ff7Window(.group)
        .padding(.trailing, reserveOutside ? reserveTrailing : 0)
    }

    private static let enemyGap: CGFloat = 14

    private func enemyRow(_ tileW: CGFloat, _ stacked: Bool) -> EnemyRow {
        let teach = !eskillOn || state.esk.inParty.isEmpty ? [] : state.enemies.filter { $0.hp > 0 && !EnemySkills.teachable($0, state.esk).isEmpty }.map(\.slot)
        return EnemyRow(enemies: state.enemies, teach: teach, stacked: stacked, tile: tileW, gap: Self.enemyGap)
    }

    fileprivate static func plainTile(_ e: CompanionSnapshot.Enemy, _ teaches: Bool) -> some View {
        VStack(spacing: 2) {
            HStack {
                if teaches {
                    Image(systemName: "sparkles").foregroundStyle(EnemySkills.tint)
                        .accessibilityLabel("Has an Enemy Skill to learn")
                }
                Text(e.name.isEmpty ? "#\(e.slot)" : e.name)
                    .foregroundStyle(e.hp > 0 ? .white : Color(red: 0.5, green: 0.56, blue: 0.69))
                    .lineLimit(1)
                Spacer(minLength: 4)
                Text("\(e.hp)/\(e.mhp)").foregroundStyle(Self.soft)
                    .lineLimit(1)
                    .fixedSize()           // the numbers whole; the name gives way
            }
            .font(.system(size: 11, weight: .semibold).monospacedDigit())
            Self.bar(Double(e.hp) / Double(e.mhp), Color(red: 0.88, green: 0.31, blue: 0.31), height: 4)
        }
    }

    private func member(_ m: CompanionSnapshot.Member?) -> some View {
        Looks { classicMember(m) } new: { RefinedMember(member: m) } top: { RemasterMember(member: m) }
    }

    private func classicMember(_ m: CompanionSnapshot.Member?) -> some View {
        Group {
            if let m {
                let hf = Double(m.hp) / Double(m.mhp)
                let low = hf <= 0.5
                GeometryReader { geo in
                    let compact = geo.size.height < 76
                    VStack(alignment: .leading, spacing: compact ? 2 : 4) {
                        HStack(alignment: .firstTextBaseline) {
                            Text(m.name).font(.system(size: compact ? 14 : 17, weight: .bold))
                            Spacer()
                            Text("Lv \(m.lv)").font(.system(size: 12, weight: .semibold)).foregroundStyle(Self.soft)
                        }
                        HStack(alignment: .top, spacing: 14) {
                            stat("HP \(m.hp)/\(m.mhp)", hf,
                                 hf <= 0.2 ? Color(red: 0.88, green: 0.27, blue: 0.24) : low ? Color(red: 0.88, green: 0.69, blue: 0.13) : Color(red: 0.25, green: 0.82, blue: 0.44),
                                 text: Self.levelColor(m.hp, m.mhp, .white))
                            stat("MP \(m.mp)/\(m.mmp)", Double(m.mp) / Double(m.mmp), Color(red: 0.25, green: 0.56, blue: 0.94),
                                 text: Self.levelColor(m.mp, m.mmp, .white))
                        }
                        HStack(alignment: .top, spacing: 14) {   // the ATB is the gold outline (below)
                            stat("Limit \(m.limlv)", Double(m.limit) / 255, Color(red: 0.94, green: 0.38, blue: 0.69),
                                 text: Color(red: 1, green: 0.69, blue: 0.82))
                            Color.clear.frame(height: 1)
                        }
                    }
                    .padding(.horizontal, 12)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                }
            } else {
                Color.clear
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ff7Window()
        .overlay {   // in battle, the ATB around the window
            if let m, m.atb >= 0 {
                if m.queued {
                    RoundedRectangle(cornerRadius: 7).strokeBorder(Color(red: 0.92, green: 0.26, blue: 0.24), lineWidth: 2)
                } else {
                    WithAtb(member: m) { AtbOutline(fraction: $0, cornerRadius: 7, lineWidth: 2) }
                }
            }
        }
    }

    /// A party member in battle: name, HP and MP, the ATB around the window (also the battle tray's, BattleTray.swift).
    /// With `limit` (the tray's), a small Limit bar under the name.
    static func strip(_ m: CompanionSnapshot.Member?, active: Bool, ready: Bool = false, limit: Double? = nil) -> some View {
        Looks { classicStrip(m, active: active, ready: ready, limit: limit) } new: {
            RefinedStrip(member: m, active: active, ready: ready, limit: limit)
        } top: {
            RemasterStrip(member: m, active: active, ready: ready, limit: limit)
        }
        .accessibilityHint(active ? "Choosing this character's action" : m?.queued == true ? "Command chosen, waiting to act" : ready ? "Switches the battle menu to this character" : "")
    }

    private static func classicStrip(_ m: CompanionSnapshot.Member?, active: Bool, ready: Bool, limit: Double?) -> some View {
        Group {
            if let m {
                let name = Text(m.name).font(.system(size: 12, weight: .bold)).lineLimit(1).minimumScaleFactor(0.7)
                let hp = Text("\(m.hp)/\(m.mhp)")
                    .font(.system(size: 11, weight: .semibold).monospacedDigit())
                    .foregroundStyle(levelColor(m.hp, m.mhp, .white))
                    .lineLimit(1).minimumScaleFactor(0.7)
                let mp = Text("MP \(m.mp)/\(m.mmp)")
                    .font(.system(size: 10, weight: .semibold).monospacedDigit())
                    .foregroundStyle(levelColor(m.mp, m.mmp, soft))
                    .lineLimit(1).minimumScaleFactor(0.7)
                // name over HP over MP; in a short card (the battle tray) HP beside the name, MP
                // under it, or all on one line. The Limit bar is in every one of them: under the
                // name, or beside it on the one line
                let limitBar = limit.map { l in
                    LimitBar(fraction: l, height: 4)
                        .frame(height: 5)   // full is a point taller: the same room, so the layout never jumps
                        .accessibilityLabel(l >= 1 ? "Limit ready" : "Limit \(Int(l * 100)) percent")
                }
                ViewThatFits(in: .vertical) {
                    VStack(alignment: .leading, spacing: 1) { name; limitBar?.frame(maxWidth: 90); hp; mp }
                        .padding(.vertical, limit == nil ? 0 : 4)   // four lines only with room to spare
                    VStack(alignment: .leading, spacing: 0) {
                        HStack(alignment: .firstTextBaseline, spacing: 4) { name; Spacer(minLength: 2); hp }
                        HStack(spacing: 6) {
                            limitBar?.frame(maxWidth: 90)
                            Spacer(minLength: 0); mp
                        }
                    }
                    HStack(alignment: .firstTextBaseline, spacing: 6) { name; limitBar?.frame(maxWidth: 40); Spacer(minLength: 2); hp; mp }
                }
                .padding(.horizontal, 8)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            } else {
                Color.clear
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ff7Window(highlight: nil)
        .overlay {   // green, pulsing: whose turn it is; gold around the box: the ATB, full when ready to take over the menu (a tap switches to them); red: a command waits its turn
            if active {
                ActiveTurnGlow()
            } else if let m, m.queued {
                RoundedRectangle(cornerRadius: 7).strokeBorder(Color(red: 0.92, green: 0.26, blue: 0.24), lineWidth: 2)
            } else if let m {
                WithAtb(member: m, ready: ready) { AtbOutline(fraction: $0, cornerRadius: 7, lineWidth: 2) }
            }
        }
    }

    private func stat(_ label: String, _ fraction: Double, _ color: Color, text: Color = .white) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.system(size: 11, weight: .semibold).monospacedDigit())
                .foregroundStyle(text)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Self.bar(fraction, color, height: 5)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    static let soft = Color(red: 0.86, green: 0.86, blue: 0.94)

    /// HP or MP text: its usual colour, yellow at half or less, red when critical (a fifth or less).
    static func levelColor(_ cur: Int, _ max: Int, _ normal: Color) -> Color {
        let f = Double(cur) / Double(Swift.max(1, max))
        if f <= 0.2 { return Color(red: 1, green: 0.36, blue: 0.33) }
        if f <= 0.5 { return Color(red: 1, green: 0.82, blue: 0.25) }
        return normal
    }

    static func bar(_ fraction: Double, _ color: Color, height: CGFloat) -> some View {
        GeometryReader { g in
            let full = g.size.width * min(1, max(0, fraction))
            Looks {
                ZStack(alignment: .leading) {
                    Rectangle().fill(Color(white: 0.06))
                    Rectangle().fill(color).frame(width: full)
                }
            } new: {
                ZStack(alignment: .leading) {
                    Rectangle().fill(Color.white.opacity(0.13))
                    Capsule().fill(color).frame(width: full)
                }
                .clipShape(Capsule())
            } top: {
                RemasterGauge(fraction: fraction, colors: [color.opacity(0.6), color], height: height)
            }
        }
        .frame(height: height)
    }

    static func clock(_ s: Int) -> String {
        String(format: "%d:%02d:%02d", s / 3600, (s / 60) % 60, s % 60)
    }
}

/// Another member's box in Classic's turn strip: the ATB around it, gold (full: ready, a tap gives
/// them the menu), or red while their command waits its turn.
private struct TurnSwitch: ViewModifier {
    let member: CompanionSnapshot.Member
    let slot: Int
    let next: Bool

    func body(content: Content) -> some View {
        let canSwitch = CompanionPanel.ready(member)
        content
            .overlay {
                if member.queued {
                    RoundedRectangle(cornerRadius: 5).strokeBorder(Color(red: 0.92, green: 0.26, blue: 0.24), lineWidth: 1.5)
                } else {
                    WithAtb(member: member, ready: canSwitch) { AtbOutline(fraction: $0, cornerRadius: 5, lineWidth: 1.5) }
                }
            }
            .contentShape(Rectangle())
            .onTapGesture { if canSwitch { BattleTap.switchTo(slot: slot) } }
            .accessibilityHint(member.queued ? "Command chosen, waiting to act" : canSwitch ? "Switches the battle menu to this character" : next ? "Next to act" : "")
    }
}

/// The panel's touch buttons, one row of seven as on FF7Recomp for Android's bottom panel: Menu
/// (the game's main menu, a Triangle press), Save and Load (save states), and the boosters:
/// speed 1x/2x/3x, slow motion, random battles off, battle enhancement. A booster that is on
/// is outlined in gold.
struct CompanionDeck: View {
    /// One row of icon-over-name buttons, so the panel above keeps most of the height
    /// (PlayLayout sizes the deck from it).
    static let rowHeight: CGFloat = 44, spacing: CGFloat = 4
    static let gold = Color(red: 1, green: 0.82, blue: 0.29)
    let state: CompanionSnapshot
    let columns: Int
    let onNote: (String) -> Void
    @Environment(\.refined) private var refined
    @Environment(\.remastered) private var remastered

    private enum Command: Int { case speed = 1, save = 2, load = 3, battles = 4, battlePlus = 5, slow = 6 }

    var body: some View {
        let speed = max(1, state.speed)
        let items: [(icon: String, symbol: String, name: String, on: Bool, action: () -> Void)] = [
            // in battle the same button (Triangle) switches to the next ready party member
            ("☰", state.mode == "battle" ? "arrow.left.arrow.right" : "line.3.horizontal", state.mode == "battle" ? "Switch" : "Menu", false, { PadInput.shared.tap(UInt16(FF7_PAD_Y)) }),
            ("💾", "square.and.arrow.down", "Save", false, { send(.save); onNote("Saving state…") }),
            ("📂", "folder", "Load", false, { send(.load); onNote("Loading state…") }),
            ("⏩", "forward.fill", speed > 1 ? "Speed \(state.speedx.isEmpty ? "\(speed)" : state.speedx)×" : "Speed", speed > 1, { send(.speed) }),
            ("🐢", "tortoise.fill", state.slow > 0 ? (state.slow == 50 ? "Slow ½×" : state.slow == 25 ? "Slow ¼×" : "Slow") : "Slow", state.slow > 0, { send(.slow) }),
            ("🛡️", "shield.slash.fill", "No battles", state.noenc == 1, { send(.battles) }),
            ("✚", "cross.fill", "Battle+", state.bplus == 1, { send(.battlePlus) }),
        ]
        GeometryReader { g in
            // as on Android: icon and name the same size, 30 units on a 160-unit-wide button
            let spacing = refined ? 0 : Self.spacing
            let width = (g.size.width - spacing * CGFloat(items.count - 1)) / CGFloat(items.count)
            let size = Self.classicSize(width)
            let fit = DeckFit(g.size.width, look: remastered ? .remastered : refined ? .refined : .classic)
            HStack(spacing: fit?.spacing ?? spacing) {
                ForEach(items.indices, id: \.self) { i in
                    let item = items[i]
                    // shared out by the words: "3×" alone, its symbol says the rest
                    let name = fit == nil || !item.name.hasSuffix("×") ? item.name : String(item.name.split(separator: " ").last ?? "")
                    Button(action: item.action) {
                        Looks { label(item.icon, name, on: item.on, size: size, fit: fit?.size) } new: {
                            symbolLabel(item.symbol, name, on: item.on, width: width, fit: fit?.size)
                        } top: {
                            RemasterDeckKey(symbol: item.symbol, name: name, on: item.on, width: width, last: i == items.count - 1, size: fit?.size)
                        }
                    }
                    .buttonStyle(DeckButtonStyle())
                    .frame(width: fit?.widths[i])
                    .accessibilityLabel(item.name)
                    .accessibilityAddTraits(refined && item.on ? .isSelected : [])
                }
            }
            .background { Looks { EmptyView() } new: { RoundedRectangle(cornerRadius: Refined.corner).fill(Refined.surface) } top: { RemasterGround() } }
        }
        .frame(height: Self.rowHeight)
        .disabled(state.ready != 1)
        .opacity(state.ready == 1 ? 1 : 0.4)
    }

    /// The words' size on equal keys this wide, before they are scaled to fit.
    static func classicSize(_ width: CGFloat) -> CGFloat { min(13, max(8, width * 30 / 160)) }
    static func refinedSize(_ width: CGFloat) -> CGFloat { min(12, max(9.5, width * 0.19)) }

    /// `fit`: the word's size where the row is shared out by the words (DeckFit).
    private func label(_ icon: String, _ text: String, on: Bool, size: CGFloat, fit: CGFloat?) -> some View {
        // Android puts the icon's baseline at 40% of the button and the name's at 80%
        VStack(spacing: max(2, Self.rowHeight * 0.4 - size)) {
            Text(icon)
                .font(.system(size: size))
            Text(text)
                .font(.system(size: fit ?? size, weight: .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.7)               // Android's fitLabel: down to 70%
        }
        .foregroundStyle(on ? Self.gold : .white)
        .padding(.horizontal, fit == nil ? 3 : 2)      // room inside the border before the text shrinks
        .frame(maxWidth: .infinity, minHeight: Self.rowHeight)
        .ff7Window()
        .overlay {
            if on { RoundedRectangle(cornerRadius: 7).strokeBorder(Self.gold, lineWidth: 2) }
        }
    }

    /// Refined: the symbol over the name, on the row's one bar; what is on is gold on a gold tint.
    private func symbolLabel(_ symbol: String, _ text: String, on: Bool, width: CGFloat, fit: CGFloat?) -> some View {
        VStack(spacing: 3) {
            Image(systemName: symbol).font(.system(size: min(18, max(14, width * 0.3)), weight: .medium)).accessibilityHidden(true)
                .frame(height: 18)
            Text(text).font(.system(size: fit ?? Self.refinedSize(width), weight: .medium))
                .lineLimit(1).minimumScaleFactor(0.75)
        }
        .foregroundStyle(on ? Refined.gold : Refined.rgb(0xD3DAF5))
        .padding(.horizontal, fit == nil ? 2 : 1)
        .frame(maxWidth: .infinity, minHeight: Self.rowHeight)
        .background { if on { RoundedRectangle(cornerRadius: Refined.cellCorner).fill(Refined.gold.opacity(0.14)).padding(2) } }
        .contentShape(Rectangle())
    }

    private func send(_ command: Command) {
        ff7_ios_companion_command(Int32(command.rawValue))
    }
}

/// How the bottom row is shared out where seven equal keys are too narrow for their words: by the words,
/// all in one size, and none narrower than a finger needs. Worked out from the names the keys have
/// when nothing is on, so that they stay where they are.
@MainActor struct DeckFit {
    static let names = ["Switch", "Save", "Load", "Speed", "Slow", "No battles", "Battle+"]
    let size: CGFloat
    let widths: [CGFloat]
    /// Between the keys: Classic's have borders of their own.
    let spacing: CGFloat

    /// nil: equal keys are wide enough.
    init?(_ width: CGFloat, look: PanelLook) {
        let n = CGFloat(Self.names.count), classic = look == .classic
        let equal = (width - (classic ? CompanionDeck.spacing : 0) * (n - 1)) / n
        guard equal > 0 else { return nil }
        // the longest there are, as small as equal keys make them (label, symbolLabel), and a hair more
        let longest = { (size: CGFloat, weight: UIFont.Weight) in max(WordWidth.of("No battles", size, weight), WordWidth.of("Speed 1.5\u{D7}", size, weight)) + 0.6 }
        let cut = switch look {
        case .classic: longest(CompanionDeck.classicSize(equal) * 0.7, .semibold) > equal - 6
        case .refined: longest(CompanionDeck.refinedSize(equal) * 0.75, .medium) > equal - 4
        case .remastered: WordWidth.of("No battles", 9.5, .semibold) * 0.85 > equal - 4
        }
        guard cut else { return nil }
        let words = Self.names.map { WordWidth.of($0, 8.5, .semibold) / 8.5 }, least = min(28, equal)
        let between: CGFloat = classic ? 2 : 0, room = width - between * (n - 1)
        // room around each word, more at the row's two ends, for the window's frame
        func shared(_ s: CGFloat) -> [CGFloat] { words.indices.map { max(least, words[$0] * s + (classic ? 6 : $0 == 0 || $0 == words.count - 1 ? 9 : 5)) } }
        var s: CGFloat = classic ? 8 : 9.5
        while s > 6, shared(s).reduce(0, +) > room { s -= 0.1 }
        let w = shared(s), rest = (room - w.reduce(0, +)) / n
        size = s; widths = w.map { $0 + rest }; spacing = between
    }
}

private struct DeckButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        PanelPress(configuration: configuration)
    }
}

/// The enemies side by side: name and HP over a gauge each.
private struct EnemyRow: View, Equatable {
    let enemies: [CompanionSnapshot.Enemy]
    /// The slots of those with an Enemy Skill to learn.
    let teach: [Int]
    let stacked: Bool
    let tile: CGFloat, gap: CGFloat

    var body: some View {
        HStack(spacing: gap) {
            ForEach(enemies, id: \.slot) { e in
                let teaches = teach.contains(e.slot)
                Looks { CompanionPanel.plainTile(e, teaches) } new: { CompanionPanel.plainTile(e, teaches) } top: {
                    RemasterFoe(enemy: e, teaches: teaches, stacked: stacked)
                }
                .frame(width: tile)
            }
        }
    }
}

/// More than two enemies: the row moves to the left like a ticker, one after the other without an end.
/// The system moves it (Core Animation): moved by SwiftUI, the row was made anew for each step, thirty
/// times a second. It is made again only when something in it changes.
private struct EnemyTicker: View {
    let row: EnemyRow

    var body: some View {
        // the space the header gives, with the wide strip laid in it from the left and cut to it
        Belt(row: row)
            .clipped()
            .mask(LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.04),
                                         .init(color: .black, location: 0.96), .init(color: .clear, location: 1)],
                                 startPoint: .leading, endPoint: .trailing))
    }

    private struct Belt: UIViewRepresentable {
        let row: EnemyRow
        func makeUIView(context: Context) -> BeltView { BeltView() }
        func updateUIView(_ v: BeltView, context: Context) {
            v.show(row, refined: context.environment.refined, remastered: context.environment.remastered)
        }
    }

    private final class BeltView: UIView {
        /// Draws what is in it a second time, one row further on.
        private final class Twice: UIView { override class var layerClass: AnyClass { CAReplicatorLayer.self } }
        private let strip = Twice()
        private let host = UIHostingController(rootView: AnyView(EmptyView()))
        private var shown: (row: EnemyRow, refined: Bool, remastered: Bool)?
        private var period: CGFloat = 0
        private static let speed: CGFloat = 24      // points a second

        override init(frame: CGRect) {
            super.init(frame: frame)
            isUserInteractionEnabled = false
            clipsToBounds = true
            host.view.backgroundColor = .clear
            host.safeAreaRegions = []
            strip.addSubview(host.view)
            addSubview(strip)
            (strip.layer as? CAReplicatorLayer)?.instanceCount = 2
        }
        required init?(coder: NSCoder) { fatalError() }

        func show(_ row: EnemyRow, refined: Bool, remastered: Bool) {
            if let s = shown, s == (row, refined, remastered) { return }
            shown = (row, refined, remastered)
            host.rootView = AnyView(row.foregroundStyle(.white).environment(\.refined, refined).environment(\.remastered, remastered))
            let p = CGFloat(row.enemies.count) * (row.tile + row.gap)
            if p != period { period = p; setNeedsLayout() }
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            // where the animation has it, it has no place of its own: bounds and centre, not frame
            strip.bounds = CGRect(x: 0, y: 0, width: period, height: bounds.height)
            strip.center = CGPoint(x: period / 2, y: bounds.midY)
            host.view.frame = CGRect(x: 0, y: 0, width: max(0, period - (shown?.row.gap ?? 0)), height: bounds.height)
            (strip.layer as? CAReplicatorLayer)?.instanceTransform = CATransform3DMakeTranslation(period, 0, 0)
            run()
        }
        override func didMoveToWindow() { super.didMoveToWindow(); if window != nil { run() } }

        private var running: CGFloat = 0
        private func run() {
            guard period > 0, window != nil else { return }
            if running == period, strip.layer.animation(forKey: "run") != nil { return }
            running = period
            let a = CABasicAnimation(keyPath: "transform.translation.x")
            a.fromValue = 0; a.toValue = -period
            a.duration = Double(period / Self.speed); a.repeatCount = .infinity
            a.timeOffset = CACurrentMediaTime().truncatingRemainder(dividingBy: a.duration)
            a.isRemovedOnCompletion = false     // goes on after the app was away
            a.preferredFrameRateRange = .panel
            strip.layer.add(a, forKey: "run")
        }
    }
}

/// The pulsing green fill and border on the party strip of the member whose menu is open.
/// Holds steady when Reduce Motion is on. The system pulses it (Core Animation): as an animation
/// of SwiftUI's, both gradients were drawn anew for each frame.
struct ActiveTurnGlow: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var body: some View { Glow(pulses: !reduceMotion).allowsHitTesting(false).accessibilityHidden(true) }

    private struct Glow: UIViewRepresentable {
        let pulses: Bool
        func makeUIView(context: Context) -> GlowView { GlowView() }
        func updateUIView(_ v: GlowView, context: Context) { v.pulses = pulses }
    }

    private final class GlowView: UIView {
        private let fill = CAGradientLayer(), edge = CAGradientLayer(), line = CALayer()
        var pulses = false { didSet { if pulses != oldValue { pulse() } } }

        override init(frame: CGRect) {
            super.init(frame: frame)
            isUserInteractionEnabled = false
            for (l, o) in [(fill, 0.32), (edge, 1.0)] {
                // full on the left, fading from the middle, gone by the right edge (where the others wait)
                l.colors = [o, o, 0].map { UIColor(red: 0.3, green: 0.95, blue: 0.45, alpha: $0).cgColor }
                l.locations = [0, 0.5, 1]
                l.startPoint = CGPoint(x: 0, y: 0.5); l.endPoint = CGPoint(x: 1, y: 0.5)
                layer.addSublayer(l)
            }
            for l in [fill, line] { l.cornerRadius = 7; l.cornerCurve = .continuous }
            line.borderWidth = 2.5; line.borderColor = UIColor.black.cgColor
            edge.mask = line
        }
        required init?(coder: NSCoder) { fatalError() }

        override func layoutSubviews() {
            super.layoutSubviews()
            CATransaction.begin(); CATransaction.setDisableActions(true)
            for l in [fill, edge, line] { l.frame = bounds }
            CATransaction.commit()
        }
        override func didMoveToWindow() { super.didMoveToWindow(); if window != nil { pulse() } }     // off screen the animations end

        private func pulse() {
            for (l, low) in [(fill, 0.3), (edge, 0.615)] {
                l.removeAnimation(forKey: "pulse")
                guard pulses, window != nil else { continue }
                let a = CABasicAnimation(keyPath: "opacity")
                a.fromValue = low; a.toValue = 1
                a.duration = 0.55; a.autoreverses = true; a.repeatCount = .infinity
                a.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
                a.isRemovedOnCompletion = false     // goes on after the app was away
                a.preferredFrameRateRange = .panel
                l.add(a, forKey: "pulse")
            }
        }
    }
}

/// A member's ATB as a gold line drawn around their box, clockwise from the top-left corner,
/// over a faint full outline; all the way round (and bright) once their turn is ready.
struct AtbOutline: View {
    let fraction: Double
    var cornerRadius: CGFloat = 7
    var lineWidth: CGFloat = 2
    private let gold = Color(red: 1, green: 0.82, blue: 0.29)

    var body: some View {
        let f = max(0, min(1, fraction))
        ZStack {
            BoxOutline(cornerRadius: cornerRadius, inset: lineWidth / 2)
                .stroke(gold.opacity(0.18), lineWidth: lineWidth)
            BoxOutline(cornerRadius: cornerRadius, inset: lineWidth / 2)
                .trim(from: 0, to: f)
                .stroke(gold.opacity(f >= 1 ? 1 : 0.85), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
        }
        .animation(.linear(duration: 0.1), value: f)
        .allowsHitTesting(false)
    }
}

/// A rounded box whose path starts just right of the top-left corner and runs clockwise,
/// so a trim fills it like a gauge.
private struct BoxOutline: Shape {
    let cornerRadius: CGFloat
    let inset: CGFloat

    func path(in rect: CGRect) -> Path {
        let r = rect.insetBy(dx: inset, dy: inset)
        let c = max(0, min(cornerRadius - inset, min(r.width, r.height) / 2))
        var p = Path()
        p.move(to: CGPoint(x: r.minX + c, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX - c, y: r.minY))
        p.addArc(center: CGPoint(x: r.maxX - c, y: r.minY + c), radius: c, startAngle: .degrees(-90), endAngle: .degrees(0), clockwise: false)
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY - c))
        p.addArc(center: CGPoint(x: r.maxX - c, y: r.maxY - c), radius: c, startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false)
        p.addLine(to: CGPoint(x: r.minX + c, y: r.maxY))
        p.addArc(center: CGPoint(x: r.minX + c, y: r.maxY - c), radius: c, startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false)
        p.addLine(to: CGPoint(x: r.minX, y: r.minY + c))
        p.addArc(center: CGPoint(x: r.minX + c, y: r.minY + c), radius: c, startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false)
        p.closeSubpath()
        return p
    }
}

/// This battle's Limit gauge: pink filling up, and flashing through the hues once it is full.
struct LimitBar: View {
    let fraction: Double
    var height: CGFloat = 6

    var body: some View {
        if fraction >= 1 {
            TimelineView(.animation) { ctx in
                let t = ctx.date.timeIntervalSinceReferenceDate
                CompanionPanel.bar(1, Color(hue: (t * 0.8).truncatingRemainder(dividingBy: 1), saturation: 0.6, brightness: 1), height: height + 1)
            }
            .frame(height: height + 1)
        } else {
            CompanionPanel.bar(fraction, Color(red: 0.94, green: 0.5, blue: 0.69), height: height)
        }
    }
}
