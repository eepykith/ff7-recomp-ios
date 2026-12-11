import SwiftUI

/// Direct touch's battle tray (docs/direct-touch-plan.md): in battle, a low panel rises by
/// itself over the game's own bottom windows, up to just below the fighters, when someone's ATB
/// is full (their menu opens), and drops again once their action is chosen. On the left the party (name, HP, ATB; a gold one is ready, a tap gives them
/// the menu); on the right, on a turn, the battle commands (BattleMenuView: commands, lists,
/// targets, through the core's battle steering), and between turns the enemies as Sense tells
/// them. The game keeps its own speed: this is not the companion sheet's slow motion.
struct BattleTray: View {
    let state: CompanionSnapshot
    /// The tray covers the bottom edge, so its handle opens the companion sheet (tap or swipe up).
    let onSheet: () -> Void
    /// The screen's safe area at the tray's edges (it runs the whole width, to the bottom).
    var inset = EdgeInsets()

    var body: some View {
        GeometryReader { geo in
            let gap: CGFloat = 6
            // four command rows in what is left of the height: less the tray's padding (18 plus
            // the bottom inset), the menu's title and margins (about 52) and the three gaps
            let rowH = max(26, min(44, (geo.size.height - 18 - inset.bottom - 52 - 3 * gap) / 4))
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
                .frame(width: (geo.size.width - 12 - gap) / 3)   // the party a third, the menu two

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
                    .onTapGesture(perform: onSheet)
                    .gesture(DragGesture(minimumDistance: 8).onEnded { if $0.translation.height < -20 { onSheet() } })
            }
        }
        .background(Color(white: 0.04).opacity(0.96), in: UnevenRoundedRectangle(topLeadingRadius: 16, topTrailingRadius: 16))
        .environment(\.colorScheme, .dark)
    }
}
