import SwiftUI

/// The battle tray: in landscape with Side by side off (no status panel on screen), a low panel
/// rises by itself over the game's own bottom windows, up to just below the fighters, when
/// someone's ATB is full (their menu opens), and drops again once their action is chosen.
/// On the left the party (name, HP, ATB; a gold one is ready, a tap gives them the menu), then
/// Back and Switch, then the battle commands (BattleMenuView: commands, lists, targets, through
/// the core's battle steering). The game keeps its own speed.
struct BattleTray: View {
    let state: CompanionSnapshot
    /// Its handle puts the tray away until the next turn (tap or swipe down).
    let onHide: () -> Void
    /// The screen's safe area at the tray's edges (it runs the whole width, to the bottom).
    var inset = EdgeInsets()

    /// The next party member after the one choosing whose ATB is full, as Triangle would pass to.
    private var nextReady: Int? {
        let who = state.bm.who
        for step in 1..<3 {
            let i = (who + step) % 3
            if i < state.party.count, CompanionPanel.ready(state.party[i]) { return i }
        }
        return nil
    }

    var body: some View {
        GeometryReader { geo in
            let gap: CGFloat = 6
            let keysW: CGFloat = 64
            // two command rows in what is left of the height: less the tray's padding (18 plus
            // the bottom inset), the menu's margins (about 16) and the gap between them
            let rowH = max(24, min(44, (geo.size.height - 18 - inset.bottom - 16 - gap) / 2))
            let inner = geo.size.width - 12 - inset.leading - inset.trailing
            HStack(spacing: gap) {
                VStack(spacing: 4) {
                    ForEach(0..<3, id: \.self) { i in
                        let m = i < state.party.count ? state.party[i] : nil
                        let canSwitch = state.bm.choosing && i != state.bm.who && CompanionPanel.ready(m)
                        CompanionPanel.strip(m, active: state.bm.choosing && i == state.bm.who, ready: canSwitch)
                            .contentShape(Rectangle())
                            .onTapGesture { if canSwitch { BattleTap.switchTo(slot: i) } }
                    }
                }
                .frame(width: (inner - keysW - 2 * gap) / 3)   // the party a third

                // Back and Switch, between the party and the commands
                VStack(spacing: gap) {
                    key("Back", symbol: "arrow.uturn.backward", on: state.bm.choosing) { BattleTap.back() }
                    let next = nextReady
                    key("Switch", symbol: "arrow.left.arrow.right", on: state.bm.choosing && next != nil) {
                        if let next { BattleTap.switchTo(slot: next) }
                    }
                }
                .frame(width: keysW)

                Group {
                    if state.bm.choosing {
                        BattleMenuView(menu: state.bm, party: state.party, enemies: state.enemies, rowHeight: rowH, wide: true)
                    } else {
                        PanelEnemyDetails(enemies: state.enemies)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .padding(.leading, 6 + inset.leading).padding(.trailing, 6 + inset.trailing)
            .padding(.bottom, 4 + inset.bottom).padding(.top, 14)
            .frame(width: geo.size.width, height: geo.size.height)
            .overlay(alignment: .top) {
                Capsule().fill(.white.opacity(0.3)).frame(width: 44, height: 4)
                    .frame(width: 160, height: 16)
                    .contentShape(Rectangle())
                    .onTapGesture(perform: onHide)
                    .gesture(DragGesture(minimumDistance: 8).onEnded { if $0.translation.height > 20 { onHide() } })
            }
        }
        .background(Color(white: 0.04), in: UnevenRoundedRectangle(topLeadingRadius: 16, topTrailingRadius: 16))
        .environment(\.colorScheme, .dark)
    }

    private func key(_ title: String, symbol: String, on: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: symbol).font(.system(size: 16, weight: .semibold))
                Text(title).font(.system(size: 12, weight: .semibold))
            }
            .foregroundStyle(.white.opacity(on ? 1 : 0.35))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.white.opacity(on ? 0.12 : 0.05), in: RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
        .disabled(!on)
    }
}
