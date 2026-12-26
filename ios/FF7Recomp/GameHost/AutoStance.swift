import SwiftUI

/// How auto battle fights (the core's auto_stance.h). Chosen on the Extras tab, in the side tray
/// during a battle or in Settings › Game boosters, and remembered; auto battle itself starts off.
enum AutoStance: Int, CaseIterable, Identifiable {
    case attackOnly, aggressive, balanced, defensive

    static let key = "ff7.autoStance"
    var id: Int { rawValue }
    /// The core's companion command that switches to it (companion.cpp: 10-13).
    var command: Int32 { Int32(10 + rawValue) }

    var title: String {
        switch self {
        case .attackOnly: "Attack only"
        case .aggressive: "Aggressive"
        case .balanced: "Balanced"
        case .defensive: "Defensive"
        }
    }

    /// What it does, in a line under the choice.
    /// Aerith casts wherever another would attack, in all four (the guide tells).
    var detail: String {
        switch self {
        case .attackOnly: "Attacks, or uses a ready Limit. No items, and only Aerith uses magic."
        case .aggressive: "Limits and the strongest attack spells, then Attack. No healing."
        case .balanced: "Revives, and heals anyone under half HP. Otherwise attacks."
        case .defensive: "Revives, heals under 70% HP, keeps up Barrier, MBarrier and Regen, and attacks in between."
        }
    }

    var symbol: String {
        switch self {
        case .attackOnly: "figure.fencing"
        case .aggressive: "flame.fill"
        case .balanced: "scalemass.fill"
        case .defensive: "shield.lefthalf.filled"
        }
    }

    /// The one chosen last (Attack only before the first choice).
    static var saved: AutoStance { AutoStance(rawValue: UserDefaults.standard.integer(forKey: key)) ?? .attackOnly }

    /// While the game runs: at once, and for the next time.
    func choose() {
        UserDefaults.standard.set(rawValue, forKey: Self.key)
        ff7_ios_companion_command(command)
    }
}

/// The four stances as keys under the Extras tab's auto battle switch, in one row where they fit, with
/// what the chosen one does. Lit only while auto battle is on.
struct StanceKeys: View {
    let stance: AutoStance
    let on: Bool
    @Environment(\.remastered) private var remastered
    private static let gold = Color(red: 1, green: 0.82, blue: 0.29)

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 6) { ForEach(AutoStance.allCases) { key($0) } }
                VStack(spacing: 6) {
                    HStack(spacing: 6) { key(.attackOnly); key(.aggressive) }
                    HStack(spacing: 6) { key(.balanced); key(.defensive) }
                }
            }
            Text(stance.detail)
                .font(.system(size: 12))
                .foregroundStyle(.white.opacity(0.75))
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 2)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Auto battle stance")
    }

    private func key(_ s: AutoStance) -> some View {
        let chosen = s == stance
        let color: Color = chosen ? (remastered ? Remaster.gold : Self.gold) : .white
        return Button { s.choose() } label: {
            let text = Text(s.title).font(.system(size: 12.5, weight: .semibold)).lineLimit(1).fixedSize()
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

/// What each member is going to do, chosen by the player or by auto battle, until the action starts ("Cloud: Cure2 →
/// Tifa"), in a line over the battle tray's menus or at the top of the status panel's window with the commands or the enemies (PendingStrip). While auto battle has
/// nothing waiting, the tray's tells the stance it fights in.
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
                    Image(systemName: state.stance?.symbol ?? AutoStance.attackOnly.symbol).font(.system(size: 11, weight: .semibold)).accessibilityHidden(true)
                    Text("Auto battle\(state.stance.map { ": \($0.title)" } ?? "")").font(.system(size: 12, weight: .semibold))
                }
                .foregroundStyle(.white.opacity(0.6))
                .frame(maxWidth: .infinity, alignment: .leading).padding(.leading, 6)
            }
            // all in one size, the largest that fits; else in two lines, where a long target loses its middle, never its letter
            if !picks.isEmpty {
                ViewThatFits(in: .horizontal) {
                    ForEach([13, 11.5, 10] as [CGFloat], id: \.self) { plates(picks, size: $0) }
                    plates(picks, size: 9.5, stacked: true)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: Self.height)
        .animation(.easeOut(duration: 0.15), value: picks)
    }

    private func plates(_ picks: [BattleMenuState.Pick], size: CGFloat, stacked: Bool = false) -> some View {
        HStack(spacing: 5) {
            ForEach(picks, id: \.who) { p in
                let to = Self.target(p, state)
                let line = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: -1)) : AnyLayout(HStackLayout(spacing: 0))
                line {
                    (Text(state.party[p.who].name + ": ").foregroundStyle(.white.opacity(0.7))
                        + Text(p.n).fontWeight(.bold).foregroundStyle(remastered ? Remaster.gold : CompanionDeck.gold)
                        + Text(to == nil || stacked ? "" : " \u{2192} ").foregroundStyle(.white))
                        .layoutPriority(1)
                    if let to { Text(stacked ? "\u{2192} \(to)" : to).foregroundStyle(.white).truncationMode(.middle) }
                }
                .font(.system(size: size, weight: .semibold))
                .lineLimit(1)
                .padding(.horizontal, 7)
                .frame(maxHeight: .infinity)     // as wide as it needs: a short one leaves its room to a long one
                .background { RoundedRectangle(cornerRadius: 7).fill(floating ? .black.opacity(0.7) : .white.opacity(0.1)) }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(state.party[p.who].name): \(p.n)\(to.map { ", for \($0)" } ?? "")")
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

/// The stance as one small key that opens the four, for the side tray's header during a battle.
struct StanceMenu: View {
    let stance: AutoStance
    @Environment(\.remastered) private var remastered

    var body: some View {
        Menu {
            Picker("Auto battle stance", selection: Binding(get: { stance }, set: { $0.choose() })) {
                ForEach(AutoStance.allCases) { Label($0.title, systemImage: $0.symbol).tag($0) }
            }
        } label: {
            let row = HStack(spacing: 4) {
                Text(stance.title).font(.system(size: 12, weight: .semibold)).lineLimit(1).fixedSize()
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
        .accessibilityLabel("Auto battle stance, \(stance.title)")
    }
}
