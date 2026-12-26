import SwiftUI

/// The materia part of the snapshot (the core's materia_json).
extension CompanionSnapshot {
    /// One equipped materia: AP, AP for the next level (-1 mastered, -2 no levels), level and
    /// levels, and whether it sits in the armor. From a game built by an engine before the slots
    /// were sent, `slot` is -1.
    struct Materia: Equatable, Hashable {
        var n = "", ap = 0, nx = -2, lv = 1, lvs = 1, arm = 0
        /// 0-7 the weapon's slots, 8-15 the armor's.
        var slot = -1
        var kind = MateriaKind.independent
        /// The AP its present level began at.
        var from = 0
        /// The spells of a magic materia, and the game's own line about it.
        var spells: [Spell] = []
        var help = ""

        /// How far it is from this level to the next, 0-1.
        var progress: Double { nx > from ? min(1, max(0, Double(ap - from) / Double(nx - from))) : 0 }
    }
    struct Spell: Decodable, Equatable, Hashable {
        var name = "", learned = false
        init(from decoder: Decoder) throws {
            var c = try decoder.unkeyedContainer()   // ["Fire2", 0]
            name = try c.decode(String.self)
            learned = try c.decode(Int.self) == 1
        }
    }
}

extension CompanionSnapshot.Materia: Decodable {
    private enum CodingKeys: String, CodingKey { case n, ap, nx, lv, lvs, arm, s, k, pv, sp, h }
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        n = try c.decode(String.self, forKey: .n)
        ap = try c.decode(Int.self, forKey: .ap)
        nx = try c.decode(Int.self, forKey: .nx)
        lv = try c.decode(Int.self, forKey: .lv)
        lvs = try c.decode(Int.self, forKey: .lvs)
        arm = try c.decode(Int.self, forKey: .arm)
        slot = try c.decodeIfPresent(Int.self, forKey: .s) ?? -1
        kind = MateriaKind(rawValue: try c.decodeIfPresent(Int.self, forKey: .k) ?? 0) ?? .independent
        from = try c.decodeIfPresent(Int.self, forKey: .pv) ?? 0
        spells = try c.decodeIfPresent([CompanionSnapshot.Spell].self, forKey: .sp) ?? []
        help = (try c.decodeIfPresent(String.self, forKey: .h) ?? "").trimmingCharacters(in: .whitespaces)
    }
}

/// The five kinds of materia, in the game's own colours.
enum MateriaKind: Int {
    case independent, command, support, magic, summon
    var name: String { ["Independent", "Command", "Support", "Magic", "Summon"][rawValue] }
    var color: Color {
        let hex: UInt32 = [0xC668E0, 0xE8C022, 0x3FA9F0, 0x2FBE5C, 0xE0443C][rawValue]
        return Refined.rgb(hex)
    }
    /// The orb's dark edge.
    var deep: Color {
        let hex: UInt32 = [0x4C1560, 0x6B4A00, 0x0B3F78, 0x07501F, 0x5E0D10][rawValue]
        return Refined.rgb(hex)
    }
}

/// A weapon's and an armor's slots, by the numbers in the game's files: 0 none, 1 and 5 single,
/// 2 and 6 linked to the next one, 3 and 7 to the one before.
extension CompanionSnapshot.Member {
    var hasSlots: Bool { slots.count == 16 }
    func isSlot(_ i: Int) -> Bool { slots.indices.contains(i) && slots[i] != 0 }
    /// The slot this one is linked to.
    func linked(_ i: Int) -> Int? {
        guard slots.indices.contains(i) else { return nil }
        switch slots[i] {
        case 2, 6: return i % 8 < 7 && isSlot(i + 1) ? i + 1 : nil
        case 3, 7: return i % 8 > 0 && isSlot(i - 1) ? i - 1 : nil
        default: return nil
        }
    }
    func materia(in slot: Int) -> CompanionSnapshot.Materia? { mat.first { $0.slot == slot } }
    /// The materia in the slot linked to this one's.
    func partner(of m: CompanionSnapshot.Materia) -> CompanionSnapshot.Materia? { linked(m.slot).flatMap(materia(in:)) }
}

/// Materia: one party member at a time, their weapon's and armor's slots with the materia in them
/// as the game's menu draws them, linked slots joined; under them the chosen materia, then all of
/// theirs. A game built by an older engine doesn't send the slots: it keeps the plain list.
struct PanelMateria: View {
    let party: [CompanionSnapshot.Member]
    /// The member looked at, by the game's character number, and their chosen slot.
    @State private var member = -1
    @State private var slot = -1
    @Environment(\.refined) private var refined
    @Environment(\.remastered) private var remastered

    static let gold = Color(red: 1, green: 0.82, blue: 0.29)

    var body: some View {
        if let m = party.first(where: { $0.id == member }) ?? party.first, m.hasSlots {
            GeometryReader { g in
                let wide = g.size.width >= 700
                let tight = g.size.height < 300         // Side by side: the chosen materia in view under the slots
                ScrollViewReader { scroll in ScrollView {
                    VStack(alignment: .leading, spacing: tight ? 6 : 10) {
                        if party.count > 1 { picker(m, tight) }
                        let chosen = m.materia(in: slot) ?? m.mat.first
                        if wide {
                            HStack(alignment: .top, spacing: 20) {
                                VStack(alignment: .leading, spacing: 12) { gear(m, chosen, tight); detail(m, chosen) }
                                    .frame(width: (g.size.width - 44) * 0.5)
                                list(m, chosen) { slot = $0 }
                            }
                        } else {
                            gear(m, chosen, tight)
                            detail(m, chosen).id("chosen")
                            if m.mat.count > 1 {
                                // its details are above the list, maybe scrolled away
                                list(m, chosen) { i in
                                    withAnimation(.easeInOut(duration: 0.2)) { slot = i; scroll.scrollTo("chosen", anchor: .top) }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 12).padding(.vertical, tight ? 7 : 12)
                }.scrollFade() }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ff7Window()
        } else {
            PanelMateriaList(party: party)
        }
    }

    // ---- who ---------------------------------------------------------------------------------

    private func picker(_ now: CompanionSnapshot.Member, _ tight: Bool) -> some View {
        HStack(spacing: 6) {
            ForEach(party, id: \.id) { m in
                let on = m.id == now.id
                Button { member = m.id; slot = -1 } label: {
                    HStack(spacing: 6) {
                        PortraitView(member: m).frame(height: tight ? 26 : 30)
                        Text(m.name).font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(on ? .white : CompanionPanel.soft)
                            .lineLimit(1).minimumScaleFactor(0.6)
                    }
                    .padding(.horizontal, 5).padding(.vertical, tight ? 3 : 4)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background {
                        RoundedRectangle(cornerRadius: refined ? Refined.cellCorner : 7)
                            .fill(on ? (refined ? Refined.raised : Color.white.opacity(0.16)) : .clear)
                            .opacity(remastered ? 0 : 1)
                    }
                    .opacity(remastered ? 0 : 1)
                    .overlay { if remastered { RemasterPick(member: m, on: on) } }
                    .contentShape(Rectangle())
                }
                .buttonStyle(PanelKeyStyle())
                .accessibilityLabel(m.name)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
    }

    // ---- the weapon and the armor ------------------------------------------------------------

    private func gear(_ m: CompanionSnapshot.Member, _ chosen: CompanionSnapshot.Materia?, _ tight: Bool) -> some View {
        VStack(alignment: .leading, spacing: tight ? 4 : 8) {
            row("Weapon", m.wpn, 0, m, chosen, tight)
            row("Armor", m.arm, 8, m, chosen, tight)
        }
    }

    private func named(_ what: String, _ name: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(what).font(.system(size: 11, weight: .semibold)).foregroundStyle(CompanionPanel.soft)
            Text(name.isEmpty ? "None" : name).font(.system(size: 13, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.7)
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func row(_ what: String, _ name: String, _ first: Int, _ m: CompanionSnapshot.Member, _ chosen: CompanionSnapshot.Materia?, _ tight: Bool) -> some View {
        VStack(alignment: .leading, spacing: tight ? 0 : 2) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                named(what, name)
                if first == 8 && !m.acc.isEmpty {       // the accessory has no slots: beside the armor
                    Spacer(minLength: 0)
                    named("Accessory", m.acc)
                }
            }
            if (first..<first + 8).contains(where: m.isSlot) {
                // eight places whatever the gear has, so the slots stand in the same spots for all
                HStack(spacing: 0) {
                    ForEach(first..<first + 8, id: \.self) { i in
                        if m.isSlot(i) {
                            place(i, m, chosen, tight).frame(maxWidth: 52)
                        } else {
                            Color.clear.frame(maxWidth: 52, maxHeight: 1)
                        }
                    }
                }
            } else {
                Text("No slots").font(.system(size: 12, weight: .semibold)).foregroundStyle(CompanionPanel.soft)
            }
        }
    }

    private func place(_ i: Int, _ m: CompanionSnapshot.Member, _ chosen: CompanionSnapshot.Materia?, _ tight: Bool) -> some View {
        let x = m.materia(in: i), to = m.linked(i), on = x != nil && x?.slot == chosen?.slot
        let mine = chosen.map { $0.slot == i || $0.slot == to } ?? false
        return Button { slot = i } label: {
            MateriaOrb(kind: x?.kind, chosen: on)
                .frame(maxWidth: .infinity).frame(height: tight ? 34 : 38)
                .background {
                    // the link, half of it from each of the two slots
                    if let to {
                        GeometryReader { g in
                            let half = g.size.width / 2 - MateriaOrb.size / 2 + 1
                            let lit = mine && x != nil && m.materia(in: to) != nil
                            Looks { link(lit, max(0, half)) } new: { link(lit, max(0, half)) } top: { RemasterLink(lit: lit).frame(width: max(0, half) + 3, height: 9) }
                                .position(x: to > i ? g.size.width - half / 2 : half / 2, y: g.size.height / 2)
                        }
                    }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(PanelKeyStyle())
        .allowsHitTesting(x != nil)         // not `.disabled`: Classic's `.plain` would dim the ring and half the link
        .accessibilityRemoveTraits(x == nil ? .isButton : [])
        .accessibilityLabel(x?.n ?? "Empty slot")
        .accessibilityValue(to.map { "Linked with \(m.materia(in: $0)?.n ?? "an empty slot")" } ?? "")
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func link(_ lit: Bool, _ width: CGFloat) -> some View {
        Rectangle().fill(lit ? Self.gold : Refined.rgb(0xAEB4C8)).frame(width: width, height: 4)
    }

    // ---- the chosen one ----------------------------------------------------------------------

    @ViewBuilder
    private func detail(_ m: CompanionSnapshot.Member, _ chosen: CompanionSnapshot.Materia?) -> some View {
        if let x = chosen {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    MateriaOrb(kind: x.kind, ring: false, size: 20)
                    Text(x.n).font(.system(size: 16, weight: .bold)).lineLimit(1).minimumScaleFactor(0.7)
                    Spacer(minLength: 6)
                    MateriaStars(materia: x, size: 14)
                }
                if let p = m.partner(of: x) {
                    HStack(spacing: 6) {
                        Image(systemName: "link").font(.system(size: 11, weight: .bold)).foregroundStyle(Self.gold).accessibilityHidden(true)
                        Text("Linked with").foregroundStyle(CompanionPanel.soft)
                        Text(p.n)
                    }
                    .font(.system(size: 13, weight: .semibold)).lineLimit(1)
                    .accessibilityElement(children: .combine)
                }
                if x.nx > 0 {
                    VStack(spacing: 4) {
                        HStack {
                            Text("To next level").foregroundStyle(CompanionPanel.soft)
                            Spacer(minLength: 6)
                            Text("\(max(0, x.nx - x.ap)) AP").monospacedDigit()
                        }
                        .font(.system(size: 12, weight: .semibold))
                        CompanionPanel.bar(x.progress, x.kind.color, height: 5)
                    }
                    .accessibilityElement(children: .combine)
                } else if x.nx == -1 {
                    Text("MASTER").font(.system(size: 13, weight: .bold)).foregroundStyle(Self.gold)
                }
                if x.spells.isEmpty {
                    if !x.help.isEmpty {
                        Text(x.help).font(.system(size: 13, weight: .medium)).fixedSize(horizontal: false, vertical: true)
                    }
                } else {
                    ChipFlow(spacing: 12) {
                        ForEach(x.spells, id: \.self) { s in
                            Text(s.name).font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(s.learned ? .white : Refined.rgb(0x7F88AB))
                                .accessibilityLabel(s.learned ? s.name : "\(s.name), not learned yet")
                        }
                    }
                }
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background { Looks {
                RoundedRectangle(cornerRadius: 7).fill(Color.black.opacity(0.22))
            } new: {
                RoundedRectangle(cornerRadius: Refined.cellCorner).fill(Refined.raised)
            } top: { RemasterMateriaGround(kind: x.kind) } }
        } else {
            Text("No materia").font(.system(size: 13, weight: .semibold)).foregroundStyle(CompanionPanel.soft)
        }
    }

    // ---- all of them -------------------------------------------------------------------------

    private func list(_ m: CompanionSnapshot.Member, _ chosen: CompanionSnapshot.Materia?, pick: @escaping (Int) -> Void) -> some View {
        VStack(spacing: 0) {
            ForEach(m.mat, id: \.slot) { x in
                Button { pick(x.slot) } label: {
                    HStack(spacing: 7) {
                        MateriaOrb(kind: x.kind, ring: false, size: 13)
                        Text(x.n).font(.system(size: 13, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.7)
                            .foregroundStyle(x.slot == chosen?.slot ? Self.gold : .white)
                        MateriaStars(materia: x, size: 10)
                        Spacer(minLength: 6)
                        Text(x.nx == -1 ? "MASTER" : x.nx > 0 ? "\(max(0, x.nx - x.ap)) to go" : "")
                            .font(.system(size: 12, weight: .semibold).monospacedDigit())
                            .foregroundStyle(x.nx == -1 ? Self.gold : CompanionPanel.soft)
                            .lineLimit(1).fixedSize()
                    }
                    .frame(minHeight: 28)
                    .contentShape(Rectangle())
                }
                .buttonStyle(PanelKeyStyle())
                .accessibilityAddTraits(x.slot == chosen?.slot ? .isSelected : [])
            }
        }
    }
}

/// A slot's ring with its materia, or the materia alone (`ring` false); `kind` nil: empty.
struct MateriaOrb: View {
    static let size: CGFloat = 30
    let kind: MateriaKind?
    var ring = true
    var chosen = false
    var size = MateriaOrb.size

    var body: some View {
        Looks { plain } new: { plain } top: { RemasterOrb(kind: kind, socket: ring, chosen: chosen, size: size) }
    }

    private var plain: some View {
        ZStack {
            if ring {
                Circle().fill(Refined.rgb(0x0A0E1E))
                Circle().strokeBorder(chosen ? PanelMateria.gold : Refined.rgb(0xAEB4C8), lineWidth: chosen ? 3 : 2)
            }
            if let kind {
                Circle()
                    .fill(RadialGradient(colors: [.white, kind.color, kind.deep], center: UnitPoint(x: 0.35, y: 0.3), startRadius: 0, endRadius: size * 0.55))
                    .padding(ring ? 5 : 0)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// Its level as stars, in the materia's colour (none for one without levels).
struct MateriaStars: View {
    let materia: CompanionSnapshot.Materia
    let size: CGFloat

    var body: some View {
        if materia.lvs > 1 {
            HStack(spacing: 1) {
                ForEach(0..<materia.lvs, id: \.self) { i in
                    Image(systemName: "star.fill").font(.system(size: size))
                        .foregroundStyle(i < materia.lv ? materia.kind.color : Color.white.opacity(0.18))
                }
            }
            .fixedSize()
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Level \(materia.lv) of \(materia.lvs)")
        }
    }
}
