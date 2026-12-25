import SwiftUI
import UIKit

/// Settings › Status panel › Panel style: how the status panel, the battle tray and the side tray
/// look. Classic is FF7's own blue windows with a light border; Refined has flat navy surfaces, one
/// set of colours, corners and text sizes, and symbols on the buttons; Remastered (RemasterLook.swift)
/// is the game's menu drawn anew: its windows in the player's own window colours, with metal frames,
/// big portraits, gauges and light. What is shown, where it is and what a tap does are the same in all.
enum PanelLook: String, CaseIterable, Identifiable {
    case classic, refined, remastered
    static let key = "ff7.panelStyle"
    /// Until the player picks one.
    static let standard = PanelLook.remastered
    /// With Refined and Remastered: HP and MP roll to their new figure, and a light tap is felt on
    /// the buttons.
    static let rollingKey = "ff7.panelRolling"
    static let tapsKey = "ff7.panelTaps"
    /// With Remastered: light moves over a full Limit, whose turn it is and the cursor's hand.
    static let motionKey = "ff7.panelMotion"
    var id: String { rawValue }
    var label: String {
        switch self {
        case .classic: "Classic"
        case .refined: "Refined"
        case .remastered: "Remastered"
        }
    }
}

private struct RefinedKey: EnvironmentKey { static let defaultValue = false }
private struct RemasteredKey: EnvironmentKey { static let defaultValue = false }

extension EnvironmentValues {
    /// Panel style is Refined, or Remastered, which starts from it (panelLook sets it for everything inside).
    var refined: Bool {
        get { self[RefinedKey.self] }
        set { self[RefinedKey.self] = newValue }
    }
    /// Panel style is Remastered.
    var remastered: Bool {
        get { self[RemasteredKey.self] }
        set { self[RemasteredKey.self] = newValue }
    }
}

extension View {
    /// Everything inside in this panel style, its windows in the game's window colours (RemasterLook.swift).
    func panelLook(_ look: PanelLook, windowColors: [UInt32] = []) -> some View {
        environment(\.refined, look != .classic)
            .environment(\.remastered, look == .remastered)
            .environment(\.windowColors, look == .remastered && windowColors.count == 4 ? windowColors : Remaster.gameColors)
    }
}

/// The same piece in each style; only the chosen one is made. Without a piece of its own Remastered
/// has Refined's.
struct Looks<Classic: View, New: View, Top: View>: View {
    @Environment(\.refined) private var refined
    @Environment(\.remastered) private var remastered
    private let classic: () -> Classic
    private let new: () -> New
    private let top: (() -> Top)?

    init(@ViewBuilder classic: @escaping () -> Classic, @ViewBuilder new: @escaping () -> New, @ViewBuilder top: @escaping () -> Top) {
        self.classic = classic; self.new = new; self.top = top
    }

    var body: some View {
        if !refined { classic() } else if remastered, let top { top() } else { new() }
    }
}

extension Looks where Top == EmptyView {
    init(@ViewBuilder classic: @escaping () -> Classic, @ViewBuilder new: @escaping () -> New) {
        self.classic = classic; self.new = new; top = nil
    }
}

/// Refined's colours and corners. Gold is kept for the ATB, the cursor and what is switched on or
/// wants a look; green for whose turn it is.
enum Refined {
    static let ground = rgb(0x0B1024)       // behind groups of buttons, the trays
    static let surface = rgb(0x141B38)      // a window
    static let raised = rgb(0x1E2850)       // a button or a row in one
    static let foeSurface = rgb(0x26142A)
    static let foe = rgb(0x4A1E30)
    static let limitGround = rgb(0x2E1036)
    static let limitCell = rgb(0x5A2064)
    static let turn = rgb(0x17493F)
    static let turnText = rgb(0x7FF0AE)
    static let soft = rgb(0xA9B4DA)
    static let gold = rgb(0xFFD24A)
    static let ok = rgb(0x2FAE68)
    static let waiting = rgb(0xF0564E)      // a command chosen, waiting its turn
    static let limit = rgb(0xF078B0)
    static let hp = rgb(0x5FD68A), mp = rgb(0x5B9DFF)
    static let corner: CGFloat = 12, cellCorner: CGFloat = 10

    static func rgb(_ hex: UInt32) -> Color {
        Color(red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }

    /// A battle command's colour and symbol, by the game's command number (kernel.bin section 1).
    static func command(_ id: Int) -> (color: Color, symbol: String?) {
        switch id {
        case 1, 0x18, 0x19, 0x1A, 0x1B: return (rgb(0x3553D1), "figure.fencing")    // Attack, Slash-All, 2x-Cut...
        case 2, 0x15: return (rgb(0x1F7A50), "sparkles")                            // Magic, W-Magic
        case 3, 0x16: return (rgb(0x6546B8), "flame.fill")                          // Summon, W-Summon
        case 4, 0x17: return (rgb(0x9C6212), "cross.vial.fill")                     // Item, W-Item
        case 5, 0x11: return (rgb(0x2A6672), "hand.raised.fill")                    // Steal, Mug
        case 6: return (rgb(0x35649F), "magnifyingglass")                           // Sense
        case 0xD: return (rgb(0x1D7297), "eye.fill")                                // E.Skill
        case 0x14: return (rgb(0xB03A8C), "bolt.fill")                              // Limit
        default: return (rgb(0x434D73), nil)
        }
    }

    /// The colour of the first element of a spell (the game's element bits), nil when it has none.
    static func element(_ mask: Int) -> Color? {
        let colors: [UInt32] = [0xFF7A4D, 0x8FDCFF, 0xFFD24A, 0xC79A5B, 0xA6D65A, 0xB58CFF, 0x5B9DFF, 0xA8F0D8, 0xFFF3C4, 0x7FF0AE]
        return colors.indices.first { mask & (1 << $0) != 0 }.map { rgb(colors[$0]) }
    }
}

/// A light tap on the panel's buttons, with Refined or Remastered and the switch on (nothing on an
/// iPad, which can't).
enum PanelTaps {
    @MainActor private static let generator = UIImpactFeedbackGenerator(style: .light)
    @MainActor static func tap() {
        let d = UserDefaults.standard
        guard d.string(forKey: PanelLook.key).flatMap(PanelLook.init) ?? .standard != .classic,
              d.object(forKey: PanelLook.tapsKey) as? Bool ?? true else { return }
        generator.impactOccurred()
    }
}

/// How the panel's buttons answer a press: Classic lightens them; Refined also gives a little and a tap.
struct PanelPress: View {
    let configuration: ButtonStyleConfiguration
    @Environment(\.refined) private var refined
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let down = configuration.isPressed
        if refined {
            configuration.label
                .brightness(down ? 0.12 : 0)
                .scaleEffect(down && !reduceMotion ? 0.97 : 1)
                .animation(.easeOut(duration: 0.12), value: down)
                .onChange(of: down) { _, now in if now { PanelTaps.tap() } }
        } else {
            configuration.label
                .overlay {
                    RoundedRectangle(cornerRadius: 7)
                        .fill(Color.white.opacity(down ? 0.3 : 0))
                }
        }
    }
}

/// The panel's and trays' other buttons: `.plain` in Classic; Refined answers a press as PanelPress does.
struct PanelKeyStyle: PrimitiveButtonStyle {
    @Environment(\.refined) private var refined
    func makeBody(configuration: Configuration) -> some View {
        if refined {
            Button(configuration).buttonStyle(Pressed())
        } else {
            Button(configuration).buttonStyle(.plain)
        }
    }

    private struct Pressed: ButtonStyle {
        func makeBody(configuration: Configuration) -> some View { PanelPress(configuration: configuration) }
    }
}

/// HP or MP in Refined: the figure large, its most small and quiet. It rolls to a new figure
/// unless that is switched off (or Reduce Motion is on).
struct RefinedAmount: View {
    var label = ""
    let cur: Int, most: Int
    var size: CGFloat = 14
    var color = Color.white
    var weight = Font.Weight.bold
    var quiet = Refined.soft
    @AppStorage(PanelLook.rollingKey) private var rolling = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let small = max(9, size * 0.72)
        let name = Text(label.isEmpty ? "" : label + " ").font(.system(size: small, weight: .medium)).foregroundStyle(quiet)
        let now = Text("\(cur)").font(.system(size: size, weight: weight)).foregroundStyle(CompanionPanel.levelColor(cur, most, color))
        let top = Text("/\(most)").font(.system(size: small, weight: .medium)).foregroundStyle(quiet)
        let roll = rolling && !reduceMotion
        Text("\(name)\(now)\(top)")
            .monospacedDigit()
            .lineLimit(1).minimumScaleFactor(0.7)
            .contentTransition(roll ? .numericText(value: Double(cur)) : .identity)
            .animation(roll ? .snappy(duration: 0.35) : nil, value: cur)
    }
}

/// The ring around a member's box in battle: the ATB in gold, or red while their command waits.
struct RefinedRing: View {
    let member: CompanionSnapshot.Member
    var ready = false
    var corner = Refined.cellCorner
    var width: CGFloat = 2

    var body: some View {
        if member.queued {
            RoundedRectangle(cornerRadius: corner).strokeBorder(Refined.waiting, lineWidth: width)
        } else {
            AtbOutline(fraction: ready ? 1 : CompanionPanel.atbFraction(member), cornerRadius: corner, lineWidth: width)
        }
    }
}

/// A party member in battle (CompanionPanel.strip): the battle tray's rows, and the three boxes
/// over the enemies' details.
struct RefinedStrip: View {
    let member: CompanionSnapshot.Member?
    let active: Bool, ready: Bool
    let limit: Double?

    var body: some View {
        Group {
            if let m = member {
                // a touch smaller in the tray, whose rows are lower
                let name = name(m, 13), hp = RefinedAmount(cur: m.hp, most: m.mhp, size: limit == nil ? 14 : 13)
                let mp = RefinedAmount(label: "MP", cur: m.mp, most: m.mmp, size: limit == nil ? 11 : 10, color: Refined.soft, weight: .semibold)
                let gauge = limit.map { l in
                    LimitBar(fraction: l, height: 3).frame(height: 4)
                        .accessibilityLabel(l >= 1 ? "Limit ready" : "Limit \(Int(l * 100)) percent")
                }
                ViewThatFits(in: .vertical) {
                    VStack(alignment: .leading, spacing: 0) { name; gauge?.frame(maxWidth: 90).padding(.vertical, 3); hp; mp }
                        .padding(.vertical, limit == nil ? 0 : 4)
                    twoLines(name, hp, gauge, mp)
                    // the tray on the smallest iPhones (375 pt high)
                    twoLines(self.name(m, 12), RefinedAmount(cur: m.hp, most: m.mhp, size: 12), gauge,
                             RefinedAmount(label: "MP", cur: m.mp, most: m.mmp, size: 9.5, color: Refined.soft, weight: .semibold))
                    HStack(alignment: .firstTextBaseline, spacing: 6) { name; gauge?.frame(maxWidth: 40); Spacer(minLength: 2); hp.layoutPriority(1); mp }
                }
                .padding(.horizontal, 10)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            } else {
                Color.clear
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(RoundedRectangle(cornerRadius: Refined.cellCorner).fill(active ? Refined.turn : member == nil ? Refined.surface.opacity(0.5) : Refined.raised))
        .overlay { if let m = member, !active { RefinedRing(member: m, ready: ready) } }
    }

    private func name(_ m: CompanionSnapshot.Member, _ size: CGFloat) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Text(m.name).font(.system(size: size, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.7)
                .foregroundStyle(active ? Refined.turnText : .white)
            if ready {
                Image(systemName: "chevron.right").font(.system(size: 9, weight: .bold)).foregroundStyle(Refined.gold)
                    .accessibilityHidden(true)
            }
        }
    }

    private func twoLines(_ name: some View, _ hp: some View, _ gauge: (some View)?, _ mp: some View) -> some View {
        VStack(spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 4) { name; Spacer(minLength: 2); hp.layoutPriority(1) }
            HStack(spacing: 8) { gauge?.frame(maxWidth: 72); Spacer(minLength: 0); mp }
        }
    }
}

/// Whose turn it is, and the other two beside it (CompanionPanel.turnStrip).
struct RefinedTurnCard: View {
    let state: CompanionSnapshot
    let others: [Int]
    let next: Int?
    var slim = false

    var body: some View {
        if slim {
            slimCard
        } else {
            GeometryReader { g in
                // the others' boxes give way on a narrow panel (side by side), so nothing is cut off
                card(othersWidth: min(156, max(118, (g.size.width - 75) * 0.42)))
            }
            .frame(height: 60)
        }
    }

    private func card(othersWidth: CGFloat) -> some View {
        HStack(spacing: 8) {
            mine
            if !others.isEmpty {
                VStack(spacing: 3) { ForEach(others, id: \.self) { other($0) } }
                    .frame(width: othersWidth)
            }
        }
        .padding(.leading, 6).padding(.trailing, others.isEmpty ? 10 : 5).padding(.vertical, 5)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(RoundedRectangle(cornerRadius: Refined.corner).fill(Refined.turn))
    }

    /// On a narrow panel (Side by side on the closed Duo), as Classic's (CompanionPanel.slimTurn): the
    /// member whose turn it is across the card, the other two in a row under them.
    private var slimCard: some View {
        VStack(spacing: 5) {
            mine.padding(.trailing, 5).frame(height: 50)
            if !others.isEmpty {
                HStack(spacing: 4) { ForEach(others, id: \.self) { slimOther($0) } }
                    .frame(height: 42)
            }
        }
        .padding(.horizontal, 5).padding(.vertical, 5)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: Refined.corner).fill(Refined.turn))
    }

    private var mine: some View {
        let who = state.bm.who, me = state.party[who], lim = state.bm.limit(who)
        return HStack(spacing: 8) {
            PortraitView(member: me, limitReady: lim >= 1)
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 6) {
                    Text(me.name).font(.system(size: 15, weight: .semibold)).foregroundStyle(Refined.turnText)
                        .lineLimit(1).minimumScaleFactor(0.6).layoutPriority(1)
                        .accessibilityLabel("\(me.name)'s turn")
                    if lim >= 1 {
                        Text("LIMIT").font(.system(size: 9, weight: .heavy)).foregroundStyle(Refined.gold).fixedSize()
                    }
                    LimitBar(fraction: lim, height: 4).frame(minWidth: 14, maxWidth: 70)
                        .accessibilityLabel(lim >= 1 ? "Limit ready" : "Limit \(Int(lim * 100)) percent")
                }
                RefinedAmount(label: "HP", cur: me.hp, most: me.mhp, size: 14, quiet: Refined.rgb(0xB9DCCD))
                RefinedAmount(label: "MP", cur: me.mp, most: me.mmp, size: 12, weight: .semibold, quiet: Refined.rgb(0xB9DCCD))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .id(who)        // the next member's figures are not a change of these: no roll
        }
    }

    private func other(_ i: Int) -> some View {
        let m = state.party[i]
        return HStack(spacing: 5) {
            PortraitView(member: m, limitReady: state.bm.limit(i) >= 1)
            VStack(alignment: .leading, spacing: -1) {
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text(m.name).font(.system(size: 10.5, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.6)
                    Spacer(minLength: 1)
                    RefinedAmount(cur: m.hp, most: m.mhp, size: 11).layoutPriority(1)
                }
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    if i == next { Text("NEXT").font(.system(size: 8.5, weight: .heavy)).foregroundStyle(Refined.gold).fixedSize() }
                    Spacer(minLength: 1)
                    RefinedAmount(label: "MP", cur: m.mp, most: m.mmp, size: 9.5, color: Refined.soft, weight: .semibold)
                }
            }
        }
        .padding(.leading, 3).padding(.trailing, 6).padding(.vertical, 2)
        .frame(maxHeight: .infinity)
        .modifier(RefinedTurnSwitch(member: m, slot: i, next: i == next))
    }

    private func slimOther(_ i: Int) -> some View {
        let m = state.party[i]
        return HStack(spacing: 4) {
            PortraitView(member: m, limitReady: state.bm.limit(i) >= 1)
            VStack(alignment: .leading, spacing: -1) {
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text(m.name).font(.system(size: 10.5, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.6)
                    Spacer(minLength: 0)
                    if i == next { Text("NEXT").font(.system(size: 8, weight: .heavy)).foregroundStyle(Refined.gold).fixedSize() }
                }
                RefinedAmount(cur: m.hp, most: m.mhp, size: 11)
                RefinedAmount(label: "MP", cur: m.mp, most: m.mmp, size: 9.5, color: Refined.soft, weight: .semibold)
            }
        }
        .padding(.leading, 3).padding(.trailing, 4).padding(.vertical, 2)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .modifier(RefinedTurnSwitch(member: m, slot: i, next: i == next))
    }
}

/// Another member's box on the turn card: the ATB ring, and a tap gives them the menu when ready.
private struct RefinedTurnSwitch: ViewModifier {
    let member: CompanionSnapshot.Member
    let slot: Int
    let next: Bool

    func body(content: Content) -> some View {
        let canSwitch = CompanionPanel.ready(member)
        content
            .background(RoundedRectangle(cornerRadius: 7).fill(Refined.ground.opacity(0.45)))
            .overlay { RefinedRing(member: member, ready: canSwitch, corner: 7, width: 1.5) }
            .contentShape(Rectangle())
            .onTapGesture { if canSwitch { PanelTaps.tap(); BattleTap.switchTo(slot: slot) } }
            .accessibilityHint(member.queued ? "Command chosen, waiting to act" : canSwitch ? "Switches the battle menu to this character" : next ? "Next to act" : "")
    }
}

/// A party member outside battle (CompanionPanel.member): portrait, name and level, then HP, MP
/// and Limit with their bars. Everything grows on a tall panel.
struct RefinedMember: View {
    let member: CompanionSnapshot.Member?

    var body: some View {
        Group {
            if let m = member {
                GeometryReader { g in
                    let k = min(1.6, max(0.9, min(g.size.height / 92, g.size.width / 330)))
                    HStack(spacing: 12) {
                        PortraitView(member: m).frame(height: max(0, min(g.size.height - 14, 74 * k)))
                        VStack(alignment: .leading, spacing: 5 * k) {
                            HStack(alignment: .firstTextBaseline) {
                                Text(m.name).font(.system(size: 16 * k, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.7)
                                Spacer(minLength: 6)
                                Text("Lv \(m.lv)").font(.system(size: 12 * k, weight: .medium)).foregroundStyle(Refined.soft)
                            }
                            HStack(alignment: .top, spacing: 12) {
                                amount("HP", m.hp, m.mhp, hpColor(m), k)
                                amount("MP", m.mp, m.mmp, Refined.mp, k)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("\(Text("Limit ").font(.system(size: 10 * k, weight: .medium)).foregroundStyle(Refined.soft))\(Text("\(m.limlv)").font(.system(size: 14 * k, weight: .bold)))")
                                        .lineLimit(1).minimumScaleFactor(0.7)
                                    CompanionPanel.bar(Double(m.limit) / 255, Refined.limit, height: 4)
                                }
                                .frame(width: g.size.width * 0.15, alignment: .leading)
                            }
                        }
                    }
                    .padding(.leading, 8).padding(.trailing, 12)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                }
            } else {
                Color.clear
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ff7Window()
        .overlay { if let m = member, m.atb >= 0 { RefinedRing(member: m, corner: Refined.corner) } }
    }

    private func amount(_ label: String, _ cur: Int, _ most: Int, _ color: Color, _ k: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            RefinedAmount(label: label, cur: cur, most: most, size: 14 * k)
            CompanionPanel.bar(Double(cur) / Double(max(1, most)), color, height: 4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func hpColor(_ m: CompanionSnapshot.Member) -> Color {
        let f = Double(m.hp) / Double(m.mhp)
        return f <= 0.2 ? Refined.waiting : f <= 0.5 ? Refined.gold : Refined.hp
    }
}

/// A battle command's face (BattleMenuView.commandButton): its symbol beside the word, or over it
/// on a tall narrow button (Change, Defend); the word alone where both don't fit.
struct RefinedCommand: View {
    let label: String
    let color: Color
    let symbol: String?
    let size: CGSize
    let small: Bool
    var sideways = false
    var tight = false

    var body: some View {
        let r = min(Refined.corner, min(size.width, size.height) * 0.3)
        let grow = min(1.4, max(1, size.height / 56))
        let font = Font.system(size: (small ? 13 : 16) * (size.width < 76 ? 1 : grow), weight: .semibold)
        ZStack {
            RoundedRectangle(cornerRadius: r).fill(color)
            RoundedRectangle(cornerRadius: r)       // a thin light along the top edge
                .strokeBorder(LinearGradient(colors: [.white.opacity(0.22), .clear], startPoint: .top, endPoint: .center), lineWidth: 1)
            let word = Text(label).font(font).lineLimit(1).minimumScaleFactor(0.55)
            Group {
                if sideways {
                    SidewaysWord(label: label, symbol: symbol)
                } else if tight {
                    TightWord(label: label, box: size)
                } else if let symbol, size.height > size.width, size.height >= 70 {
                    VStack(spacing: 6) { Image(systemName: symbol).font(.system(size: 17, weight: .medium)).accessibilityHidden(true); word }
                } else if let symbol, size.width > size.height {
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 8) { Image(systemName: symbol).font(font).accessibilityHidden(true); word.fixedSize() }
                        word
                    }
                } else {
                    word
                }
            }
            .foregroundStyle(.white)
            .padding(.horizontal, tight ? 0 : 4)     // TightWord has its own
        }
    }
}

/// The panel's tabs on one track, the open one light (PanelTabBar).
struct RefinedTabs: View {
    @Binding var tab: PanelTab
    let alert: Bool
    let tabs: [PanelTab]
    let pulse: Bool

    var body: some View {
        GeometryReader { g in row(TabFit.make(tabs, width: g.size.width, spacing: 0, padding: 2, least: 0.75)) }
            .frame(height: 28)
            .background(RoundedRectangle(cornerRadius: Refined.cellCorner).fill(Refined.surface))
    }

    private func row(_ fit: TabFit?) -> some View {
        HStack(spacing: 0) {
            ForEach(tabs) { t in
                let selected = t == tab, glow = alert && t == .auto
                Button { PanelTaps.tap(); tab = t } label: {
                    Text(t.title)
                        .font(.system(size: fit?.size ?? (t.title.contains("\n") ? 10.5 : 12), weight: selected ? .bold : .medium))
                        .lineLimit(fit != nil && !t.title.contains("\n") ? 1 : 2).multilineTextAlignment(.center).lineSpacing(-2).minimumScaleFactor(0.75)
                        .foregroundStyle(selected ? Refined.ground : glow ? Refined.gold : Refined.soft)
                        .padding(.horizontal, fit == nil ? 2 : 1)
                        .frame(maxWidth: .infinity, minHeight: 28)
                        .frame(width: fit?.widths[t])
                        .background {
                            RoundedRectangle(cornerRadius: 9)
                                .fill(selected ? Refined.rgb(0xF2F4FF) : glow ? Refined.gold.opacity(pulse ? 0.3 : 0.1) : .clear)
                                .padding(1)
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
    }
}

/// Something switched on (Extras' boosters, the side tray's auto battle): a gold border in
/// Classic, a gold tint in Refined, which leaves borders to the ATB and the cursor.
private struct SwitchedOn: ViewModifier {
    let on: Bool
    @Environment(\.refined) private var refined
    func body(content: Content) -> some View {
        content.overlay {
            if on && refined {
                RoundedRectangle(cornerRadius: Refined.cellCorner).fill(Refined.gold.opacity(0.14)).allowsHitTesting(false)
            } else if on {
                RoundedRectangle(cornerRadius: 7).strokeBorder(CompanionDeck.gold, lineWidth: 2)
            }
        }
    }
}

extension View {
    func switchedOn(_ on: Bool) -> some View { modifier(SwitchedOn(on: on)) }
}
