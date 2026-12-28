import SwiftUI

/// How auto battle fights (the core's auto_stance.h). Chosen on the Extras tab, in the side tray
/// during a battle or in Settings › Game boosters, and remembered; auto battle itself starts off.
enum AutoStance: Int, CaseIterable, Identifiable {
    case attackOnly, aggressive, balanced, defensive, auto

    static let key = "ff7.autoStance"
    var id: Int { rawValue }
    /// The core's companion command that switches to it (boosters.cpp: 10-14).
    var command: Int32 { Int32(10 + rawValue) }

    var title: String {
        switch self {
        case .attackOnly: "Attack only"
        case .aggressive: "Aggressive"
        case .balanced: "Balanced"
        case .defensive: "Defensive"
        case .auto: "Auto"
        }
    }

    /// What it does, in a line under the choice. In the middle three a caster, such as Aerith, casts
    /// wherever another would attack (the guide tells).
    var detail: String {
        switch self {
        case .attackOnly: "Attacks, or uses a ready Limit. No items, and magic only when an attack can't reach or hurt anyone."
        case .aggressive: "Whatever does the most damage: a ready Limit, an attack spell or a plain Attack. No healing."
        case .balanced: "Revives, heals anyone under half HP and cures bad statuses. Otherwise attacks."
        case .defensive: "Revives, heals under 70% HP, cures bad statuses, keeps up Barrier, MBarrier and Regen, and attacks in between."
        case .auto: "Picks one of the other four for each character, turn by turn: someone to heal when it's needed, attack magic in hard fights, plain attacks in easy ones."
        }
    }

    var symbol: String {
        switch self {
        case .attackOnly: "figure.fencing"
        case .aggressive: "flame.fill"
        case .balanced: "scalemass.fill"
        case .defensive: "shield.lefthalf.filled"
        case .auto: "wand.and.stars"
        }
    }

    /// The one chosen last (Attack only before the first choice).
    static var saved: AutoStance { AutoStance(rawValue: UserDefaults.standard.integer(forKey: key)) ?? .attackOnly }

    /// While the game runs: at once, and for the next time.
    func choose() {
        UserDefaults.standard.set(rawValue, forKey: Self.key)
        ff7_ios_companion_command(command)
    }

    // ---- a character's own ----
    /// The characters by the game's numbers, 0 to 8, with their usual names (Settings, before a game is loaded).
    static let characters = ["Cloud", "Barret", "Tifa", "Aerith", "Red XIII", "Yuffie", "Cait Sith", "Vincent", "Cid"]
    static func key(of who: Int) -> String { "\(key).\(who)" }
    /// A character's own stance as saved; nil: the party's.
    static func own(_ who: Int, in d: UserDefaults = .standard) -> AutoStance? {
        d.object(forKey: key(of: who)) == nil ? nil : AutoStance(rawValue: d.integer(forKey: key(of: who)))
    }
    static func save(_ stance: AutoStance?, for who: Int, in d: UserDefaults = .standard) {
        if let stance { d.set(stance.rawValue, forKey: key(of: who)) } else { d.removeObject(forKey: key(of: who)) }
    }
    /// The core's command for a character's own stance (boosters.cpp); 7: the party's.
    static func command(_ stance: AutoStance?, for who: Int) -> Int32 { Int32(100 + 8 * who + (stance?.rawValue ?? 7)) }
    static func choose(_ stance: AutoStance?, for who: Int) {
        guard characters.indices.contains(who) else { return }
        save(stance, for: who)
        ff7_ios_companion_command(command(stance, for: who))
    }
}

/// When auto battle may use items that heal, revive, cure or give MP (the core's auto_items.h), and how many of each it
/// leaves. The ones that restore everything, such as Elixirs, it never touches.
enum AutoItems: Int, CaseIterable, Identifiable {
    case never, bosses, any

    static let key = "ff7.autoItems"
    var id: Int { rawValue }
    /// The core's companion command (boosters.cpp: 20-22).
    var command: Int32 { Int32(20 + rawValue) }

    var title: String {
        switch self {
        case .never: "Never"
        case .bosses: "Bosses and mini-bosses"
        case .any: "Any fight"
        }
    }
    func detail(keep: Int) -> String {
        let left = keep == 0 ? "It can use up all of them." : "The last \(keep) of each are kept."
        let except = "Aggressive only drinks Ethers, and Attack only uses none."
        switch self {
        case .never: return "It never uses your items."
        case .bosses: return "Only against bosses and mini-bosses, such as Midgar Zolom and Behemoth, it uses Potions, Phoenix Downs, status cures and Ethers when magic can't do it. \(except) \(left)"
        case .any: return "In any fight, it uses Potions, Phoenix Downs, status cures and Ethers when magic can't do it. \(except) \(left)"
        }
    }

    /// The one chosen last (bosses and mini-bosses before the first choice).
    static var saved: AutoItems { saved(in: .standard) }
    static func saved(in d: UserDefaults) -> AutoItems { d.object(forKey: key) == nil ? .bosses : AutoItems(rawValue: d.integer(forKey: key)) ?? .bosses }
    func choose() {
        UserDefaults.standard.set(rawValue, forKey: Self.key)
        ff7_ios_companion_command(command)
    }

    // ---- how many of each are kept ----
    static let keepKey = "ff7.autoItemsKeep"
    static let keepDefault = 3
    static let keepRange = 0...99
    static func keep(in d: UserDefaults = .standard) -> Int {
        d.object(forKey: keepKey) == nil ? keepDefault : min(max(d.integer(forKey: keepKey), keepRange.lowerBound), keepRange.upperBound)
    }
    /// The core's command for it (boosters.cpp: 200-299).
    static func keepCommand(_ n: Int) -> Int32 { Int32(200 + min(max(n, keepRange.lowerBound), keepRange.upperBound)) }
    static func choose(keep n: Int) {
        let n = min(max(n, keepRange.lowerBound), keepRange.upperBound)
        UserDefaults.standard.set(n, forKey: keepKey)
        ff7_ios_companion_command(keepCommand(n))
    }
}

extension CompanionSnapshot {
    /// The stance a member fights in: their own, or the party's.
    func stance(of m: Member) -> AutoStance? { m.own ?? stance }
    /// The one all the party fights in; nil when they differ (or the engine has none).
    var sharedStance: AutoStance? {
        let all = Set(party.compactMap { stance(of: $0) })
        return all.count == 1 ? all.first : party.isEmpty ? stance : nil
    }
    /// What Auto has each member in now ("Aerith: Balanced"), for those in it, during a battle.
    var autoNow: [String] {
        party.compactMap { m in stance(of: m) == .auto ? m.now.map { "\(m.name): \($0.title)" } : nil }
    }
    /// What the short places call it.
    var stanceTitle: String { sharedStance?.title ?? "Mixed" }
}

extension CompanionSnapshot.Member {
    /// The Kalm flashback's guests (9, 10) fight in the party's stance: the core keeps none for them.
    var hasOwnStance: Bool { id < 9 }
}

/// The stances under the Extras tab's auto battle switch: whose it is (the party's, or one member's own),
/// then the stances as keys, in one row where they fit, with what the chosen one does. Lit only while auto battle is on.
struct StanceKeys: View {
    let party: AutoStance
    let members: [CompanionSnapshot.Member]
    let on: Bool
    /// The character whose own stance the keys set; nil: the party's.
    @State private var who: Int?
    @Environment(\.remastered) private var remastered
    private static let gold = Color(red: 1, green: 0.82, blue: 0.29)

    /// The member the keys are for, while they are in the party.
    private var member: CompanionSnapshot.Member? { members.first { $0.id == who } }
    private var stance: AutoStance { member?.own ?? party }

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 6) { everyone(0...members.count) }.frame(idealWidth: leastRow)
                // a narrow panel, as beside the game on a closed iPhone Duo: two and two
                VStack(spacing: 6) {
                    HStack(spacing: 6) { everyone(0...min(1, members.count)) }
                    if members.count > 1 { HStack(spacing: 6) { everyone(2...members.count) } }
                }
            }
            if let m = member { same(m) }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 6) { ForEach(AutoStance.allCases) { key($0) } }
                VStack(spacing: 6) {
                    HStack(spacing: 6) { key(.attackOnly); key(.aggressive); key(.balanced) }
                    HStack(spacing: 6) { key(.defensive); key(.auto) }
                }
                VStack(spacing: 6) {
                    HStack(spacing: 6) { key(.attackOnly, shrinks: true); key(.aggressive, shrinks: true) }
                    HStack(spacing: 6) { key(.balanced, shrinks: true); key(.defensive, shrinks: true) }
                    key(.auto, shrinks: true)
                }
            }
            Text(detail)
                .font(.system(size: 12))
                .foregroundStyle(.white.opacity(0.75))
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 2)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Auto battle stance")
    }

    private var detail: String {
        guard let m = member else { return stance.detail }
        if let now = m.now, (m.own ?? party) == .auto { return "Auto has \(m.name) in \(now.title) now." }
        return m.own == nil ? "\(m.name) fights in the party's stance, \(party.title). Pick one to give them their own." : stance.detail
    }

    /// The party (0) and the members (from 1).
    private func everyone(_ which: ClosedRange<Int>) -> some View {
        ForEach(Array(which), id: \.self) { i in
            if i == 0 { whose("Party", nil, party) } else { whose(members[i - 1].name, members[i - 1].id, members[i - 1].own) }
        }
    }
    /// The narrowest all of them can be beside each other with no name cut off (whose), each with a sign, so
    /// that giving somebody their own stance moves nothing.
    private var leastRow: CGFloat {
        let n = CGFloat(members.count + 1), longest = (["Party"] + members.map(\.name)).map { WordWidth.of($0, 12 * 0.6) }.max() ?? 0     // small type is wider than its share
        return n * (longest + Self.sign + 4 + 8 + 1) + (n - 1) * 6
    }
    private static let sign = AutoStance.allCases.compactMap {
        UIImage(systemName: $0.symbol, withConfiguration: UIImage.SymbolConfiguration(pointSize: 10, weight: .semibold))?.size.width
    }.max() ?? 14

    /// One of whose stance it can be: the party's, or a member's, with the sign of their own if they have one.
    private func whose(_ name: String, _ id: Int?, _ own: AutoStance?) -> some View {
        let chosen = id == member?.id
        return Button { who = id } label: {
            HStack(spacing: 4) {
                if let own { Image(systemName: own.symbol).font(.system(size: 10, weight: .semibold)).accessibilityHidden(true) }
                Text(name).font(.system(size: 12, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.6)
            }
            .foregroundStyle(chosen ? .white : .white.opacity(0.6))
            .padding(.horizontal, 4)
            .frame(maxWidth: .infinity, minHeight: 30)
            .background { RoundedRectangle(cornerRadius: 8).fill(.white.opacity(chosen ? 0.2 : 0.05)) }
            .contentShape(Rectangle())
        }
        .buttonStyle(PanelKeyStyle())
        .accessibilityLabel("\(name), \(own?.title ?? "same as party")")
        .accessibilityAddTraits(chosen ? .isSelected : [])
    }

    private func same(_ m: CompanionSnapshot.Member) -> some View {
        button("Same as party", chosen: m.own == nil) { AutoStance.choose(nil, for: m.id) }
    }

    private func key(_ s: AutoStance, shrinks: Bool = false) -> some View {
        button(s.title, chosen: member == nil ? s == party : s == member?.own, shrinks: shrinks) {
            if let m = member { AutoStance.choose(s, for: m.id) } else { s.choose() }
        }
    }

    private func button(_ title: String, chosen: Bool, shrinks: Bool = false, action: @escaping () -> Void) -> some View {
        let color: Color = chosen ? (remastered ? Remaster.gold : Self.gold) : .white
        return Button(action: action) {
            let text = Text(title).font(.system(size: 12.5, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.7).fixedSize(horizontal: !shrinks, vertical: false)
                .foregroundStyle(color)
                .padding(.horizontal, 6)
                .frame(maxWidth: .infinity, minHeight: 36)
            Group {
                if remastered {
                    text.background { RemasterGround(kind: .cell, highlight: chosen && on ? Remaster.gold.opacity(0.14) : nil, frame: chosen ? WindowFrame.gold : nil) }
                } else {
                    text.ff7Window(.cell).switchedOn(chosen)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PanelKeyStyle())
        .accessibilityAddTraits(chosen ? .isSelected : [])
    }
}

/// When auto battle uses items, and how many of each it keeps, under the stances.
struct ItemKeys: View {
    let chosen: AutoItems
    /// As saved, not as the engine last told: held down, the keys go on faster than it does.
    @AppStorage(AutoItems.keepKey) private var keep = AutoItems.keepDefault
    @Environment(\.remastered) private var remastered

    var body: some View {
        VStack(spacing: 6) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 6) { name("Item Use"); choices(lines: 1) }
                // a narrow panel, as beside the game: the long one in two lines
                VStack(alignment: .leading, spacing: 4) { name("Item Use"); HStack(spacing: 6) { choices(lines: 2) } }.frame(idealWidth: Self.leastChoices)
                // narrower still, as there on a closed iPhone Duo
                VStack(alignment: .leading, spacing: 4) {
                    name("Item Use")
                    VStack(spacing: 6) { HStack(spacing: 6) { choices([.never, .bosses], lines: 2) }; choices([.any], lines: 1, wide: true) }
                }
            }
            if chosen != .never {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 6) { name("Always keep"); steps }.frame(idealWidth: Self.leastSteps)
                    VStack(alignment: .leading, spacing: 4) { name("Always keep"); HStack(spacing: 6) { steps } }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Items always kept, of each")
                .accessibilityValue("\(keep)")
                .accessibilityAdjustableAction { change($0 == .increment ? 1 : -1) }
            }
        }
    }

    /// The narrowest the three choices in a row, and the keys beside "Always keep", can be with nothing cut off
    /// (choices, steps); not by what they say now, so that a tap moves nothing.
    private static let leastChoices = WordWidth.of("Never", 12) + WordWidth.of("Any fight", 12) + 2 * 16
        + max(WordWidth.of("Bosses and", 12), WordWidth.of("mini-bosses", 12)) + 8 + 2 * 6 + 1
    private static let leastSteps = WordWidth.of("Always keep", 12.5) + 4 + 2 * 44 + WordWidth.of("Last 99 of each", 12 * 0.65) + 3 * 6 + 1

    @ViewBuilder private var steps: some View {
        step(-1, "minus")
        Text(keep == 0 ? "None" : "Last \(keep) of each").font(.system(size: 12, weight: .semibold)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.65)
            .foregroundStyle(gold).frame(maxWidth: .infinity).layoutPriority(1)
        step(1, "plus")
    }

    /// wide: as wide as there is room.
    private func choices(_ which: [AutoItems] = AutoItems.allCases, lines: Int, wide: Bool = false) -> some View {
        ForEach(which) { e in
            Button { e.choose() } label: {
                plate(Text(e.title).foregroundStyle(e == chosen ? gold : .white.opacity(0.6)), lit: e == chosen, fits: e != .bosses && !wide, lines: lines)
            }
            .buttonStyle(PanelKeyStyle())
            .accessibilityLabel("Item Use in auto battle: \(e.title)")
            .accessibilityAddTraits(e == chosen ? .isSelected : [])
        }
    }

    private var gold: Color { remastered ? Remaster.gold : CompanionDeck.gold }
    private func change(_ by: Int) { AutoItems.choose(keep: keep + by) }

    private func name(_ s: String) -> some View {
        Text(s).font(.system(size: 12.5, weight: .semibold)).foregroundStyle(.white.opacity(0.75)).fixedSize().padding(.horizontal, 2)
    }
    /// fits: no wider than its words, so the long one beside it has the room.
    private func plate(_ content: some View, lit: Bool, fits: Bool = false, lines: Int = 1) -> some View {
        content.font(.system(size: 12, weight: .semibold)).lineLimit(lines).multilineTextAlignment(.center).minimumScaleFactor(0.7)
            .fixedSize(horizontal: fits, vertical: false)
            .padding(.horizontal, fits ? 8 : 4)
            .frame(maxWidth: fits ? nil : .infinity, minHeight: lines > 1 ? 38 : 30)
            .background { RoundedRectangle(cornerRadius: 8).fill(.white.opacity(lit ? 0.2 : 0.05)) }
            .contentShape(Rectangle())
    }
    private func step(_ by: Int, _ symbol: String) -> some View {
        let can = AutoItems.keepRange.contains(keep + by)
        return Button { change(by) } label: { plate(Image(systemName: symbol).foregroundStyle(.white.opacity(can ? 0.9 : 0.25)), lit: false) }
            .buttonStyle(PanelKeyStyle())
            .buttonRepeatBehavior(.enabled)
            .disabled(!can)
            .frame(minWidth: 44, maxWidth: 64)
    }
}

/// What each member is going to do, chosen by the player or by auto battle, until the action starts ("Cloud: Cure2 →
/// Tifa"), in a line over the battle tray's menus or at the top of the status panel's window with the commands or the enemies (PendingStrip). While auto battle has
/// nothing waiting, the tray's tells the stance it fights in. Auto battle's own choices come with the reason, where there
/// is one to tell and room for it ("Tifa: Defend (can't reach)").
struct AutoPicks: View {
    let state: CompanionSnapshot
    /// Tell the stance while nothing waits.
    var stance = false
    /// Over the game, just above a phone's low tray: the choices alone, on dark plates.
    var floating = false
    static let height: CGFloat = 24
    @Environment(\.remastered) private var remastered

    /// Whom a choice is for: nil when it can't be told any more (the enemy fell).
    static func target(_ pick: BattleMenuState.Pick, _ state: CompanionSnapshot) -> String? {
        let foes = state.enemies.filter { $0.hp > 0 }
        switch pick.to {
        case -1: return "Party"
        case -2: return foes.count == 1 ? BattleMenuView.listNames(foes)[0] : "All enemies"
        case -3: return "Everyone"
        case pick.who: return "Self"
        case 0..<3: return pick.to < state.party.count ? state.party[pick.to].name : nil
        default:
            guard let i = foes.firstIndex(where: { $0.slot + 3 == pick.to }) else { return nil }
            return BattleMenuView.listNames(foes)[i]
        }
    }

    /// The ones to show: known by name, of somebody in the party.
    static func shown(_ state: CompanionSnapshot) -> [BattleMenuState.Pick] {
        state.bm.picks.filter { !$0.n.isEmpty && $0.who >= 0 && $0.who < state.party.count }
    }

    var body: some View {
        let picks = Self.shown(state)
        HStack(spacing: 5) {
            if picks.isEmpty && stance {
                HStack(spacing: 5) {
                    Image(systemName: state.sharedStance?.symbol ?? "person.3.fill").font(.system(size: 11, weight: .semibold)).accessibilityHidden(true)
                    Text(state.autoNow.isEmpty ? "Auto battle\(state.stance == nil ? "" : ": \(state.stanceTitle)")" : "Auto \u{2192} " + state.autoNow.joined(separator: "  "))
                        .font(.system(size: 12, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.7)
                }
                .foregroundStyle(.white.opacity(0.6))
                .frame(maxWidth: .infinity, alignment: .leading).padding(.leading, 6)
            }
            // all in one size, the largest that fits; else in two lines, and then without the reasons, where a long
            // target loses its middle, never its letter
            if !picks.isEmpty {
                ViewThatFits(in: .horizontal) {
                    ForEach([13, 11.5, 10] as [CGFloat], id: \.self) { plates(picks, size: $0) }
                    plates(picks, size: 9.5, stacked: true)
                    plates(picks, size: 9.5, stacked: true, reasons: false)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: Self.height)
        .animation(.easeOut(duration: 0.15), value: picks)
    }

    private func plates(_ picks: [BattleMenuState.Pick], size: CGFloat, stacked: Bool = false, reasons: Bool = true) -> some View {
        HStack(spacing: 5) {
            ForEach(picks, id: \.who) { p in
                let to = Self.target(p, state)
                let line = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: -1)) : AnyLayout(HStackLayout(spacing: 0))
                line {
                    (Text(state.party[p.who].name + ": ").foregroundStyle(.white.opacity(0.7))
                        + Text(p.n).fontWeight(.bold).foregroundStyle(remastered ? Remaster.gold : CompanionDeck.gold)
                        + Text(to == nil || stacked ? "" : " \u{2192} ").foregroundStyle(.white))
                        .layoutPriority(1)
                    HStack(spacing: 0) {
                        if let to { Text(stacked ? "\u{2192} \(to)" : to).foregroundStyle(.white).truncationMode(.middle) }
                        if reasons, let why = p.why {
                            Text((stacked && to == nil ? "(" : " (") + why + ")").fontWeight(.regular).foregroundStyle(.white.opacity(0.75)).layoutPriority(1)
                        }
                    }
                }
                .font(.system(size: size, weight: .semibold))
                .lineLimit(1)
                .padding(.horizontal, 7)
                .frame(maxHeight: .infinity)     // as wide as it needs: a short one leaves its room to a long one
                .background { RoundedRectangle(cornerRadius: 7).fill(floating ? .black.opacity(0.7) : .white.opacity(0.1)) }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(state.party[p.who].name): \(p.n)\(to.map { ", for \($0)" } ?? "")\(p.why.map { ", because: \($0)" } ?? "")")
            }
        }
    }
}

/// The same as one long strip in the status panel's window. It keeps its place with nothing waiting, so that what is below
/// never moves.
struct PendingStrip: View {
    let state: CompanionSnapshot
    var body: some View {
        AutoPicks(state: state)
            .background { RoundedRectangle(cornerRadius: 7).fill(.white.opacity(0.04)) }
    }
}

/// The stance as one small key that opens them, and each member's own, for the side tray's header during a battle.
/// Only what it shows, so that the open menu isn't made again with each snapshot of the battle.
struct StanceMenu: View, Equatable {
    struct Row: Equatable { let id: Int; let name: String; let own: AutoStance? }
    let stance: AutoStance
    let title: String
    let members: [Row]
    @Environment(\.remastered) private var remastered

    nonisolated static func == (a: Self, b: Self) -> Bool { a.stance == b.stance && a.title == b.title && a.members == b.members }

    var body: some View {
        Menu {
            Picker("Auto battle stance", selection: Binding(get: { stance }, set: { $0.choose() })) {
                ForEach(AutoStance.allCases) { Label($0.title, systemImage: $0.symbol).tag($0) }
            }
            ForEach(members, id: \.id) { m in
                Picker(selection: Binding(get: { m.own }, set: { AutoStance.choose($0, for: m.id) })) {
                    Text("Same as party").tag(AutoStance?.none)
                    ForEach(AutoStance.allCases) { Label($0.title, systemImage: $0.symbol).tag(Optional($0)) }
                } label: {
                    Text(m.name)
                    Text(m.own?.title ?? "Same as party")
                }
                .pickerStyle(.menu)
            }
        } label: {
            let row = HStack(spacing: 4) {
                Text(title).font(.system(size: 12, weight: .semibold)).lineLimit(1).fixedSize()
                Image(systemName: "chevron.up.chevron.down").font(.system(size: 9, weight: .bold)).accessibilityHidden(true)
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 8)
            .frame(minHeight: 28)
            Group {
                if remastered { row.background { RemasterGround(kind: .cell) } } else { row.ff7Window(.cell) }
            }
            .contentShape(Rectangle())
        }
        .accessibilityLabel("Auto battle stance, \(title)")
    }
}
