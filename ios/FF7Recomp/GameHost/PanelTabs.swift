import SwiftUI

/// The status panel's tabs (as on FF7Recomp for Android's second screen): Auto (the enemies as
/// Sense would tell them in battle, the map on the world map, the party elsewhere), Enemy Info,
/// Materia, Items, Key items, Map and Extras. The choice is kept between games.
enum PanelTab: String, CaseIterable, Identifiable {
    case auto, enemies, materia, items, keys, map, extras
    static let key = "ff7.panelTab"
    var id: String { rawValue }
    var title: String {
        switch self {
        case .auto: return "Auto"
        case .enemies: return "Enemy\nInfo"
        case .materia: return "Materia"
        case .items: return "Items"
        case .keys: return "Key\nItems"
        case .map: return "Map"
        case .extras: return "Extras"
        }
    }
}

/// One compact row of tabs. `alert`: a party member is choosing in battle and the Auto tab
/// (where the commands are) is not open, so its tab pulses gold.
struct PanelTabBar: View {
    @Binding var tab: PanelTab
    var alert = false
    /// The tabs to offer (the side tray has only Auto and Extras).
    var tabs: [PanelTab] = PanelTab.allCases
    /// Remastered: room for symbols over the words.
    var tall = false
    @State private var pulse = false

    private static let gold = Color(red: 1, green: 0.82, blue: 0.29)

    var body: some View {
        Looks { classic } new: { RefinedTabs(tab: $tab, alert: alert, tabs: tabs, pulse: pulse) } top: {
            RemasterTabs(tab: $tab, alert: alert, tabs: tabs, pulse: pulse, tall: tall)
        }
            .onAppear { withAnimation(.easeInOut(duration: 0.6).repeatForever()) { pulse = true } }
    }

    private var classic: some View {
        GeometryReader { g in classic(TabFit.make(tabs, width: g.size.width, spacing: 4, padding: 3, least: 0.7)) }
            .frame(height: 28)
    }

    private func classic(_ fit: TabFit?) -> some View {
        HStack(spacing: 4) {
            ForEach(tabs) { t in
                let selected = t == tab
                let glow = alert && t == .auto
                Button {
                    tab = t
                } label: {
                    Text(t.title)
                        // the two-word titles on two lines ("Enemy" over "Info"), a touch smaller
                        .font(.system(size: fit?.size ?? (t.title.contains("\n") ? 10.5 : 12), weight: selected ? .bold : .semibold))
                        .lineLimit(fit != nil && !t.title.contains("\n") ? 1 : 2)
                        .multilineTextAlignment(.center)
                        .lineSpacing(-2)
                        .minimumScaleFactor(0.7)
                        .foregroundStyle(selected ? .white : glow ? Self.gold : CompanionPanel.soft.opacity(0.8))
                        .padding(.horizontal, fit == nil ? 3 : 1)       // room inside the border before the text shrinks
                        .frame(maxWidth: .infinity, minHeight: 28)
                        .frame(width: fit?.widths[t])
                        .background {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(selected ? AnyShapeStyle(LinearGradient(colors: FF7Window.blue, startPoint: .top, endPoint: .bottom))
                                               : AnyShapeStyle(Color(white: 0.08)))
                        }
                        .overlay {
                            RoundedRectangle(cornerRadius: 6)
                                .strokeBorder(glow ? Self.gold.opacity(pulse ? 1 : 0.35) : selected ? Color(red: 0.86, green: 0.86, blue: 0.94) : Color(white: 0.3),
                                              lineWidth: glow ? 2 : 1.5)
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
    }
}

/// Tabs as wide as their words, all in one size, on a panel where equal tabs would break a word
/// (Side by side on the closed Duo and small iPhones: "Mate / ria").
struct TabFit {
    var size: CGFloat
    var widths: [PanelTab: CGFloat]

    /// nil where equal tabs do. `padding` and `least`: the equal tabs' own, each side, and the
    /// smallest their words are scaled to.
    @MainActor static func make(_ tabs: [PanelTab], width: CGFloat, spacing: CGFloat, padding: CGFloat, least: CGFloat) -> TabFit? {
        guard tabs.count > 1, width > 0 else { return nil }
        let room = width - spacing * CGFloat(tabs.count - 1)
        // the word's width in bold (the open tab's), so nothing moves when another tab opens
        let word = { (t: PanelTab, size: CGFloat) in
            t.title.split(separator: "\n").map { WordWidth.of(String($0), size, .bold) }.max() ?? 0
        }
        // (a hair more than the word: Text breaks it before it shrinks it the last bit)
        let equal = room / CGFloat(tabs.count) - padding * 2
        guard tabs.contains(where: { word($0, ($0.title.contains("\n") ? 10.5 : 12) * least) + 0.6 > equal }) else { return nil }
        var size: CGFloat = 10.5
        var words = tabs.map { word($0, size) }
        // 3 on each side of the word where there is room, 2.5 at the least
        while size > 7, words.reduce(0, +) + 5 * CGFloat(tabs.count) > room {
            size -= 0.25
            words = tabs.map { word($0, size) }
        }
        let spare = max(0, room - words.reduce(0, +)) / CGFloat(tabs.count)
        return TabFit(size: size, widths: Dictionary(uniqueKeysWithValues: zip(tabs, words.map { $0 + spare })))
    }
}

/// How wide a word is in the system font, remembered: the panel asks for the same few each time.
@MainActor enum WordWidth {
    private struct Key: Hashable { let word: String, size: CGFloat, weight: CGFloat }
    private static var known: [Key: CGFloat] = [:]

    static func of(_ word: String, _ size: CGFloat, _ weight: UIFont.Weight = .semibold) -> CGFloat {
        let key = Key(word: word, size: size, weight: weight.rawValue)
        if let w = known[key] { return w }
        if known.count > 2000 { known = [:] }      // a resized window asks for many sizes
        let w = (word as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: size, weight: weight)]).width
        known[key] = w
        return w
    }
}

/// A short line in a window, for a tab with nothing to show yet.
struct PanelNote: View {
    let text: String
    var body: some View {
        Looks { plain } new: { plain } top: { RemasterNote(text: text) }
    }

    private var plain: some View {
        Text(text)
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(CompanionPanel.soft)
            .multilineTextAlignment(.center)
            .padding(16)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ff7Window()
    }
}

/// Lays its children out left to right, wrapping onto new lines (the chips of a row).
struct ChipFlow: Layout {
    var spacing: CGFloat = 4

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, line: CGFloat = 0, widest: CGFloat = 0
        for v in subviews {
            let s = v.sizeThatFits(.unspecified)
            if x > 0 && x + s.width > width { y += line + spacing; x = 0; line = 0 }
            x += s.width + spacing
            line = max(line, s.height)
            widest = max(widest, x - spacing)
        }
        return CGSize(width: min(widest, width), height: y + line)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, line: CGFloat = 0
        for v in subviews {
            let s = v.sizeThatFits(.unspecified)
            if x > bounds.minX && x + s.width > bounds.maxX { y += line + spacing; x = bounds.minX; line = 0 }
            v.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(s))
            x += s.width + spacing
            line = max(line, s.height)
        }
    }
}

/// Battle, on Auto: each kind of enemy on the screen once, with what Sense would tell: level,
/// weaknesses, what it absorbs, voids or halves, what can be stolen, dropped or morphed, its
/// immunities and current statuses. With `numbers`, the HP and MP of each.
struct PanelEnemyDetails: View {
    let enemies: [CompanionSnapshot.Enemy]
    var esk = ESkills()
    /// On the status panel: whose waiting actions to show at the top (PendingStrip).
    var pending: CompanionSnapshot?
    /// On the status panel and in the side tray: each enemy's HP and MP under its kind's name (EnemyNumbers).
    /// Not in the battle tray, which has less room.
    var numbers = false
    @AppStorage(EnemySkills.alertsKey) private var eskillOn = true

    struct Kind: Identifiable {
        let id: String
        let all: [CompanionSnapshot.Enemy]
        var first: CompanionSnapshot.Enemy { all[0] }
        var count: Int { all.count }
    }

    private var kinds: [Kind] {
        var order: [String] = [], groups: [String: [CompanionSnapshot.Enemy]] = [:]
        for e in enemies {
            let k = e.name.isEmpty ? "#\(e.slot)" : e.name
            if groups[k] == nil { order.append(k) }
            groups[k, default: []].append(e)
        }
        return order.map { Kind(id: $0, all: groups[$0]!) }
    }

    var body: some View {
        Looks { plain } new: { plain } top: { RemasterEnemyDetails(kinds: kinds, esk: esk, eskillOn: eskillOn, pending: pending, numbers: numbers) }
    }

    private var plain: some View {
        VStack(spacing: 0) {
            if let pending { PendingStrip(state: pending).padding([.horizontal, .top], 6) }
            details
        }
        .ff7Window(enemy: true)
    }

    private var details: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                if enemies.isEmpty {
                    Text("No enemies left")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(CompanionPanel.soft)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 20)
                }
                ForEach(kinds) { k in
                    kind(k)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    @ViewBuilder
    private func kind(_ k: Kind) -> some View {
        let e = k.first
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(k.id).font(.system(size: 16, weight: .bold)).lineLimit(1).minimumScaleFactor(0.7)
                if k.count > 1 { Text("×\(k.count)").font(.system(size: 13, weight: .semibold)).foregroundStyle(CompanionPanel.soft) }
                Spacer(minLength: 6)
                if e.lv > 0 { Text("Lv \(e.lv)").font(.system(size: 12, weight: .semibold)).foregroundStyle(CompanionPanel.soft) }
            }
            if numbers { EnemyNumbers(enemies: k.all) }
            row("Weak", e.weak.isEmpty ? ["None"] : e.weak, fill: Color(red: 0.42, green: 0.12, blue: 0.12), text: Color(red: 1, green: 0.6, blue: 0.54))
            row("Absorbs", e.absorb, fill: Color(red: 0.05, green: 0.29, blue: 0.31), text: Color(red: 0.54, green: 0.94, blue: 0.94))
            row("Void", e.void, fill: Color(red: 0.16, green: 0.18, blue: 0.24), text: Color(red: 0.82, green: 0.83, blue: 0.88))
            row("Halves", e.half, fill: Color(red: 0.12, green: 0.19, blue: 0.38), text: Color(red: 0.66, green: 0.77, blue: 1))
            row("Steal", e.steal.isEmpty ? ["Nothing"] : e.steal, fill: nil, text: Color(red: 1, green: 0.82, blue: 0.29))
            row("Drops", e.drop.isEmpty ? ["Nothing"] : e.drop, fill: nil, text: .white)
            row("Morph", e.morph.isEmpty ? [] : [e.morph], fill: nil, text: Color(red: 0.88, green: 0.69, blue: 1))
            if eskillOn { ESkillLine(enemy: e, esk: esk) }
            row("Immune", e.immune, fill: Color(red: 0.16, green: 0.18, blue: 0.24), text: Color(red: 0.75, green: 0.77, blue: 0.82))
            row("Status", e.status, fill: Color(red: 0.29, green: 0.23, blue: 0.04), text: Color(red: 1, green: 0.88, blue: 0.5))
        }
    }

    /// A label and its chips (filled) or plain names; nothing when empty.
    @ViewBuilder
    private func row(_ label: String, _ items: [String], fill: Color?, text: Color) -> some View {
        if !items.isEmpty {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(label)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(CompanionPanel.soft)
                    .frame(width: 58, alignment: .leading)
                ChipFlow(spacing: 4) {
                    ForEach(items.indices, id: \.self) { i in
                        Text(items[i] + (fill == nil && i < items.count - 1 ? "," : ""))
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(text)
                            .padding(.horizontal, fill == nil ? 0 : 6)
                            .padding(.vertical, fill == nil ? 0 : 2)
                            .background {
                                if let fill { RoundedRectangle(cornerRadius: 5).fill(fill) }
                            }
                    }
                }
            }
        }
    }
}

/// The enemies of one kind, a line each: HP and MP in numbers, with the letter the enemy has over the
/// battle and in the lists of targets (BattleMenuView.listNames). The fallen are left out, as there.
struct EnemyNumbers: View {
    struct Line: Identifiable, Equatable {
        let id: Int
        let letter: String?
        let hp: Int, mhp: Int, mp: Int?, mmp: Int?
        /// For VoiceOver.
        var spoken: String {
            (letter.map { "\($0), " } ?? "") + "HP \(hp) of \(mhp)" + (mp.map { ", MP \($0) of \(mmp ?? $0)" } ?? "")
        }
    }

    static func lines(_ kind: [CompanionSnapshot.Enemy]) -> [Line] {
        let up = kind.filter { $0.hp > 0 }
        return zip(up, BattleMenuView.listNames(up)).map { e, name in
            Line(id: e.slot, letter: up.count > 1 ? String(name.suffix(1)) : nil, hp: e.hp, mhp: e.mhp, mp: e.mp, mmp: e.mmp)
        }
    }

    let enemies: [CompanionSnapshot.Enemy]
    @Environment(\.remastered) private var remastered

    var body: some View {
        let lines = Self.lines(enemies)
        if !lines.isEmpty {
            // the columns line up; on a narrow tray, where they don't fit, the letters are smaller
            ViewThatFits(in: .horizontal) {
                grid(lines, size: 14)
                grid(lines, size: 12)
                grid(lines, size: 10)
            }
        }
    }

    private func grid(_ lines: [Line], size: CGFloat) -> some View {
        Grid(alignment: .leadingFirstTextBaseline, horizontalSpacing: size, verticalSpacing: 3) {
            ForEach(lines) { l in
                GridRow {
                    // a modifier on the row would go to each cell: the HP speaks for the line
                    if let letter = l.letter { Text(letter).font(.system(size: size, weight: .bold)).foregroundStyle(.white).accessibilityHidden(true) }
                    figure("HP", l.hp, l.mhp, size).accessibilityLabel(l.spoken)
                    if let mp = l.mp { figure("MP", mp, l.mmp ?? mp, size).accessibilityHidden(true) }
                }
            }
        }
        .fixedSize()
    }

    private func figure(_ label: String, _ now: Int, _ most: Int, _ size: CGFloat) -> some View {
        let soft = remastered ? Remaster.soft : CompanionPanel.soft
        let number: Font = remastered ? .figure(size) : .system(size: size, weight: .semibold).monospacedDigit()
        let rest: Font = remastered ? .figure(size - 2, .semibold) : number
        return Text("\(Text(verbatim: label + " ").font(.system(size: size - 3, weight: .semibold)).foregroundStyle(soft))\(Text(verbatim: "\(now)").font(number).foregroundStyle(.white))\(Text(verbatim: "/\(most)").font(rest).foregroundStyle(soft))")
            .lineLimit(1)
    }
}

/// The Materia tab's plain list, for a game built by an engine that doesn't send the slots
/// (PanelMateria): each party member's equipped materia, level stars and AP toward the next level.
struct PanelMateriaList: View {
    let party: [CompanionSnapshot.Member]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                if party.isEmpty {
                    Text("The party's materia shows here once a game is loaded.")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(CompanionPanel.soft)
                }
                ForEach(party.indices, id: \.self) { i in
                    member(party[i])
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .scrollFade()
        .ff7Window()
    }

    @ViewBuilder
    private func member(_ m: CompanionSnapshot.Member) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(m.name).font(.system(size: 15, weight: .bold))
            if m.mat.isEmpty {
                Text("No materia").font(.system(size: 12, weight: .semibold)).foregroundStyle(CompanionPanel.soft)
            }
            ForEach(m.mat.indices, id: \.self) { k in
                let x = m.mat[k]
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(x.n).font(.system(size: 13, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.7)
                    if x.lvs > 1 {
                        Text(String(repeating: "★", count: min(x.lv, x.lvs)) + String(repeating: "☆", count: max(0, x.lvs - x.lv)))
                            .font(.system(size: 11))
                            .foregroundStyle(Color(red: 1, green: 0.82, blue: 0.29))
                    }
                    Spacer(minLength: 6)
                    Text(ap(x))
                        .font(.system(size: 12, weight: .semibold).monospacedDigit())
                        .foregroundStyle(x.nx == -1 ? Color(red: 1, green: 0.82, blue: 0.29) : CompanionPanel.soft)
                }
            }
        }
    }

    private func ap(_ x: CompanionSnapshot.Materia) -> String {
        switch x.nx {
        case -1: return "MASTER"
        case -2: return ""
        default: return "\(x.ap) / \(x.nx) AP"
        }
    }
}

/// Items: the inventory in the game's order, two columns, with counts.
struct PanelItems: View {
    let items: [CompanionSnapshot.Item]
    @Environment(\.remastered) private var remastered

    var body: some View {
        ScrollView {
            if items.isEmpty {
                Text("The inventory shows here once a game is loaded.")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(CompanionPanel.soft)
                    .padding(12)
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: remastered ? 5 : 14), count: 2), alignment: .leading, spacing: 5) {
                ForEach(items.indices, id: \.self) { i in
                    let it = items[i]
                    if remastered { RemasterLine(symbol: it.gear ? "shield.fill" : "cross.vial.fill", tint: it.gear ? Remaster.steel : Remaster.rgb(0xF2A63A), name: it.name, count: it.count) } else { HStack(spacing: 4) {
                        Text(it.name)
                            .foregroundStyle(it.gear ? CompanionPanel.soft : .white)
                            .lineLimit(1).minimumScaleFactor(0.7)
                        Spacer(minLength: 4)
                        Text("\(it.count)").foregroundStyle(CompanionPanel.soft)
                    }
                    .font(.system(size: 13, weight: .semibold).monospacedDigit()) }
                }
            }
            .padding(12)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .scrollFade()
        .ff7Window()
    }
}

/// Key items, in the game's order.
struct PanelKeyItems: View {
    let keys: [String]
    @Environment(\.remastered) private var remastered

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 5) {
                if keys.isEmpty {
                    Text("No key items yet")
                        .foregroundStyle(CompanionPanel.soft)
                }
                ForEach(keys.indices, id: \.self) { i in
                    if remastered { RemasterLine(symbol: "key.fill", tint: Remaster.gold, name: keys[i]) } else {
                        Text(keys[i]).lineLimit(1).minimumScaleFactor(0.7)
                    }
                }
            }
            .font(.system(size: 13, weight: .semibold))
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .scrollFade()
        .ff7Window()
    }
}
