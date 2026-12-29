import SwiftUI

/// The status panel's and the trays' pieces in Remastered (RemasterLook.swift has what they are made
/// of). Each stands where Refined's does and says the same.

// ---- the party -----------------------------------------------------------------------------------

/// A party member outside battle: the face at the window's left end, then name and level, HP, MP and
/// Limit with their gauges. Everything grows on a tall panel.
struct RemasterMember: View {
    let member: CompanionSnapshot.Member?

    var body: some View {
        ZStack {
            RemasterGround(framed: false).opacity(member == nil ? 0.45 : 1)
            if let m = member {
                GeometryReader { g in card(m, g.size) }
                    .clipShape(RoundedRectangle(cornerRadius: Remaster.corner, style: .continuous))
            }
            WindowFrame().opacity(member == nil ? 0.35 : 1)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func card(_ m: CompanionSnapshot.Member, _ s: CGSize) -> some View {
        let k = min(1.65, max(0.74, min(s.height / 98, s.width / 350)))
        let face = min(s.height * 0.98, s.width * 0.29), light = Remaster.light(m.id)
        let tight = s.height < 62
        return HStack(spacing: 0) {
            FaceCut(member: m, limitReady: m.limit >= 255).frame(width: face)
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline, spacing: 5) {
                    Text(m.name).font(.system(size: 17.5 * k, weight: .bold)).lineLimit(1).minimumScaleFactor(0.7)
                    if m.hp <= 0 {
                        Text("KO").font(.tag(10 * k)).foregroundStyle(Remaster.ink)
                            .padding(.horizontal, 5).background(Capsule().fill(Remaster.alarm))
                    }
                    Spacer(minLength: 6)
                    Text("\(Text("LV ").font(.tag(10.5 * k)).foregroundStyle(Remaster.label))\(Text("\(m.lv)").font(.figure(17 * k)))")
                }
                Spacer(minLength: 1)
                HStack(alignment: .bottom, spacing: 12 * k) {
                    stat("HP", m.hp, m.mhp, Remaster.hpBar(Double(m.hp) / Double(m.mhp)), 20 * k, k).frame(width: s.width * 0.34)
                    stat("MP", m.mp, m.mmp, Remaster.mp, 16.5 * k, k)
                }
                Spacer(minLength: 2)
                HStack(spacing: 7 * k) {
                    Text("LIMIT \(m.limlv)").font(.tag(9.5 * k)).foregroundStyle(Remaster.limit).fixedSize()
                    RemasterGauge(fraction: Double(m.limit) / 255, colors: Remaster.limitBar, height: max(3, 4 * k), prism: true)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Limit level \(m.limlv), \(Int(Double(m.limit) / 2.55)) percent")
            }
            .padding(.leading, 9 * k).padding(.trailing, 13).padding(.vertical, tight ? 4 : 8 * k)
        }
        .background(alignment: .leading) {      // the character's light on the glass
            LinearGradient(colors: [light.opacity(0.28), .clear], startPoint: .leading, endPoint: .trailing).frame(width: s.width * 0.75)
        }
    }

    private func stat(_ label: String, _ cur: Int, _ most: Int, _ colors: [Color], _ size: CGFloat, _ k: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 2 * k) {
            RemasterAmount(label: label, cur: cur, most: most, size: size)
            RemasterGauge(fraction: Double(cur) / Double(max(1, most)), colors: colors, height: 5 * k, trail: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// The ATB in Remastered: a gold gauge along a box's lower edge. Full and free to act, the whole frame
/// is gold; red while a command waits its turn.
private struct AtbEdge: ViewModifier {
    let member: CompanionSnapshot.Member
    let ready: Bool
    var corner = Remaster.cell
    var active = false

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .bottom) {
                if !active && !member.queued && member.atb >= 0 {
                    WithAtb(member: member, ready: ready) { RemasterGauge(fraction: $0, colors: Remaster.atb, height: 3, live: true) }
                        .padding(.horizontal, corner * 0.6).padding(.bottom, 1.5)
                }
            }
            .overlay {
                if active {
                    WindowFrame(corner: corner, width: 1.4, colors: WindowFrame.green)
                } else if member.queued {
                    WindowFrame(corner: corner, width: 1.2, colors: WindowFrame.red)
                } else if ready {
                    WindowFrame(corner: corner, width: 1.2, colors: WindowFrame.gold)
                } else {
                    WindowFrame(corner: corner, width: 1, colors: WindowFrame.steel)     // over the face too
                }
            }
            .animation(.easeOut(duration: 0.2), value: ready)
    }
}

/// What stands beside a name: an hourglass while a command waits, a gold arrow when a tap gives them
/// the menu.
private struct TurnSign: View {
    let member: CompanionSnapshot.Member
    let ready: Bool
    var size: CGFloat = 9
    var body: some View {
        if member.queued {
            Image(systemName: "hourglass").font(.system(size: size, weight: .bold)).foregroundStyle(Remaster.alarm).accessibilityHidden(true)
        } else if ready {
            Image(systemName: "chevron.right.2").font(.system(size: size, weight: .heavy)).foregroundStyle(Remaster.gold).accessibilityHidden(true)
        }
    }
}

/// A party member in battle: the battle tray's rows, and the three boxes over the enemies' details.
struct RemasterStrip: View {
    let member: CompanionSnapshot.Member?
    let active: Bool, ready: Bool
    let limit: Double?

    var body: some View {
        GeometryReader { g in
            if let m = member { row(m, g.size) }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            RemasterGround(kind: .group, colors: active ? Remaster.turnColors : nil, corner: Remaster.cell).opacity(member == nil ? 0.4 : 1)
        }
        .modifier(OptionalAtb(member: member, ready: ready, active: active))
        .clipShape(RoundedRectangle(cornerRadius: Remaster.cell, style: .continuous))
    }

    private struct OptionalAtb: ViewModifier {
        let member: CompanionSnapshot.Member?
        let ready: Bool, active: Bool
        func body(content: Content) -> some View {
            if let member { content.modifier(AtbEdge(member: member, ready: ready, active: active)) } else { content }
        }
    }

    private func row(_ m: CompanionSnapshot.Member, _ s: CGSize) -> some View {
        let tray = limit != nil, tall = s.height >= 44
        let face = min(s.height * (tall ? 0.8 : 1.15), s.width * 0.26)
        let low = s.height < 34, least = s.height < 29      // least: the tray on the shortest phones
        let size: CGFloat = least ? 10.5 : low ? 11.5 : s.width < 112 ? 11.5 : 12.5
        return HStack(spacing: 0) {
            FaceCut(member: m, light: active ? Remaster.turn : nil, limitReady: (limit ?? 0) >= 1).frame(width: face)
            VStack(alignment: .leading, spacing: tray && tall ? 1 : least ? -3 : low ? -2 : -1) {
                if tray && !(tall && s.width < 150) {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        name(m, size); Spacer(minLength: 2)
                        RemasterAmount(cur: m.hp, most: m.mhp, size: least ? 11.5 : size + 1.5).layoutPriority(1)
                    }
                    HStack(spacing: 6) {
                        gauges(m, tall: tall); Spacer(minLength: 0)
                        RemasterAmount(label: "MP", cur: m.mp, most: m.mmp, size: least ? 9.5 : size - 1.5, color: Remaster.soft)
                    }
                } else {
                    name(m, size)
                    RemasterAmount(cur: m.hp, most: m.mhp, size: size + 1)
                    RemasterAmount(label: "MP", cur: m.mp, most: m.mmp, size: size - 1.5, color: Remaster.soft)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.leading, 4).padding(.trailing, 7).padding(.bottom, active || m.queued ? 0 : low ? 4 : 3)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
        .background { if active { SheenLight(strength: 0.12) } }
    }

    private func name(_ m: CompanionSnapshot.Member, _ size: CGFloat) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            if active { TurnMark(size: 9) }
            Text(m.name).font(.system(size: size, weight: .bold)).lineLimit(1).minimumScaleFactor(0.6)
                .foregroundStyle(active ? Remaster.turn : .white)
            TurnSign(member: m, ready: ready, size: 8.5)
        }
    }

    /// The Limit's gauge, and Barrier's and MBarrier's while either is up: the tray has the game's own
    /// windows, which show them, under it.
    @ViewBuilder
    private func gauges(_ m: CompanionSnapshot.Member, tall: Bool) -> some View {
        if let l = limit {
            VStack(spacing: 1.5) {
                RemasterGauge(fraction: l, colors: Remaster.limitBar, height: tall ? 4 : 3, prism: true)
                    .accessibilityLabel(l >= 1 ? "Limit ready" : "Limit \(Int(l * 100)) percent")
                if BarrierBars.up(m) { BarrierBars(member: m, height: 1.5) }
            }
            .frame(maxWidth: 76)
        }
    }
}

/// Whose turn it is, and the other two beside it (CompanionPanel.turnStrip).
struct RemasterTurnCard: View {
    let state: CompanionSnapshot
    let others: [Int]
    let next: Int?
    var slim = false
    var height: CGFloat = 60

    var body: some View {
        if slim {
            VStack(spacing: 4) {
                mine.frame(height: 51)
                if !others.isEmpty {
                    HStack(spacing: 4) { ForEach(others, id: \.self) { other($0, slim: true) } }.frame(height: 45)
                }
            }
        } else {
            GeometryReader { g in
                // the others' boxes give way on a narrow panel (side by side), so nothing is cut off
                HStack(spacing: 5) {
                    mine
                    if !others.isEmpty {
                        let w = min(156, max(118, (g.size.width - 75) * 0.42))
                        VStack(spacing: 4) { ForEach(others, id: \.self) { other($0, slim: false, narrow: w < 136) } }.frame(width: w)
                    }
                }
            }
            .frame(height: height)
        }
    }

    private var mine: some View {
        let who = state.bm.who, me = state.party[who], lim = state.bm.limit(who)
        return ZStack {
            RemasterGround(colors: Remaster.turnColors, framed: false)
            GeometryReader { g in
                let narrow = g.size.width < 168
                HStack(spacing: 0) {
                    FaceCut(member: me, light: Remaster.turn, limitReady: lim >= 1).frame(width: min(g.size.height * 1.02, g.size.width * (narrow ? 0.29 : 0.32)))
                    figures(me, lim, g.size, narrow: narrow)
                        .padding(.leading, narrow ? 5 : 6).padding(.trailing, narrow ? 7 : 10)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                        .id(who)        // the next member's figures are not a change of these: no roll
                }
            }
            SheenLight()
            WindowFrame(colors: WindowFrame.green)
        }
        .clipShape(RoundedRectangle(cornerRadius: Remaster.corner, style: .continuous))
    }

    /// Name, HP and MP one under the other, with the gauges the height allows. A low, wide card has HP
    /// and MP side by side; a narrow one keeps the first line for the name.
    @ViewBuilder
    private func figures(_ me: CompanionSnapshot.Member, _ lim: Double, _ s: CGSize, narrow: Bool) -> some View {
        let tall = s.height >= 68, flat = s.height < 56 || (!tall && s.width >= 236)
        let limit = RemasterGauge(fraction: lim, colors: Remaster.limitBar, height: 4, prism: true).frame(minWidth: 12)
            .accessibilityLabel(lim >= 1 ? "Limit ready" : "Limit \(Int(lim * 100)) percent")
        let health = RemasterGauge(fraction: Double(me.hp) / Double(me.mhp), colors: Remaster.hpBar(Double(me.hp) / Double(me.mhp)), height: 4, trail: true)
        VStack(alignment: .leading, spacing: tall ? 1.5 : 0) {
            HStack(spacing: narrow ? 3.5 : 5) {
                TurnMark(size: narrow ? 9 : 11)
                Text(me.name).font(.system(size: narrow ? 14 : tall ? 17 : 15.5, weight: .bold)).foregroundStyle(Remaster.turn)
                    .lineLimit(1).minimumScaleFactor(0.55).layoutPriority(1)
                    .accessibilityLabel("\(me.name)'s turn")
                if !narrow {
                    if lim >= 1 { Text("LIMIT").font(.tag(10)).foregroundStyle(Remaster.limit).fixedSize() }
                    limit
                }
            }
            if flat {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    RemasterAmount(label: "HP", cur: me.hp, most: me.mhp, size: 15.5)
                    Spacer(minLength: 0)
                    RemasterAmount(label: "MP", cur: me.mp, most: me.mmp, size: 13)
                }
                health.padding(.top, 1)
            } else {
                RemasterAmount(label: narrow ? "" : "HP", cur: me.hp, most: me.mhp, size: narrow ? 16 : tall ? 18 : 16)
                if tall { health }
                if narrow {
                    HStack(spacing: 5) { RemasterAmount(label: "MP", cur: me.mp, most: me.mmp, size: 12, showsMost: false).fixedSize(); limit }
                } else {
                    RemasterAmount(label: "MP", cur: me.mp, most: me.mmp, size: 13)
                }
            }
        }
    }

    private func other(_ i: Int, slim: Bool, narrow: Bool = false) -> some View {
        let m = state.party[i], canSwitch = CompanionPanel.ready(m), upNext = i == next && m.hp > 0
        let tag = Text("NEXT").font(.tag(9)).foregroundStyle(Remaster.gold).fixedSize()
        return HStack(spacing: 0) {
            GeometryReader { g in FaceCut(member: m, limitReady: state.bm.limit(i) >= 1).frame(width: g.size.width, height: g.size.height) }
                .frame(width: slim ? 26 : 27)
            VStack(alignment: .leading, spacing: slim ? -1.5 : -0.5) {
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text(m.name).font(.system(size: 11, weight: .bold)).lineLimit(1).minimumScaleFactor(0.6)
                    Spacer(minLength: 1)
                    if narrow { TurnSign(member: m, ready: false, size: 8) }
                    if slim || narrow { if upNext { tag } } else { RemasterAmount(cur: m.hp, most: m.mhp, size: 12.5).layoutPriority(1) }
                }
                if narrow {
                    ViewThatFits(in: .horizontal) {
                        ForEach([true, false], id: \.self) { all in
                            HStack(alignment: .firstTextBaseline, spacing: 4) {
                                RemasterAmount(cur: m.hp, most: m.mhp, size: 11.5).fixedSize()
                                Spacer(minLength: 0)
                                RemasterAmount(label: "MP", cur: m.mp, most: m.mmp, size: 10, showsMost: all, color: Remaster.soft).fixedSize()
                            }
                        }
                    }
                } else if slim {
                    RemasterAmount(cur: m.hp, most: m.mhp, size: 11.5)
                    RemasterAmount(label: "MP", cur: m.mp, most: m.mmp, size: 10, color: Remaster.soft)
                } else {
                    HStack(alignment: .firstTextBaseline, spacing: 3) {
                        if upNext { tag }
                        TurnSign(member: m, ready: false, size: 8)
                        Spacer(minLength: 1)
                        RemasterAmount(label: "MP", cur: m.mp, most: m.mmp, size: 10.5, color: Remaster.soft)
                    }
                }
            }
            .padding(.leading, 4).padding(.trailing, 7).padding(.bottom, m.queued ? 0 : 2.5)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { RemasterGround(kind: .group, corner: Remaster.cell) }
        .modifier(AtbEdge(member: m, ready: canSwitch))
        .clipShape(RoundedRectangle(cornerRadius: Remaster.cell, style: .continuous))
        .contentShape(Rectangle())
        .onTapGesture { if canSwitch { PanelTaps.tap(); BattleTap.switchTo(slot: i) } }
        .accessibilityHint(m.queued ? "Command chosen, waiting to act" : canSwitch ? "Switches the battle menu to this character" : upNext ? "Next to act" : "")
    }
}

// ---- the battle menu -------------------------------------------------------------------------------

/// A battle command: dark glass in the command's colour, its symbol on a slanted tile at the left and
/// large and faint at the right. The one the cursor is on lights up. On small keys the symbol goes
/// over the word or away, as in Refined.
struct RemasterCommand: View {
    let id: Int
    let label: String
    let size: CGSize
    let small: Bool
    let on: Bool
    var sideways = false
    var tight = false

    var body: some View {
        let c = Remaster.command(id), limit = id == 0x14
        let r = Self.corner(size), shape = RoundedRectangle(cornerRadius: r, style: .continuous)
        let grow = min(1.35, max(1, size.height / 54))
        let wide = !small && !tight && !sideways && size.width >= 128 && size.width > size.height * 1.6
        ZStack {
            shape.fill(LinearGradient(colors: on ? [Remaster.mix(c.accent, 0x0A1026, 0.3), Remaster.mix(c.accent, 0x0A1026, 0.55)]
                                                 : [Remaster.mix(c.accent, 0x0A1026, 0.66), Remaster.mix(c.accent, 0x080C1E, 0.86)],
                                      startPoint: .topLeading, endPoint: .bottomTrailing))
            if wide { face(c, grow, limit) } else { word(c, grow) }
            // light from above, and the edge
            shape.fill(LinearGradient(stops: [.init(color: .white.opacity(on ? 0.26 : 0.14), location: 0), .init(color: .white.opacity(0.02), location: 0.5), .init(color: .clear, location: 0.51)], startPoint: .top, endPoint: .bottom))
            if limit {
                PrismLight().mask(shape.strokeBorder(lineWidth: 3))
            } else {
                shape.strokeBorder(LinearGradient(colors: [Remaster.mix(c.accent, 0xFFFFFF, 0.55), Remaster.mix(c.accent, 0x0A1026, 0.35).opacity(0.8)], startPoint: .top, endPoint: .bottom), lineWidth: 1)
            }
        }
        .frame(width: size.width, height: size.height)
        .clipShape(shape)
        .animation(.easeOut(duration: 0.12), value: on)
    }

    static func corner(_ size: CGSize) -> CGFloat { min(Remaster.corner, min(size.width, size.height) * 0.28) }

    private func face(_ c: (accent: UInt32, symbol: String), _ grow: CGFloat, _ limit: Bool) -> some View {
        let tile = min(size.height * 1.12, 62), lean = size.height * 0.2
        return HStack(spacing: 0) {
                ZStack {
                    if limit {
                        PrismLight().clipShape(Leaning(lean: lean, straightLeft: true))
                    } else {
                        Leaning(lean: lean, straightLeft: true)
                            .fill(LinearGradient(colors: [Remaster.mix(c.accent, 0xFFFFFF, 0.12), Remaster.mix(c.accent, 0x0A1026, 0.42)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    }
                    Image(systemName: c.symbol).font(.system(size: min(24, size.height * 0.44), weight: .semibold))
                        .foregroundStyle(.white).shadow(color: .black.opacity(0.45), radius: 1.5, y: 1)
                        .offset(x: -lean * 0.3)
                        .accessibilityHidden(true)
                }
                .frame(width: tile)
                Text(label).font(.system(size: 16.5 * grow, weight: .bold)).foregroundStyle(.white)
                    .lineLimit(1).minimumScaleFactor(0.55)
                    .shadow(color: .black.opacity(0.5), radius: 1, y: 1)
                    .padding(.leading, 9).padding(.trailing, 6)
                    .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(width: size.width, height: size.height)
        .background(alignment: .trailing) {
            Image(systemName: c.symbol).font(.system(size: size.height * 1.02, weight: .bold))
                .foregroundStyle(Remaster.mix(c.accent, 0xFFFFFF, 0.3).opacity(on ? 0.3 : 0.15))
                .offset(x: size.height * 0.1, y: size.height * 0.12)
                .accessibilityHidden(true)
        }
    }

    private func word(_ c: (accent: UInt32, symbol: String), _ grow: CGFloat) -> some View {
        let font = Font.system(size: (small ? 13 : 16) * (size.width < 76 ? 1 : grow), weight: .bold)
        let word = Text(label).font(font).lineLimit(1).minimumScaleFactor(0.55)
        let tint = Remaster.mix(c.accent, 0xFFFFFF, 0.45)
        return Group {
            if sideways {
                SidewaysWord(label: label, symbol: c.symbol)
            } else if tight {
                TightWord(label: label, box: size)
            } else if size.width >= size.height * 2.6 {      // one wide column
                HStack(spacing: 7) { Image(systemName: c.symbol).font(font).foregroundStyle(tint).accessibilityHidden(true); word }
            } else if size.height >= 40 {       // by height alone, so a grid's keys all have it or none has
                let big = size.height > size.width && size.height >= 62
                VStack(spacing: big ? 7 : 2) {
                    Image(systemName: c.symbol).font(.system(size: big ? min(24, size.width * 0.34) : min(22, size.height * 0.34), weight: .semibold))
                        .frame(height: big ? nil : size.height * 0.36).foregroundStyle(tint).accessibilityHidden(true)
                    word
                }
            } else {
                word
            }
        }
        .foregroundStyle(.white)
        .shadow(color: .black.opacity(0.5), radius: 1, y: 1)
        .padding(.horizontal, tight ? 0 : 4)     // TightWord has its own
    }
}

/// A line of an open list: a spell with its element's symbol and MP, an item with its count, a Limit.
struct RemasterEntry: View {
    let entry: BattleMenuState.Entry
    /// The list's window (BattleMenuState.st).
    let window: Int
    let on: Bool
    let height: CGFloat
    /// Not on the tray's narrow cells of items and Limits: they are all of a kind, and the names need the room.
    var symbol = true

    var body: some View {
        let off = entry.g == 1, el = Remaster.element(entry.e)
        let art: (symbol: String, color: UInt32) = el.map { ($0.symbol, $0.color) }
            ?? (window == 5 ? ("cross.vial.fill", 0xF2A63A) : window == 7 ? ("flame.fill", 0xA47CFF) : window == 0x18 ? ("bolt.fill", 0xFF9AD4) : ("sparkles", 0xBAC6EA))
        HStack(spacing: symbol ? 6 : 3) {
            if symbol {
                Image(systemName: art.symbol).font(.system(size: 12, weight: .semibold)).foregroundStyle(Remaster.rgb(art.color))
                    .frame(width: 16).accessibilityHidden(true)
            }
            if symbol {
                Text(entry.n).font(.system(size: 13.5, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.55)
            } else {        // a long name on two lines before it gets too small to read
                ViewThatFits(in: .horizontal) {
                    ForEach([13.5, 11.5], id: \.self) { Text(entry.n).font(.system(size: $0, weight: .semibold)).lineLimit(1).fixedSize() }
                    Text(entry.n).font(.system(size: 11, weight: .semibold)).lineLimit(2).lineSpacing(-2).minimumScaleFactor(0.7)
                }
            }
            Spacer(minLength: 0)
            if !entry.c.isEmpty {
                Text("\(Text(window == 5 ? "\u{00D7}" : "").font(.figure(11, .semibold)).foregroundStyle(Remaster.soft))\(Text(entry.c).font(.figure(symbol ? 14 : 12.5)))")
                    .foregroundStyle(window == 5 ? .white : Remaster.label).lineLimit(1).fixedSize()
            }
        }
        .padding(.leading, 7).padding(.trailing, symbol ? 9 : 7)
        .frame(maxWidth: .infinity, minHeight: height)
        .background {
            RemasterGround(kind: .cell, highlight: on ? Remaster.gold.opacity(0.2) : nil)
            RoundedRectangle(cornerRadius: Remaster.cell, style: .continuous)
                .fill(LinearGradient(colors: [Remaster.rgb(art.color).opacity(0.34), .clear], startPoint: .leading, endPoint: .center))
        }
        .opacity(off ? 0.42 : 1)
    }
}

/// Somebody to aim at: an enemy with the HP it has left, or one of the party with their face.
struct RemasterTarget: View {
    let name: String
    var member: CompanionSnapshot.Member?
    var foe: CompanionSnapshot.Enemy?
    var badge: (String, Color)?
    let on: Bool, can: Bool, big: Bool
    let height: CGFloat

    var body: some View {
        HStack(spacing: 0) {
            if let m = member, height >= 26 {
                FaceCut(member: m).frame(width: min(height * 0.95, 46))
            }
            Group {
                if foe != nil && height >= 30 {
                    ViewThatFits(in: .horizontal) { lines(whole: true); narrow }
                } else {
                    lines(whole: false)
                }
            }
            .padding(.leading, member == nil ? 13 : 6).padding(.trailing, 9)      // 13: clear of the glove
        }
        .foregroundStyle(can ? .white : Remaster.soft)
        .frame(maxWidth: .infinity, minHeight: height, maxHeight: height)
        .background { RemasterGround(kind: .cell, colors: member == nil ? Remaster.foeColors : [0x24479E, 0x16285E, 0x182C68, 0x0B1534], highlight: on ? Remaster.gold.opacity(0.2) : nil, frame: [.white.opacity(0.4), .white.opacity(0.12)]) }
        .clipShape(RoundedRectangle(cornerRadius: Remaster.cell, style: .continuous))
        .opacity(can ? 1 : 0.45)
    }

    /// The name, and what is left of them beside it; the gauge underneath. `whole`: the name does not give way.
    private func lines(whole: Bool) -> some View {
        VStack(alignment: .leading, spacing: height < 30 ? 1 : 3) {
            HStack(spacing: 5) {
                Text(name).font(.system(size: big && height >= 40 ? 16 : height < 28 ? 12 : 13.5, weight: .bold))
                    .lineLimit(1).minimumScaleFactor(0.55).truncationMode(.middle)      // twins keep their letter
                    .fixedSize(horizontal: whole, vertical: false)
                Spacer(minLength: 2)
                tag
                hp
            }
            if foe != nil, height >= 22 {
                gauge
            } else if let m = member, big, height >= 34 {
                HStack(spacing: 5) {
                    RemasterGauge(fraction: Double(m.hp) / Double(max(1, m.mhp)), colors: Remaster.hpBar(Double(m.hp) / Double(m.mhp)), height: 4)
                    Text(verbatim: "\(m.hp)").font(.figure(12)).foregroundStyle(CompanionPanel.levelColor(m.hp, m.mhp, Remaster.soft)).lineLimit(1).fixedSize()
                }
            }
        }
    }

    /// An enemy in a narrow column: the name has the first line, the HP goes beside its gauge.
    private var narrow: some View {
        VStack(alignment: .leading, spacing: 1) {
            HStack(spacing: 4) {
                Text(name).font(.system(size: height < 34 ? 11.5 : 13, weight: .bold)).lineLimit(1).minimumScaleFactor(0.55).truncationMode(.middle)
                Spacer(minLength: 0)
                tag
            }
            HStack(spacing: 5) { gauge; hp }
        }
    }

    @ViewBuilder private var tag: some View {
        if let (text, color) = badge {
            Text(text).font(.system(size: height < 30 ? 9 : 10.5, weight: .heavy)).lineLimit(1).fixedSize()
                .foregroundStyle(Remaster.ink)
                .padding(.horizontal, 6).padding(.vertical, height < 30 ? 0 : 1.5)
                .background(Leaning(lean: 5).fill(color))
        }
    }

    @ViewBuilder private var hp: some View {
        if let e = foe { Text(verbatim: "\(e.hp)").font(.figure(height < 28 ? 11.5 : 13)).foregroundStyle(Remaster.soft).lineLimit(1).fixedSize() }
    }

    @ViewBuilder private var gauge: some View {
        if let e = foe {
            RemasterGauge(fraction: Double(e.hp) / Double(max(1, e.mhp)), colors: Remaster.foe, height: height < 34 ? 3 : 4)
        }
    }
}

/// OK at the targets.
struct RemasterOK: View {
    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Remaster.corner, style: .continuous)
        ZStack {
            shape.fill(LinearGradient(colors: [Remaster.rgb(0x8CF5BC), Remaster.rgb(0x2FBF77), Remaster.rgb(0x178A56)], startPoint: .top, endPoint: .bottom))
            SheenLight(every: 2.6, strength: 0.35)
            shape.fill(LinearGradient(stops: [.init(color: .white.opacity(0.4), location: 0), .init(color: .white.opacity(0.06), location: 0.48), .init(color: .clear, location: 0.49)], startPoint: .top, endPoint: .bottom))
            Text("OK").font(.system(size: 21, weight: .heavy)).foregroundStyle(Remaster.rgb(0x04200F))
            WindowFrame(corner: Remaster.corner, width: 1.4, colors: [.white, Remaster.rgb(0xBFFFDD), Remaster.rgb(0x2C8C5E), Remaster.rgb(0xBFFFDD)])
        }
        .clipShape(shape)
    }
}

// ---- the top of the panel --------------------------------------------------------------------------

/// Where the party is, the time played and the gil.
struct RemasterHeader: View {
    let loc: String, time: Int, gil: Int
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "mappin.and.ellipse").font(.system(size: 13, weight: .bold)).foregroundStyle(Remaster.gold).accessibilityHidden(true)
            Text(loc.isEmpty ? "–" : loc).font(.system(size: 15, weight: .bold)).lineLimit(1).minimumScaleFactor(0.6)
            Spacer(minLength: 4)
            VStack(alignment: .trailing, spacing: 0) {
                Text("\(Text(CompanionPanel.clock(time)).font(.figure(12.5, .semibold)))\(Text("  TIME").font(.tag(8)).foregroundStyle(Remaster.label))")
                Text("\(Text(gil.formatted(.number.grouping(.automatic))).font(.figure(12.5, .semibold)).foregroundStyle(Remaster.gold))\(Text("  GIL").font(.tag(8)).foregroundStyle(Remaster.label))")
            }
            .lineLimit(1).fixedSize()
        }
    }
}

/// An enemy at the top of the panel: name and HP over its gauge. `stacked`, where the two don't fit
/// side by side: the name has the line to itself, and the HP left stands at the gauge's end.
struct RemasterFoe: View {
    let enemy: CompanionSnapshot.Enemy
    let teaches: Bool
    var stacked = false
    static let stackedHeight: CGFloat = 25

    /// Whether these enemies need `stacked` in tiles this wide. By their full HP, so that it doesn't
    /// change with every hit.
    static func stacks(_ enemies: [CompanionSnapshot.Enemy], width: CGFloat) -> Bool {
        enemies.contains { e in
            let digits = CGFloat("\(e.mhp)".count)
            return width - digits * 13 - 22 < WordWidth.of(e.name, 12, .bold) * 0.75
        }
    }

    var body: some View {
        VStack(spacing: stacked ? 1 : 2) {
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                if teaches {
                    Image(systemName: "sparkles").font(.system(size: 10, weight: .bold)).foregroundStyle(EnemySkills.tint).accessibilityLabel("Has an Enemy Skill to learn")
                }
                Text(enemy.name.isEmpty ? "#\(enemy.slot)" : enemy.name).font(.system(size: 12, weight: .bold)).lineLimit(1).minimumScaleFactor(stacked ? 0.6 : 0.7)
                Spacer(minLength: stacked ? 0 : 4)
                if !stacked {
                    Text("\(Text(verbatim: "\(enemy.hp)").font(.figure(13)))\(Text(verbatim: "/\(enemy.mhp)").font(.figure(10, .semibold)).foregroundStyle(Remaster.soft))").lineLimit(1).fixedSize()
                }
            }
            .frame(height: stacked ? 14 : 15)
            .opacity(enemy.hp > 0 ? 1 : 0.45)
            HStack(spacing: 5) {
                RemasterGauge(fraction: Double(enemy.hp) / Double(max(1, enemy.mhp)), colors: Remaster.foe, height: 5, trail: true)
                if stacked {
                    Text(verbatim: "\(enemy.hp)").font(.figure(12)).lineLimit(1).fixedSize().frame(height: 10)
                        .opacity(enemy.hp > 0 ? 1 : 0.45)
                        .accessibilityLabel("\(enemy.hp) of \(enemy.mhp) HP")
                }
            }
        }
        .frame(height: Self.stackedHeight)
    }
}

/// The panel's tabs: a symbol over each word where the panel is tall enough, words alone where not.
/// The open one is a window of its own.
struct RemasterTabs: View {
    @Binding var tab: PanelTab
    let alert: Bool
    let tabs: [PanelTab]
    let pulse: Bool
    var tall = false

    var body: some View {
        GeometryReader { g in row(g.size.width - 6).padding(.horizontal, 3) }
            .frame(height: tall ? 40 : 28)
            .background { RemasterGround(kind: .group) }
    }

    /// Each tab as wide as its one line needs, the rest shared out. Without the symbols, and on a
    /// narrow panel, the names are the short ones.
    private func fit(_ width: CGFloat) -> (names: [PanelTab: String], size: CGFloat, widths: [PanelTab: CGFloat]) {
        let short = !tall || width < 300, size: CGFloat = tall ? 10 : 11.5, n = CGFloat(max(1, tabs.count))
        let names = tabs.map { $0.line(short: short) }, words = names.map { WordWidth.of($0, size, .bold) }
        let sum = max(1, words.reduce(0, +)), pad = max(10, (width - sum) / n), k = min(1, (width - pad * n) / sum)
        return (Dictionary(uniqueKeysWithValues: zip(tabs, names)), size * k, Dictionary(uniqueKeysWithValues: zip(tabs, words.map { $0 * k + pad })))
    }

    private func row(_ width: CGFloat) -> some View {
        let fit = fit(width)
        return HStack(spacing: 0) {
            ForEach(tabs) { t in
                let selected = t == tab, glow = alert && t == .auto
                let tint = selected ? Color.white : glow ? Remaster.gold : Remaster.soft
                Button { PanelTaps.tap(); tab = t } label: {
                    VStack(spacing: 2.5) {
                        if tall {
                            Image(systemName: t.symbol).font(.system(size: 14, weight: .semibold)).frame(height: 15)
                                .foregroundStyle(selected ? Remaster.gold : tint).accessibilityHidden(true)
                        }
                        Text(fit.names[t] ?? "").font(.system(size: fit.size, weight: selected ? .bold : .semibold)).lineLimit(1).minimumScaleFactor(0.7)
                    }
                    .foregroundStyle(tint)
                    .frame(width: fit.widths[t])
                    .frame(maxHeight: .infinity)
                    .background {
                        if selected {
                            RemasterGround(corner: Remaster.corner - 2.5).padding(.vertical, 2).padding(.horizontal, -1)
                                .transition(.opacity)
                        } else if glow {
                            RoundedRectangle(cornerRadius: Remaster.corner - 2.5, style: .continuous).fill(Remaster.gold.opacity(pulse ? 0.32 : 0.1)).padding(2)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(PanelKeyStyle())
                .accessibilityLabel(t.title.replacingOccurrences(of: "\n", with: " "))
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
    }
}

extension PanelTab {
    /// The name on one line; `short` where its symbol says the rest.
    func line(short: Bool) -> String {
        if short { switch self { case .enemies: return "Enemies"; case .keys: return "Keys"; default: break } }
        return title.replacingOccurrences(of: "\n", with: " ")
    }

    var symbol: String {
        switch self {
        case .auto: "livephoto"
        case .enemies: "scope"
        case .materia: "smallcircle.filled.circle.fill"
        case .items: "cross.vial.fill"
        case .keys: "key.fill"
        case .map: "map.fill"
        case .extras: "slider.horizontal.3"
        }
    }
}

/// A key of the panel's bottom row (CompanionDeck): on, it is lit from below in gold.
struct RemasterDeckKey: View {
    let symbol: String, name: String
    let on: Bool
    let width: CGFloat
    let last: Bool
    /// The words' size where the row is shared out by them (DeckFit).
    var size: CGFloat?
    var body: some View {
        VStack(spacing: 3) {
            Image(systemName: symbol).font(.system(size: min(18, max(14, width * 0.31)), weight: .semibold)).frame(height: 18)
                .foregroundStyle(on ? Remaster.gold : .white).accessibilityHidden(true)
            Text(name).font(.system(size: size ?? min(11.5, max(9.5, width * 0.18)), weight: .semibold)).lineLimit(1).minimumScaleFactor(0.7)
                .foregroundStyle(on ? Remaster.gold : Remaster.soft)
        }
        .padding(.horizontal, size == nil ? 2 : 1)
        .frame(maxWidth: .infinity, minHeight: CompanionDeck.rowHeight)
        .background {
            if on {
                LinearGradient(colors: [Remaster.gold.opacity(0.06), Remaster.gold.opacity(0.34)], startPoint: .top, endPoint: .bottom)
                    .overlay(alignment: .bottom) { Rectangle().fill(Remaster.gold).frame(height: 2.5) }
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous)).padding(.horizontal, 3).padding(.vertical, 3)
            }
        }
        .overlay(alignment: .trailing) {
            if !last { Rectangle().fill(LinearGradient(colors: [.clear, .white.opacity(0.22), .clear], startPoint: .top, endPoint: .bottom)).frame(width: 1).padding(.vertical, 5) }
        }
        .contentShape(Rectangle())
    }
}

/// The strip that opens and closes a list, in gold: what can be missed here.
struct RemasterNotice: View {
    let text: String, symbol: String
    let open: Bool
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: symbol).font(.system(size: 13, weight: .bold)).accessibilityHidden(true)
            Text(text).font(.system(size: 14, weight: .bold)).lineLimit(1).minimumScaleFactor(0.7)
            Spacer(minLength: 8)
            Image(systemName: "chevron.down").font(.system(size: 12, weight: .heavy)).rotationEffect(.degrees(open ? 180 : 0))
        }
        .foregroundStyle(Remaster.rgb(0xFFE7A6))
        .padding(.horizontal, 12)
        .frame(maxWidth: .infinity, minHeight: 32)
        .background { RemasterGround(kind: .group, colors: [0xD98E1E, 0x7A4708, 0x8A540E, 0x3A2003], frame: WindowFrame.gold) }
        .contentShape(Rectangle())
    }
}

// ---- the enemies as Sense would tell them ------------------------------------------------------------

/// Each kind of enemy once (PanelEnemyDetails): what it is weak to and withstands as the elements'
/// symbols, then what it carries.
struct RemasterEnemyDetails: View {
    let kinds: [PanelEnemyDetails.Kind]
    let esk: ESkills
    let eskillOn: Bool
    var pending: CompanionSnapshot?
    var numbers = false

    var body: some View {
        VStack(spacing: 0) {
            if let pending { PendingStrip(state: pending).padding([.horizontal, .top], 6) }
            details
        }
        .modifier(RemasterWindow(colors: Remaster.foeColors))
    }

    private var details: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                ForEach(kinds) { kind($0) }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay {
            // The moment between the last blow and the results.
            if kinds.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "checkmark.shield.fill").font(.system(size: 26, weight: .semibold))
                        .foregroundStyle(Remaster.rgb(0xFF9A86)).accessibilityHidden(true)
                    Text("No enemies left").font(.system(size: 15, weight: .bold)).foregroundStyle(.white)
                }
                .padding(8)
            }
        }
        .scrollFade()
    }

    private func kind(_ k: PanelEnemyDetails.Kind) -> some View {
        let e = k.first
        return VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline, spacing: 7) {
                Image(systemName: "scope").font(.system(size: 13, weight: .bold)).foregroundStyle(Remaster.rgb(0xFF9A86)).accessibilityHidden(true)
                Text(k.id).font(.system(size: 17, weight: .bold)).lineLimit(1).minimumScaleFactor(0.55)
                if k.count > 1 { Text("\u{00D7}\(k.count)").font(.figure(14, .semibold)).foregroundStyle(Remaster.soft) }
                Spacer(minLength: 6)
                if e.lv > 0 { Text("\(Text("LV ").font(.tag(10)).foregroundStyle(Remaster.label))\(Text("\(e.lv)").font(.figure(16)))") }
            }
            LinearGradient(colors: [Remaster.rgb(0xFF9A86).opacity(0.8), .clear], startPoint: .leading, endPoint: .trailing).frame(height: 1)
            if numbers { EnemyNumbers(enemies: k.all) }
            row("Weak", e.weak.isEmpty ? ["None"] : e.weak, bright: true)
            row("Absorbs", e.absorb)
            row("Void", e.void)
            row("Halves", e.half)
            plain("Steal", e.steal.isEmpty ? ["Nothing"] : e.steal, Remaster.gold)
            plain("Drops", e.drop.isEmpty ? ["Nothing"] : e.drop, .white)
            plain("Morph", e.morph.isEmpty ? [] : [e.morph], Remaster.rgb(0xE2BCFF))
            if eskillOn { ESkillLine(enemy: e, esk: esk) }
            row("Immune", e.immune)
            row("Status", e.status, bright: true)
        }
    }

    private func label(_ text: String) -> some View {
        Text(text).font(.system(size: 12, weight: .semibold)).foregroundStyle(Remaster.rgb(0xF3B9BC)).frame(width: 56, alignment: .leading)
    }

    @ViewBuilder
    private func row(_ name: String, _ items: [String], bright: Bool = false) -> some View {
        if !items.isEmpty {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                label(name)
                ChipFlow(spacing: 5) {
                    ForEach(items.indices, id: \.self) { i in
                        let el = Remaster.element(named: items[i])
                        HStack(spacing: 4) {
                            if let el { Image(systemName: el.symbol).font(.system(size: 10, weight: .bold)).accessibilityHidden(true) }
                            Text(items[i]).font(.system(size: 12, weight: .semibold))
                        }
                        .foregroundStyle(el.map { Remaster.rgb($0.color) } ?? Remaster.rgb(0xE4E8F8))
                        .padding(.horizontal, 7).padding(.vertical, 2.5)
                        .background {
                            let tint = el.map { Remaster.rgb($0.color) } ?? .white
                            Capsule().fill(Color.black.opacity(0.38))
                            Capsule().strokeBorder(tint.opacity(bright ? 0.75 : 0.3), lineWidth: 1)
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func plain(_ name: String, _ items: [String], _ color: Color) -> some View {
        if !items.isEmpty {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                label(name)
                Text(items.joined(separator: ", ")).font(.system(size: 13, weight: .semibold)).foregroundStyle(color)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

// ---- lists -------------------------------------------------------------------------------------------

/// A line of the Items and Key items tabs.
struct RemasterLine: View {
    let symbol: String, tint: Color
    let name: String
    var count: Int?
    var body: some View {
        HStack(spacing: 7) {
            Image(systemName: symbol).font(.system(size: 11, weight: .semibold)).foregroundStyle(tint).frame(width: 15).accessibilityHidden(true)
            Text(name).font(.system(size: 13, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.6)
            Spacer(minLength: 3)
            if let count { Text("\(count)").font(.figure(15)).foregroundStyle(count == 0 ? Remaster.soft : .white) }
        }
        .padding(.horizontal, 8).frame(minHeight: 28)
        .background { RemasterGround(kind: .cell, corner: 6) }
    }
}

// ---- the trays ----------------------------------------------------------------------------------------

/// What the battle tray and the side tray stand on: the dark of the game's windows, with a metal edge
/// towards the picture.
struct RemasterTrayGround: View {
    /// The side towards the picture.
    let edge: Edge
    @Environment(\.windowColors) private var windowColors

    var body: some View {
        let r: CGFloat = 18
        let shape = UnevenRoundedRectangle(topLeadingRadius: edge == .top || edge == .leading ? r : 0, bottomLeadingRadius: edge == .leading ? r : 0,
                                           bottomTrailingRadius: edge == .trailing ? r : 0, topTrailingRadius: edge == .top || edge == .trailing ? r : 0, style: .continuous)
        ZStack {
            Image(uiImage: WindowPaint.image(windowColors, level: 24)).resizable().interpolation(.medium)
            Remaster.ink.opacity(0.35)
            // the edge's light falls inwards
            LinearGradient(colors: [.white.opacity(0.12), .clear], startPoint: edge == .top ? .top : edge == .leading ? .leading : .trailing,
                           endPoint: edge == .top ? UnitPoint(x: 0.5, y: 0.2) : edge == .leading ? UnitPoint(x: 0.05, y: 0.5) : UnitPoint(x: 0.95, y: 0.5))
        }
        .clipShape(shape)
        .overlay {
            shape.strokeBorder(LinearGradient(colors: WindowFrame.metal, startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1.5)
                .mask(alignment: edge == .top ? .top : edge == .leading ? .leading : .trailing) {
                    if edge == .top {
                        LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom).frame(height: 30)
                    } else {
                        LinearGradient(colors: [.black, .clear], startPoint: edge == .leading ? .leading : .trailing, endPoint: edge == .leading ? .trailing : .leading)
                    }
                }
        }
    }
}

/// Back, Switch, Party and Enemies on the battle tray.
struct RemasterTrayKey: View {
    let title: String, symbol: String
    let on: Bool
    var body: some View {
        VStack(spacing: 2.5) {
            Image(systemName: symbol).font(.system(size: 15, weight: .bold)).frame(height: 16).foregroundStyle(Remaster.label).accessibilityHidden(true)
            Text(title).font(.system(size: 11, weight: .bold)).lineLimit(1).minimumScaleFactor(0.7)
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { RemasterGround(kind: .group, corner: Remaster.cell) }
        .opacity(on ? 1 : 0.38)
    }
}

/// Something switched on or off, in a small key (the side tray's auto battle).
struct RemasterSwitch: View {
    let text: String
    let on: Bool
    var body: some View {
        HStack(spacing: 5) {
            Circle().fill(on ? Remaster.gold : Color.white.opacity(0.25)).frame(width: 7, height: 7)
                .background { if on { Glow(shape: Circle(), color: Remaster.gold) } }
            Text(text).font(.system(size: 12, weight: .semibold)).lineLimit(1).foregroundStyle(on ? Remaster.gold : .white)
        }
        .padding(.horizontal, 10).frame(minHeight: 28)
        .background { RemasterGround(kind: .cell, highlight: on ? Remaster.gold.opacity(0.16) : nil, frame: on ? WindowFrame.gold : nil) }
        .contentShape(Rectangle())
    }
}

// ---- over the battle -------------------------------------------------------------------------------------

/// The dark behind the names and gauges over the battle, fading into the picture on every side but its
/// own; gold behind the one the cursor is on.
struct RemasterPlate: View {
    var lit = false
    let from: HorizontalEdge
    var body: some View {
        let start: UnitPoint = from == .leading ? .leading : .trailing, end: UnitPoint = from == .leading ? .trailing : .leading
        LinearGradient(stops: lit ? [.init(color: Remaster.goldDeep.opacity(0.6), location: 0), .init(color: Remaster.goldDeep.opacity(0.3), location: 0.6), .init(color: .clear, location: 1)]
                                  : [.init(color: Remaster.ink.opacity(0.62), location: 0), .init(color: Remaster.ink.opacity(0.42), location: 0.6), .init(color: .clear, location: 1)],
                       startPoint: start, endPoint: end)
            .mask {
                let soft = lit ? 0.12 : 0.1
                LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: soft), .init(color: .black, location: 1 - soft), .init(color: .clear, location: 1)], startPoint: .top, endPoint: .bottom)
            }
    }
}

// ---- materia ---------------------------------------------------------------------------------------------

/// Materia as glass with light in it, in its metal socket (`socket`) or alone; `kind` nil: empty.
struct RemasterOrb: View {
    let kind: MateriaKind?
    let socket: Bool, chosen: Bool
    let size: CGFloat

    var body: some View {
        ZStack {
            if socket {
                if chosen { Glow(shape: Circle(), color: Remaster.gold) }
                Circle().fill(LinearGradient(colors: chosen ? WindowFrame.gold : WindowFrame.metal, startPoint: .topLeading, endPoint: .bottomTrailing))
                Circle().fill(RadialGradient(colors: [Remaster.rgb(0x1B2547), Remaster.rgb(0x04060F)], center: UnitPoint(x: 0.5, y: 0.75), startRadius: 0, endRadius: size * 0.5)).padding(2.25)
                Circle().stroke(Color.black.opacity(0.7), lineWidth: 1).padding(2.5)
            }
            if let kind {
                let d = size - (socket ? 9 : 0)
                ZStack {
                    Circle().fill(RadialGradient(colors: [kind.color.opacity(0.9), .clear], center: .center, startRadius: d * 0.42, endRadius: d * 0.72)).padding(-d * 0.22)
                    Circle().fill(RadialGradient(stops: [.init(color: kind.color, location: 0), .init(color: kind.color, location: 0.45), .init(color: kind.deep, location: 1)],
                                                 center: UnitPoint(x: 0.42, y: 0.4), startRadius: 0, endRadius: d * 0.62))
                    // light gathered at the bottom of the glass
                    Ellipse().fill(RadialGradient(colors: [.white.opacity(0.75), kind.color.opacity(0)], center: .center, startRadius: 0, endRadius: d * 0.32))
                        .frame(width: d * 0.7, height: d * 0.42).offset(y: d * 0.26)
                    // and the lamp's reflection
                    Ellipse().fill(LinearGradient(colors: [.white.opacity(0.95), .white.opacity(0.1)], startPoint: .top, endPoint: .bottom))
                        .frame(width: d * 0.46, height: d * 0.28).rotationEffect(.degrees(-24)).offset(x: -d * 0.15, y: -d * 0.25)
                }
                .frame(width: d, height: d)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// The metal between two linked sockets.
struct RemasterLink: View {
    let lit: Bool
    var body: some View {
        ZStack {
            Rectangle().fill(LinearGradient(colors: lit ? [Remaster.rgb(0xFFF3C8), Remaster.goldDeep, Remaster.gold] : [Remaster.rgb(0xE4EAFA), Remaster.rgb(0x5C6C96), Remaster.rgb(0xA9B7DA)],
                                            startPoint: .top, endPoint: .bottom))
            Rectangle().fill(Remaster.rgb(0x04060F).opacity(0.85)).frame(height: 2.5)
        }
    }
}

/// The ground of the chosen materia, in its colour.
struct RemasterMateriaGround: View {
    let kind: MateriaKind
    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Remaster.cell, style: .continuous)
        ZStack {
            shape.fill(Remaster.ink.opacity(0.55))
            shape.fill(LinearGradient(colors: [kind.color.opacity(0.42), kind.deep.opacity(0.3), .clear], startPoint: .topLeading, endPoint: .bottomTrailing))
            shape.strokeBorder(LinearGradient(colors: [kind.color.opacity(0.95), kind.color.opacity(0.2)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
        }
    }
}

/// One of the party to look at, over the Materia tab.
struct RemasterPick: View {
    let member: CompanionSnapshot.Member
    let on: Bool
    var body: some View {
        GeometryReader { g in
            HStack(spacing: 0) {
                FaceCut(member: member, light: on ? Remaster.gold : nil).frame(width: g.size.height)
                Text(member.name).font(.system(size: 13, weight: .bold)).lineLimit(1).minimumScaleFactor(0.6)
                    .foregroundStyle(on ? .white : Remaster.soft).padding(.horizontal, 5).frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .background { RemasterGround(kind: .group, corner: Remaster.cell) }
        .clipShape(RoundedRectangle(cornerRadius: Remaster.cell, style: .continuous))
        .overlay { WindowFrame(corner: Remaster.cell, width: on ? 1.4 : 1, colors: on ? WindowFrame.gold : WindowFrame.steel) }
        .opacity(on ? 1 : 0.72)
        .accessibilityHidden(true)
    }
}

// ---- Extras ----------------------------------------------------------------------------------------------

/// A booster: its symbol, name and state; gold and lit when it is on. `stacked`, where the name would be
/// cut off beside its state: the state under it. `tight`, narrower still: that, with everything a little smaller.
struct RemasterBooster: View {
    let symbol: String, name: String, value: String
    let on: Bool
    var stacked = false, tight = false
    private static let size: CGFloat = 13.5, least: CGFloat = 0.65

    /// The narrowest a booster can be with name and state side by side, whichever it is and whatever it says.
    @MainActor static let leastWidth: CGFloat = {
        let words = [("Speed", "1.5\u{D7}"), ("Slow", "OFF"), ("No battles", "OFF"), ("Battle+", "OFF")]
            .map { WordWidth.of($0, size * least, .bold) + WordWidth.of($1, 12, .heavy) }.max() ?? 0
        return 6 + 30 + 8 + words + 8 + 2 + 8 + 10 + 1       // as laid out below, and a hair more
    }()
    /// The same stacked, with the names near their full size.
    @MainActor static let leastStacked: CGFloat = 6 + 30 + 8 + WordWidth.of("No battles", size * 0.85, .bold) + 4 + 1

    var body: some View {
        HStack(spacing: tight ? 6 : 8) {
            Image(systemName: symbol).font(.system(size: tight ? 12 : 15, weight: .bold)).foregroundStyle(on ? Remaster.ink : Remaster.label).frame(width: tight ? 24 : 30, height: tight ? 26 : 28)
                .background {
                    if on { RoundedRectangle(cornerRadius: 6, style: .continuous).fill(LinearGradient(colors: [Remaster.rgb(0xFFF0BE), Remaster.gold, Remaster.goldDeep], startPoint: .top, endPoint: .bottom)) }
                    else { RoundedRectangle(cornerRadius: 6, style: .continuous).fill(Color.black.opacity(0.35)) }
                }
                .accessibilityHidden(true)
            if stacked {
                VStack(alignment: .leading, spacing: 0) { title; state(11) }.frame(maxWidth: .infinity, alignment: .leading)
            } else {
                title
                Spacer(minLength: 2)
                state(12)
            }
        }
        .padding(.leading, tight ? 5 : 6).padding(.trailing, stacked ? 4 : 10)
        .frame(maxWidth: .infinity, minHeight: 42)
        .background { RemasterGround(kind: .cell, highlight: on ? Remaster.gold.opacity(0.14) : nil, frame: on ? WindowFrame.gold : nil) }
        .contentShape(Rectangle())
    }

    private var title: some View {
        Text(name).font(.system(size: tight ? 10.5 : Self.size, weight: .bold)).lineLimit(1).minimumScaleFactor(Self.least)
    }
    private func state(_ size: CGFloat) -> some View {
        Text(value).font(.system(size: size, weight: .heavy)).foregroundStyle(on ? Remaster.gold : Remaster.soft).lineLimit(1).fixedSize()
    }
}

/// The save's counters.
struct RemasterCounters: View {
    let stats: CompanionSnapshot.Stats
    let keys: Int
    var body: some View {
        let all: [(String, String, Int)] = [("figure.fencing", "Battles fought", stats.battles), ("figure.run", "Escapes", stats.escapes),
                                            ("burst.fill", "Enemies defeated", stats.kills), ("trophy.fill", "Chocobo races won", stats.races), ("key.fill", "Key items", keys)]
        VStack(spacing: 0) {
            ForEach(all.indices, id: \.self) { i in
                HStack(spacing: 9) {
                    Image(systemName: all[i].0).font(.system(size: 12, weight: .bold)).foregroundStyle(Remaster.label).frame(width: 20).accessibilityHidden(true)
                    Text(all[i].1).font(.system(size: 13, weight: .semibold)).foregroundStyle(Remaster.soft).lineLimit(1).minimumScaleFactor(0.6)
                    Spacer(minLength: 0)
                    Text(all[i].2.formatted()).font(.figure(17))
                }
                .padding(.horizontal, 10).frame(minHeight: 31)
                if i < all.count - 1 { Rectangle().fill(.white.opacity(0.1)).frame(height: 1).padding(.leading, 39) }
            }
        }
        .background { RoundedRectangle(cornerRadius: Remaster.cell, style: .continuous).fill(Color.black.opacity(0.28)) }
    }
}

/// How close Cloud is to one of them; the highest goes on the Gold Saucer date.
struct RemasterDate: View {
    let id: Int
    let name: String
    let points: Int
    let lead: Bool
    var body: some View {
        var m = CompanionSnapshot.Member()
        m.id = id; m.name = name; m.hp = 1
        return HStack(spacing: 9) {
            RemasterFace(member: m).frame(width: 30, height: 30).clipShape(Circle())
                .overlay { Circle().strokeBorder(LinearGradient(colors: lead ? [Remaster.limit, Remaster.rgb(0xD0479A)] : WindowFrame.steel, startPoint: .top, endPoint: .bottom), lineWidth: 1.5) }
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 5) {
                    Text(name).font(.system(size: 13, weight: .bold)).foregroundStyle(lead ? Remaster.limit : .white).lineLimit(1)
                    if lead { Image(systemName: "heart.fill").font(.system(size: 10)).foregroundStyle(Remaster.limit).accessibilityLabel("Highest") }
                }
                RemasterGauge(fraction: Double(points) / 255, colors: lead ? Remaster.limitBar : [Remaster.rgb(0x4C62A8), Remaster.rgb(0x9DB4F0)], height: 5)
            }
            Text("\(points)").font(.figure(17)).frame(minWidth: 32, alignment: .trailing)
        }
        .padding(.vertical, 5)
        .accessibilityElement(children: .combine)
    }
}

/// A line that opens a list under it, with how much of it is done.
struct RemasterFold: View {
    let symbol: String, title: String, value: String
    let fraction: Double
    let open: Bool
    var body: some View {
        // the gauge only where there is room for it beside the whole name
        ViewThatFits(in: .horizontal) { row(gauge: true); row(gauge: false) }
        .padding(.horizontal, 10).frame(minHeight: 38)
        .background { RemasterGround(kind: .cell) }
        .contentShape(Rectangle())
    }

    private func row(gauge: Bool) -> some View {
        HStack(spacing: 9) {
            Image(systemName: symbol).font(.system(size: 13, weight: .bold)).foregroundStyle(EnemySkills.tint).frame(width: 20).accessibilityHidden(true)
            Text(title).font(.system(size: 13.5, weight: .bold)).lineLimit(1).minimumScaleFactor(0.75).layoutPriority(1)
            if gauge { RemasterGauge(fraction: fraction, colors: [Remaster.rgb(0x2B9E62), EnemySkills.tint], height: 5).frame(minWidth: 24, idealWidth: 24, maxWidth: .infinity) } else { Spacer(minLength: 0) }
            Text(value).font(.figure(15)).fixedSize()
            Image(systemName: "chevron.down").font(.system(size: 11, weight: .heavy)).foregroundStyle(Remaster.soft).rotationEffect(.degrees(open ? 180 : 0)).accessibilityHidden(true)
        }
    }
}

/// A tab with nothing to show yet.
struct RemasterNote: View {
    let text: String
    var body: some View {
        VStack(spacing: 10) {
            RemasterOrb(kind: .magic, socket: false, chosen: false, size: 30)
            Text(text).font(.system(size: 14, weight: .semibold)).foregroundStyle(Remaster.soft).multilineTextAlignment(.center)
        }
        .padding(18)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ff7Window()
    }
}

// ---- maps ------------------------------------------------------------------------------------------------

/// A map in the frame of a window; `ground` for one that is drawn on nothing.
struct RemasterMapFrame: ViewModifier {
    var ground = false
    @Environment(\.remastered) private var remastered
    func body(content: Content) -> some View {
        if remastered {
            content
                .background { if ground { RemasterGround(kind: .group, framed: false) } }
                .clipShape(RoundedRectangle(cornerRadius: Remaster.corner, style: .continuous))
                .overlay { WindowFrame() }
        } else {
            content
        }
    }
}

/// The world map's edges fall into shade, so it lies in its frame.
struct RemasterMapShade: View {
    var body: some View {
        ZStack {
            LinearGradient(stops: [.init(color: Remaster.ink.opacity(0.5), location: 0), .init(color: .clear, location: 0.16), .init(color: .clear, location: 0.8), .init(color: Remaster.ink.opacity(0.6), location: 1)], startPoint: .top, endPoint: .bottom)
            LinearGradient(stops: [.init(color: Remaster.ink.opacity(0.4), location: 0), .init(color: .clear, location: 0.1), .init(color: .clear, location: 0.9), .init(color: Remaster.ink.opacity(0.4), location: 1)], startPoint: .leading, endPoint: .trailing)
        }
        .allowsHitTesting(false)
    }
}

/// A vehicle's place on the world map (`bare`: its symbol alone, for the legend).
struct RemasterVehicle: View {
    let kind: String
    var size: CGFloat = 12
    var bare = false
    var body: some View {
        let art: (symbol: String, color: UInt32) = switch kind {
        case "highwind": ("airplane", 0x9BE2FF)
        case "buggy": ("car.side.fill", 0xFFB45E)
        case "bronco": ("airplane.departure", 0xFF9C9C)
        case "chocobo": ("bird.fill", 0xFFE05A)
        case "submarine": ("ferry.fill", 0x8FB4FF)
        case "ultima": ("lizard.fill", 0xE28CFF)
        default: ("circle.fill", 0xFFFFFF)
        }
        let image = Image(systemName: art.symbol).font(.system(size: size, weight: .bold)).foregroundStyle(Remaster.rgb(art.color))
        if bare { image } else {
            image.frame(width: 25, height: 25)
                .background { Circle().fill(Remaster.ink.opacity(0.88)); Circle().strokeBorder(Remaster.rgb(art.color), lineWidth: 1.25) }
        }
    }
}
