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
    var detail: String {
        switch self {
        case .attackOnly: "Attacks, or uses a ready Limit. No magic and no items."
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
