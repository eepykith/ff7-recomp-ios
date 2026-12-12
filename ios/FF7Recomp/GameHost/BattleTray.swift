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
            let gap: CGFloat = 5
            let keysW: CGFloat = 60
            // two command rows in what is left of the height: less the tray's padding (12 plus
            // the bottom inset), the menu's margins (12) and the gap between them
            let rowH = max(24, min(52, (geo.size.height - 12 - inset.bottom - 12 - gap) / 2))
            let inner = geo.size.width - 4 - inset.leading - inset.trailing
            HStack(spacing: gap) {
                VStack(spacing: 3) {
                    ForEach(0..<3, id: \.self) { i in
                        let m = i < state.party.count ? state.party[i] : nil
                        let canSwitch = state.bm.choosing && i != state.bm.who && CompanionPanel.ready(m)
                        CompanionPanel.strip(m, active: state.bm.choosing && i == state.bm.who, ready: canSwitch,
                                             limit: m == nil ? nil : state.bm.limit(i))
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
            .padding(.leading, 2 + inset.leading).padding(.trailing, 2 + inset.trailing)
            .padding(.bottom, 2 + inset.bottom).padding(.top, 10)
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

/// The side drawer: in landscape with no status panel on screen, a swipe in from the left edge
/// slides this out over the left of the game. In battle each enemy's full name (A/B for twins)
/// and HP, then what Sense would tell for each kind (PanelEnemyDetails); outside battle the
/// Extras tab. Below either, the status panel's buttons (CompanionDeck). A swipe back left, or a
/// tap on the game beside it, puts it away.
struct SideDrawer: View {
    let state: CompanionSnapshot
    let onClose: () -> Void
    /// The screen's safe area on the left (the drawer runs from the very edge).
    var leading: CGFloat = 0
    @State private var note: String?
    /// Outside battle: Auto (what can be missed here, the map on the world map) or Extras.
    @AppStorage("ff7.drawerTab") private var tab = PanelTab.auto
    @AppStorage(Missables.enabledKey) private var missablesOn = true
    @State private var missOpen = false

    private var stretch: Missables.Stretch? {
        missablesOn && state.mode != "battle" ? Missables.at(state.gm) : nil
    }

    var body: some View {
        let battle = state.mode == "battle"
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                if battle {
                    Text("Enemies").font(.system(size: 17, weight: .bold))
                } else {
                    PanelTabBar(tab: $tab, tabs: [.auto, .extras])
                        .frame(maxWidth: 180)
                }
                Spacer()
                if let note {
                    Text(note)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color(red: 1, green: 0.88, blue: 0.38))
                        .transition(.opacity)
                }
                Button(action: onClose) {
                    Image(systemName: "chevron.left").font(.system(size: 15, weight: .semibold))
                        .frame(width: 36, height: 28)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .foregroundStyle(CompanionPanel.soft)
            }
            if battle {   // the HP is over the battle, top left (BattleHud)
                PanelEnemyDetails(enemies: state.enemies)
            } else if tab == .auto {
                auto
            } else {
                PanelExtras(state: state)
            }
            CompanionDeck(state: state, columns: 7) { text in
                withAnimation { note = text }
                Task {
                    try? await Task.sleep(nanoseconds: 1_500_000_000)
                    withAnimation { if note == text { note = nil } }
                }
            }
        }
        .foregroundStyle(.white)
        .padding(.leading, 10 + leading).padding(.trailing, 10).padding(.vertical, 10)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Color(white: 0.04), in: UnevenRoundedRectangle(bottomLeadingRadius: 0, bottomTrailingRadius: 16, topTrailingRadius: 16))
        .environment(\.colorScheme, .dark)
        .simultaneousGesture(DragGesture(minimumDistance: 12).onEnded {
            if $0.translation.width < -40 && abs($0.translation.width) > abs($0.translation.height) { onClose() }
        })
        .onAppear { missOpen = stretch != nil }
        .onChange(of: stretch) { _, ms in missOpen = ms != nil }
    }

    /// Auto, as on the status panel: the missable strip and list while the story is in such a
    /// stretch (open on its own here, the drawer being opened to look), the map on the world map.
    @ViewBuilder
    private var auto: some View {
        if let ms = stretch {
            CompanionPanel.missStrip(ms, open: $missOpen)
            if missOpen {
                CompanionPanel.missList(ms, open: $missOpen)
            }
        }
        if stretch == nil || !missOpen {
            if state.mode == "world" {
                PanelWorldMap(state: state)
            } else if stretch == nil {
                PanelNote(text: "Nothing can be missed in this part of the story. When something can, it's listed here.")
            } else {
                Spacer(minLength: 0)
            }
        }
    }
}

/// The enemies' names and HP bars drawn straight over the battle, top left, while the battle
/// tray is up (Android's BattleHud, 2.0.20): "Grunt A", "Grunt B" for twins, two columns past
/// three, gold where the game's hand is while a target is chosen. Not touchable.
struct BattleHud: View {
    let state: CompanionSnapshot
    /// The game's picture on screen.
    let picture: CGRect

    var body: some View {
        let foes = state.enemies.filter { $0.hp > 0 }
        let names = BattleMenuView.listNames(foes)
        let t = state.bm.st == 0 ? state.bm.tgt : nil
        let allFoes = t.map { $0.mode & 2 != 0 || $0.mode & 4 != 0 } ?? false
        let s = picture.height / 1080
        let size = max(12, 32 * s), colW = max(120, 330 * s)
        let cols = foes.count > 3 ? 2 : 1
        LazyVGrid(columns: Array(repeating: GridItem(.fixed(colW), spacing: max(12, 34 * s), alignment: .leading), count: cols),
                  alignment: .leading, spacing: max(4, 14 * s)) {
            ForEach(foes.indices, id: \.self) { i in
                let e = foes[i]
                let lit = t != nil && (allFoes || t?.cur == e.slot + 3)
                let f = Double(e.hp) / Double(max(e.mhp, 1))
                VStack(alignment: .leading, spacing: max(2, 5 * s)) {
                    Text((lit ? "\u{25B8} " : "") + names[i])
                        .font(.system(size: size, weight: .bold))
                        .foregroundStyle(lit ? Color(red: 1, green: 0.82, blue: 0.29) : .white)
                        .lineLimit(1).minimumScaleFactor(0.7)
                        .shadow(color: .black, radius: 0, x: 1, y: 1)
                        .shadow(color: .black, radius: 1.5)
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.black.opacity(0.55)).frame(height: max(5, 10 * s))
                        Capsule().fill(f > 0.5 ? Color(red: 0.48, green: 0.82, blue: 0.48) : f > 0.25 ? Color(red: 0.88, green: 0.69, blue: 0.25) : Color(red: 0.88, green: 0.31, blue: 0.31))
                            .frame(width: colW * max(0, min(1, f)), height: max(3, 7 * s))
                            .padding(.leading, 1.5)
                    }
                    .frame(width: colW, alignment: .leading)
                }
            }
        }
        .padding(.leading, max(10, 28 * s)).padding(.top, max(14, 58 * s))
        .frame(width: picture.width, height: picture.height, alignment: .topLeading)
        .offset(x: picture.minX, y: picture.minY)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// The side drawer's grab handle: a short upright bar on a dark tab, so it shows over any scene.
struct DrawerHandle: View {
    /// Something can be missed in this part of the story (the drawer's Auto tab lists it): the
    /// grip glows light yellow.
    var glow = false
    @State private var pulse = false

    private static let yellow = Color(red: 1, green: 0.92, blue: 0.55)

    var body: some View {
        UnevenRoundedRectangle(bottomTrailingRadius: 10, topTrailingRadius: 10)
            .fill(Color.black.opacity(0.45))
            .frame(width: 14, height: 64)
            .overlay(
                Capsule().fill(glow ? Self.yellow : .white.opacity(0.55)).frame(width: 4, height: 40)
                    .shadow(color: glow ? Self.yellow.opacity(pulse ? 0.9 : 0.4) : .clear, radius: pulse ? 6 : 3)
            )
            .overlay {
                if glow {
                    UnevenRoundedRectangle(bottomTrailingRadius: 10, topTrailingRadius: 10)
                        .strokeBorder(Self.yellow.opacity(pulse ? 0.7 : 0.3), lineWidth: 1)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .onAppear { withAnimation(.easeInOut(duration: 1.2).repeatForever()) { pulse = true } }
            .accessibilityLabel(glow ? "Side drawer: something can be missed here" : "Side drawer")
    }
}
