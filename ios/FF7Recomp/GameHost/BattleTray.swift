import SwiftUI

/// The battle tray: in landscape with Side by side off (no status panel on screen), a low panel
/// rises by itself over the game's own bottom windows, up to just below the fighters, when a
/// battle starts and stays up until it ends (it makes way for windows it doesn't draw, such as
/// slot reels). Between turns the right side shows the enemies' details; with Minimal between
/// turns it is down then instead (TrayTurns, PartyHud), but not while auto battle is on: then it
/// stays up. A line over the menus tells what each member is going to do (AutoPicks).
/// On the left the party (name, HP, ATB; a gold one is ready, a tap gives them the menu), then
/// Back and Switch, then the battle commands (BattleMenuView: commands, lists, targets, through
/// the core's battle steering). While a target is chosen Switch is Party / Enemies, changing
/// which side the window lists. The game keeps its own speed.
struct BattleTray: View {
    let state: CompanionSnapshot
    /// Its handle puts the tray away until the next turn (tap or swipe down).
    let onHide: () -> Void
    /// The screen's safe area at the tray's edges (it runs the whole width, to the bottom).
    var inset = EdgeInsets()
    /// An iPhone Duo's outer screen with its camera in the bottom right corner: that strip's width
    /// (inside the trailing inset). Free above the camera, where OK goes.
    var cameraStrip: CGFloat = 0
    /// How far up from the bottom that camera reaches, with a margin.
    private static let cameraTop: CGFloat = 70

    /// At the targets: the side the action isn't meant for is listed.
    @State private var otherSide = false

    @Environment(\.refined) private var refined
    @Environment(\.remastered) private var remastered

    private var aiming: Bool { state.bm.choosing && state.bm.st == 0 }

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
            // what each member is going to do: a line over the menus, or above the tray where that would make the
            // command rows too low to tap (auto battle needs no taps: only where the tray is too low for a line)
            let auto = state.auto == 1, lineH = AutoPicks.height + 3
            let picksOver = geo.size.height < 150 || (!auto && (geo.size.height - 12 - inset.bottom - 12 - gap - lineH) / 2 < 44)
            let picksH = picksOver ? 0 : lineH
            let rowH = max(24, min(52, (geo.size.height - 12 - inset.bottom - 12 - gap - picksH) / 2))
            // the windows keep a margin off the glass in Remastered, where the width allows it
            let edge: CGFloat = remastered && geo.size.width >= 700 ? 8 : 2
            let inner = geo.size.width - 2 * edge - inset.leading - inset.trailing
            HStack(spacing: gap) {
                VStack(spacing: 3) {
                    ForEach(0..<3, id: \.self) { i in
                        let m = i < state.party.count ? state.party[i] : nil
                        let canSwitch = state.bm.choosing && i != state.bm.who && CompanionPanel.ready(m)
                        CompanionPanel.strip(m, active: state.bm.choosing && i == state.bm.who, ready: canSwitch,
                                             limit: m == nil ? nil : state.bm.limit(i))
                            .overlay(alignment: .bottomLeading) {   // the game's windows, which have them, are under the tray
                                if let m, !remastered, BarrierBars.up(m) {       // under the Limit bar, clear of the MP
                                    BarrierBars(member: m, height: 2).frame(width: 84).padding(.leading, 8).padding(.bottom, 2)
                                }
                            }
                            .contentShape(Rectangle())
                            .onTapGesture { if canSwitch { PanelTaps.tap(); BattleTap.switchTo(slot: i) } }
                    }
                }
                // the party a third; less on an iPhone Duo's outer screen, for the enemies' names
                .frame(width: min((inner - keysW - 2 * gap) / 3, geo.size.width < 700 ? 176 : .infinity))

                // Back and Switch, between the party and the commands
                VStack(spacing: gap) {
                    key("Back", symbol: "arrow.uturn.backward", on: state.bm.choosing) { BattleTap.back() }
                    let next = nextReady
                    if aiming {
                        let party = BattleMenuView.showsParty(state.bm, otherSide: otherSide)
                        key(party ? "Enemies" : "Party", symbol: party ? "scope" : "person.3.fill",
                            on: BattleMenuView.canChangeSides(state.bm)) { otherSide.toggle() }
                    } else { key("Switch", symbol: "arrow.left.arrow.right", on: state.bm.choosing && next != nil) {
                        if let next { BattleTap.switchTo(slot: next) }
                    } }
                }
                .frame(width: keysW)

                VStack(spacing: 3) { if picksH > 0 { AutoPicks(state: state, stance: auto) }; Group {
                    if state.bm.choosing {
                        BattleMenuView(menu: state.bm, party: state.party, enemies: state.enemies, rowHeight: rowH, wide: true,
                                       showsParty: BattleMenuView.showsParty(state.bm, otherSide: otherSide), okOutside: cameraStrip > 0)
                    } else {
                        PanelEnemyDetails(enemies: state.enemies, esk: state.esk).clipped()   // not on into the bottom safe area
                    }
                }.frame(maxWidth: .infinity, maxHeight: .infinity) }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .overlay(alignment: .top) {
                if picksOver { AutoPicks(state: state, floating: true).offset(y: -10 - AutoPicks.height - 4).allowsHitTesting(false) }
            }
            .padding(.leading, edge + inset.leading).padding(.trailing, edge + inset.trailing)
            .padding(.bottom, 2 + inset.bottom).padding(.top, 10)
            .frame(width: geo.size.width, height: geo.size.height)
            .overlay(alignment: .topTrailing) {
                if aiming && cameraStrip > 0 {
                    BattleMenuView.okButton
                        .frame(width: max(0, cameraStrip - 6), height: max(0, geo.size.height - 10 - Self.cameraTop))
                        .padding(.top, 10).padding(.trailing, 5)
                }
            }
            .onChange(of: aiming) { otherSide = false }
            .overlay(alignment: .top) {
                Capsule().fill(remastered ? Remaster.steel : .white.opacity(0.3)).frame(width: 44, height: 4)
                    .frame(width: 160, height: 16)
                    .contentShape(Rectangle())
                    .onTapGesture(perform: onHide)
                    .gesture(DragGesture(minimumDistance: 8).onEnded { if $0.translation.height > 20 { onHide() } })
            }
        }
        .background { Looks {
            UnevenRoundedRectangle(topLeadingRadius: 16, topTrailingRadius: 16).fill(Color(white: 0.04))
        } new: {
            UnevenRoundedRectangle(topLeadingRadius: 20, topTrailingRadius: 20).fill(Refined.ground)
        } top: { RemasterTrayGround(edge: .top) } }
        .environment(\.colorScheme, .dark)
    }

    @ViewBuilder
    private func key(_ title: String, symbol: String, on: Bool, action: @escaping () -> Void) -> some View {
        if remastered { Button(action: action) { RemasterTrayKey(title: title, symbol: symbol, on: on) }.buttonStyle(PanelKeyStyle()).disabled(!on) } else {
            plainKey(title, symbol: symbol, on: on, action: action)
        }
    }

    private func plainKey(_ title: String, symbol: String, on: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: symbol).font(.system(size: 16, weight: .semibold))
                Text(title).font(.system(size: 12, weight: .semibold))
            }
            .foregroundStyle(.white.opacity(on ? 1 : 0.35))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background { Looks {
                RoundedRectangle(cornerRadius: 10).fill(Color.white.opacity(on ? 0.12 : 0.05))
            } new: {
                RoundedRectangle(cornerRadius: Refined.corner).fill(on ? Refined.raised : Refined.surface)
            } }
        }
        .buttonStyle(PanelKeyStyle())
        .disabled(!on)
    }
}

/// The side tray: in landscape with no status panel on screen, a swipe in from the left edge (or
/// the right, as set) slides this out over that side of the game. In battle what Sense would
/// tell for each kind of enemy, with each one's HP and MP (PanelEnemyDetails); outside battle
/// what can be missed here and the map, or the Extras tab, whose auto battle switch is beside the title in battle. Below either, the status panel's buttons (CompanionDeck). A swipe back, or a
/// tap on the game beside it, puts it away.
struct SideTray: View {
    let state: CompanionSnapshot
    let onClose: () -> Void
    /// On the right edge of the screen.
    var right = false
    /// The screen's safe area on its side (it runs from the very edge).
    var inset: CGFloat = 0
    @State private var note: String?
    /// Outside battle: Auto (what can be missed here, the map on the world map) or Extras.
    @AppStorage("ff7.drawerTab") private var tab = PanelTab.auto
    @AppStorage(Missables.enabledKey) private var missablesOn = true
    /// The missable list is open, from the first frame: added later, it wouldn't slide in with the tray.
    @State private var missOpen = true
    @Environment(\.refined) private var refined
    @Environment(\.remastered) private var remastered

    private var stretch: Missables.Stretch? {
        missablesOn && state.mode != "battle" ? Missables.at(state.gm) : nil
    }

    var body: some View {
        let battle = state.mode == "battle"
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                if right { close }     // on the inner side, the way it goes
                if battle {
                    ViewThatFits(in: .horizontal) {     // the title goes first where the tray is narrow
                        HStack { Text("Enemies").font(.system(size: 17, weight: .bold)).lineLimit(1).fixedSize(); battleKeys }
                        battleKeys
                    }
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
                if !right { close }
            }
            let page = battle ? PanelTab.enemies : tab
            ZStack(alignment: .topLeading) {   // one page fades into the other, in the same place
                if battle {   // with HP and MP: the bars over the battle have no numbers, can be off, and may be under the tray
                    PanelEnemyDetails(enemies: state.enemies, esk: state.esk, numbers: true).transition(.opacity)
                } else if tab == .auto {
                    VStack(alignment: .leading, spacing: 8) { auto }.transition(.opacity)
                } else {
                    PanelExtras(state: state).transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.18), value: page)
            CompanionDeck(state: state, columns: 7) { text in
                withAnimation { note = text }
                Task {
                    try? await Task.sleep(nanoseconds: 1_500_000_000)
                    withAnimation { if note == text { note = nil } }
                }
            }
        }
        .foregroundStyle(.white)
        .padding(.leading, right ? 10 : 10 + inset).padding(.trailing, right ? 10 + inset : 10).padding(.vertical, 10)
        .frame(maxHeight: .infinity, alignment: .top)
        .background { Looks { ground(Color(white: 0.04)) } new: { ground(Refined.ground) } top: { RemasterTrayGround(edge: right ? .leading : .trailing) } }
        .environment(\.colorScheme, .dark)
        .simultaneousGesture(DragGesture(minimumDistance: 12).onEnded {
            if $0.translation.width * (right ? -1 : 1) < -40 && abs($0.translation.width) > abs($0.translation.height) { onClose() }
        })
        .onChange(of: stretch) { missOpen = true }
    }

    private func ground(_ color: Color) -> some View {
        UnevenRoundedRectangle(topLeadingRadius: right ? 16 : 0, bottomLeadingRadius: right ? 16 : 0,
                               bottomTrailingRadius: right ? 0 : 16, topTrailingRadius: right ? 0 : 16).fill(color)
    }

    /// Auto battle, and while it is on its stance.
    private var battleKeys: some View {
        HStack {
            autoBattle
            if let stance = state.stance, state.auto == 1 { StanceMenu(stance: stance, title: state.stanceTitle, members: state.party.filter(\.hasOwnStance).map { .init(id: $0.id, name: $0.name, own: $0.own) }).equatable() }
        }
    }

    /// Auto battle on or off, here because the Extras tab is not in the tray during a battle.
    private var autoBattle: some View {
        let on = state.auto == 1
        let title = !on ? "Auto battle OFF" : state.stance == nil ? "Auto battle ON" : "Auto ON"   // beside the stance: short
        return Button { ff7_ios_companion_command(7) } label: {
            if remastered { RemasterSwitch(text: title, on: on) } else { Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(on ? CompanionDeck.gold : .white)
                .lineLimit(1)
                .padding(.horizontal, 8)
                .frame(minHeight: 28)
                .ff7Window(.cell)
                .switchedOn(on)
                .contentShape(Rectangle()) }
        }
        .accessibilityLabel(on ? "Auto battle ON" : "Auto battle OFF")
        .buttonStyle(PanelKeyStyle())
        .disabled(state.ready != 1)
        .opacity(refined && state.ready != 1 ? 0.4 : 1)     // Classic's `.plain` dims by itself
    }

    private var close: some View {
        Button(action: onClose) {
            Image(systemName: right ? "chevron.right" : "chevron.left").font(.system(size: 15, weight: .semibold))
                .frame(width: 36, height: 28)
                .contentShape(Rectangle())
        }
        .buttonStyle(PanelKeyStyle())
        .foregroundStyle(CompanionPanel.soft)
        .accessibilityLabel("Close the side tray")
    }

    /// Auto, as on the status panel: the missable strip and list while the story is in such a
    /// stretch (open on its own here, the tray being opened to look), the map on the world map.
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
            } else if state.mode == "field" && AreaMapModel.shared.shows(state) {
                PanelAreaMap(state: state)
            } else if stretch == nil {
                PanelNote(text: "Nothing can be missed in this part of the story. When something can, it's listed here.")
            } else {
                Spacer(minLength: 0)
            }
        }
    }
}

/// The enemies' names and HP bars drawn straight over the battle, top left under the game's box with
/// a move's name, while the battle tray is up or with Minimal battle windows (Android's BattleHud,
/// 2.0.20): "Grunt A", "Grunt B" for twins, two columns past three, gold where the game's hand is
/// while a target is chosen. Not touchable.
struct BattleHud: View {
    static func hpColor(_ f: Double) -> Color {
        f > 0.5 ? Color(red: 0.48, green: 0.82, blue: 0.48) : f > 0.25 ? Color(red: 0.88, green: 0.69, blue: 0.25) : Color(red: 0.88, green: 0.31, blue: 0.31)
    }

    /// A picture that shares the screen with the panel (Side by side on a phone): smaller letters.
    static func small(_ picture: CGRect) -> Bool { picture.height < 300 }

    /// The party's letters (PartyHud), and the enemies' on a TV.
    static func textSize(_ picture: CGRect) -> CGFloat { max(small(picture) ? 9.5 : 10.5, 26 * picture.height / 1080) }
    /// The enemies' letters: smaller than the party's, but on a TV.
    static func nameSize(_ picture: CGRect, onTV: Bool = false) -> CGFloat { onTV ? textSize(picture) : max(9.5, 22 * picture.height / 1080) }
    /// How wide an enemy's bar is, but for a small picture's.
    static func barWidth(_ picture: CGRect, onTV: Bool = false) -> CGFloat {
        onTV ? max(106, 280 * picture.height / 1080) : max(92, 240 * picture.height / 1080)
    }

    /// A bar on a faint dark track, so the missing part shows over any scene (`track`: on black).
    /// `live`: an ATB (RemasterGauge).
    static func bar(_ fraction: Double, _ color: Color, width: CGFloat, height: CGFloat,
                    track: Color = .black.opacity(0.55), live: Bool = false) -> some View {
        let plain = ZStack(alignment: .leading) {
            Capsule().fill(track).frame(height: height + 2)
            Capsule().fill(color)
                .frame(width: max(0, width - 3) * max(0, min(1, fraction)), height: height)
                .padding(.leading, 1.5)
        }
        .frame(width: width, alignment: .leading)
        return Looks { plain } new: { plain } top: {
            RemasterGauge(fraction: fraction, colors: [color.opacity(0.75), color], height: height + 1.5, trail: height >= 3 && !live, track: track, live: live)
                .frame(width: width, height: height + 2)
        }
    }

    /// The game's box with a move's name ends 11.3 % down a 4:3 picture, 13.2 % down a 16:9 one.
    /// The list starts a little below that.
    static func start(wide: Bool, onTV: Bool = false) -> CGFloat { wide || onTV ? 0.14 : 0.122 }

    /// How far down the screen the list starts: under the box of the whole picture, and under any
    /// of the pad's buttons that would be over it there (L1 and Select on a phone). `list` is where
    /// it would go otherwise. Buttons moved so that it would end up low in the picture are left be.
    static func top(list: CGRect, whole: CGRect, start: CGFloat = start(wide: true), pad: [CGRect] = []) -> CGFloat {
        var r = list
        r.origin.y = max(list.minY, whole.minY + whole.height * start + 2)
        let y = r.minY
        for f in pad.sorted(by: { $0.minY < $1.minY }) where f.intersects(r) { r.origin.y = f.maxY + 6 }
        return r.maxY <= whole.minY + whole.height * 0.75 ? r.minY : y
    }

    let state: CompanionSnapshot
    /// The game's picture on screen, or the part of it that is clear of the corners and camera.
    let picture: CGRect
    /// All of the picture, where `picture` is a part.
    var whole: CGRect?
    /// The pad's buttons that can be on screen with the list.
    var pad: [CGRect] = []
    var onTV = false
    var wide = AspectMode.playing == .widescreen
    @Environment(\.remastered) private var remastered

    var body: some View {
        let foes = state.enemies.filter { $0.hp > 0 }
        let names = BattleMenuView.listNames(foes)
        let t = state.bm.st == 0 ? state.bm.tgt : nil
        let allFoes = t?.allEnemies ?? false
        let s = picture.height / 1080
        let small = Self.small(picture)
        let cols = foes.count > 3 ? 2 : 1
        // on a small picture two columns end before the party's status (PartyHud)
        let size = Self.nameSize(picture, onTV: onTV)
        let colW = small ? min(96, (picture.width - PartyHud.smallWidth - 40) / CGFloat(cols)) : Self.barWidth(picture, onTV: onTV)
        // Remastered: room for all of the game's hand at its left, with its run
        let left = remastered ? size * 1.7 + max(3, 6 * s) + 5 : max(10, 28 * s), line = max(2, 5 * s), bar = max(onTV ? 3 : 2.5, (onTV ? 7 : 5.5) * s), gap = max(4, 14 * s)
        let all = whole ?? picture
        // the room three rows take, however many are left, so the list stays put as they fall
        let top = Self.top(list: CGRect(x: picture.minX + left, y: picture.minY + max(14, 58 * s), width: colW,
                                        height: 3 * (size * 1.2 + line + bar + 2) + 2 * gap),
                           whole: all, start: Self.start(wide: wide, onTV: onTV), pad: pad)
        // the shade keeps off the box above
        let shade = max(10, 22 * s), above = onTV ? shade : max(0, min(shade, top - all.minY - all.height * (wide ? 0.132 : 0.113) - 1))
        LazyVGrid(columns: Array(repeating: GridItem(.fixed(colW), spacing: max(12, 34 * s), alignment: .leading), count: cols),
                  alignment: .leading, spacing: gap) {
            ForEach(foes.indices, id: \.self) { i in
                let e = foes[i]
                let lit = t != nil && (allFoes || t?.cur == e.slot + 3)
                let f = Double(e.hp) / Double(max(e.mhp, 1))
                VStack(alignment: .leading, spacing: line) {
                    Text((lit && !remastered ? "\u{25B8} " : "") + names[i])
                        .font(.system(size: size, weight: .bold))
                        .foregroundStyle(lit ? Color(red: 1, green: 0.82, blue: 0.29) : .white)
                        .lineLimit(1).minimumScaleFactor(0.7)
                        .shadow(color: .black, radius: 0, x: 1, y: 1)
                        .shadow(color: .black, radius: 1.5)
                    Self.bar(f, Self.hpColor(f), width: colW, height: bar)
                }
                .background { if lit && remastered { RemasterPlate(lit: true, from: .leading).padding(-max(3, 6 * s)) } }
                .overlay(alignment: .topLeading) {
                    if lit && remastered { GloveCursor(width: size * 1.7).offset(x: -size * 1.7 - max(3, 6 * s), y: size * 0.18) }
                }
            }
        }
        .background(alignment: .leading) {
            // the shade ends a little past the names: the grid itself is as wide as the picture
            if remastered && !foes.isEmpty {
                RemasterPlate(from: .leading)
                    .frame(width: left + (colW + max(12, 34 * s)) * CGFloat(cols) + colW * 0.3)
                    .padding(.top, -above).padding(.bottom, -shade).offset(x: -left)
            }
        }
        .padding(.leading, left).padding(.top, top - picture.minY)
        .frame(width: picture.width, height: picture.height, alignment: .topLeading)
        .offset(x: picture.minX, y: picture.minY)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Minimal between turns: when the battle tray is up. It rises as soon as someone is choosing, and
/// drops a moment after nobody is, as the game's windows close for a few frames between two of them
/// and the next member's turn often follows at once. The status panel's tab follows it too: there
/// auto battle's own choices, well under a second, don't count (`auto`); one it leaves to the player does.
struct TrayTurns {
    static let dropAfter = 0.35, autoWait = 1.2
    private var isUp = false
    /// When what is asked for now (up or down) was first asked for.
    private var since: TimeInterval?

    mutating func up(choosing: Bool, auto: Bool, now: TimeInterval) -> Bool {
        guard choosing != isUp else { since = nil; return isUp }
        let start = since ?? now
        since = start
        if now - start >= (choosing ? (auto ? Self.autoWait : 0) : Self.dropAfter) {
            isUp = choosing
            since = nil
        }
        return isUp
    }
}

/// The battle tray put away with its handle: when it comes back. On the next turn; with auto battle on,
/// whose turns follow each other all the time, only when that is switched off again (and the next turn
/// comes) or the battle is over. Switching auto battle on brings it back too.
struct TrayPutAway {
    private var lastWho = -1
    private var wasAuto = false

    /// `who`: the character choosing with the tray asked for (their id: a place in the party can change in the
    /// middle of a turn, when somebody before them is blown away), nil for nobody.
    mutating func comesBack(who: Int?, auto: Bool) -> Bool {
        let switchedOn = auto && !wasAuto, newTurn = who != nil && who != lastWho
        wasAuto = auto
        lastWho = who ?? -1
        return auto ? switchedOn : newTurn
    }
}

/// The game's own battle windows switched off (ScreenPart.windows): when they are left off the
/// picture, because the status panel shows the same. It has to be showing it: the Auto tab has the
/// party and the commands, Enemy Info the party only (so the windows are back while someone chooses
/// there), the other tabs neither. Windows no page of ours draws (slot reels, ...) the engine keeps
/// by itself.
enum PanelWindows {
    static func hidden(tab: PanelTab, guideOpen: Bool, choosing: Bool) -> Bool {
        switch tab {
        case _ where guideOpen: false
        case .auto: true
        case .enemies: !choosing
        default: false
        }
    }
}

/// What is drawn over the picture with a status panel: the enemies all battle long, the party
/// while the game's own windows are off. Each has its switch (ScreenParts).
struct BattleHuds: Equatable {
    var state: CompanionSnapshot
    var enemies: Bool
    var party: Bool
}

/// What is left of a member's Barrier and MBarrier, in the game's own colours, while either is up.
struct BarrierBars: View {
    let member: CompanionSnapshot.Member
    var height: CGFloat = 3
    /// The shields before the bars, which tell them from HP and ATB; left out where there is no room.
    var icon: CGFloat = 0
    var track = Color.black.opacity(0.55)

    static func up(_ m: CompanionSnapshot.Member) -> Bool { m.barrier > 0 || m.mbarrier > 0 }

    var body: some View {
        HStack(spacing: 6) {
            half(member.barrier, Color(red: 1, green: 0.38, blue: 0.38), "shield.fill")
            half(member.mbarrier, Color(red: 1, green: 0.62, blue: 0.25), "shield.lefthalf.filled")
        }
    }

    private func half(_ f: Double, _ color: Color, _ symbol: String) -> some View {
        HStack(spacing: 3) {
            if icon > 0 {
                Image(systemName: symbol).font(.system(size: icon, weight: .bold)).foregroundStyle(color)
                    .shadow(color: .black, radius: 1.5)
            }
            GeometryReader { g in BattleHud.bar(f, color, width: g.size.width, height: height, track: track) }
                .frame(height: height + 2)
        }
        .opacity(f > 0 ? 1 : 0)
    }
}

/// The party's names, HP, MP and ATB drawn straight over the battle, bottom right, where the
/// game's own windows are left off: between turns with Minimal between turns, and with Minimal
/// battle windows (Android's BattleHud, with more in it). No window; a bar under HP and MP, a
/// thin ATB line below, and Barrier and MBarrier while they last. Not touchable.
struct PartyHud: View {
    let state: CompanionSnapshot
    /// The part of the game's picture that is clear of the screen's corners and camera.
    let picture: CGRect
    @Environment(\.remastered) private var remastered

    var body: some View {
        let s = picture.height / 1080
        let small = BattleHud.small(picture)
        let size = BattleHud.textSize(picture), width = Self.width(picture)
        let gap = max(6, 16 * s), mpW = width * 0.28, hpW = width - mpW - gap
        let bar = max(3, 7 * s), line = max(2, 5 * s)
        VStack(spacing: max(small ? 4 : 6, 18 * s)) {
            ForEach(state.party.indices, id: \.self) { i in
                let m = state.party[i]
                let f = Double(m.hp) / Double(max(m.mhp, 1)), g = Double(m.mp) / Double(max(m.mmp, 1))
                VStack(spacing: line) {
                    HStack(alignment: .firstTextBaseline, spacing: gap) {
                        HStack(alignment: .firstTextBaseline, spacing: 5) {
                            Text(m.name).lineLimit(1).minimumScaleFactor(0.6)
                            Spacer(minLength: 2)
                            (remastered ? Text(verbatim: "\(m.hp)").font(.figure(size * 1.12)) : Text("\(m.hp)")).monospacedDigit().lineLimit(1).fixedSize()
                                .foregroundStyle(CompanionPanel.levelColor(m.hp, m.mhp, .white))
                        }
                        .frame(width: hpW)
                        (remastered ? Text(verbatim: "\(m.mp)").font(.figure(size * 1.05)) : Text("\(m.mp)")).monospacedDigit().lineLimit(1).minimumScaleFactor(0.7)
                            .foregroundStyle(CompanionPanel.levelColor(m.mp, m.mmp, Self.mpText))
                            .frame(width: mpW, alignment: .trailing)
                    }
                    .font(.system(size: size, weight: .bold))
                    .foregroundStyle(.white)
                    .shadow(color: .black, radius: 0, x: 1, y: 1)
                    .shadow(color: .black, radius: 1.5)
                    HStack(spacing: gap) {
                        BattleHud.bar(f, BattleHud.hpColor(f), width: hpW, height: bar)
                        BattleHud.bar(g, Self.mpBar, width: mpW, height: bar)
                    }
                    WithAtb(member: m) { BattleHud.bar($0, Self.atb, width: width, height: max(1.5, 3.5 * s), live: true) }
                    if BarrierBars.up(m) {
                        BarrierBars(member: m, height: max(2, 5 * s), icon: size * 0.75)
                    }
                }
            }
        }
        .frame(width: width)
        .background { if remastered { RemasterPlate(from: .trailing).padding(.vertical, -max(8, 22 * s)).padding(.trailing, -max(10, 28 * s)).padding(.leading, -width * 0.3) } }
        .padding(.trailing, max(10, 28 * s)).padding(.bottom, max(8, 22 * s))
        .frame(width: picture.width, height: picture.height, alignment: .bottomTrailing)
        .offset(x: picture.minX, y: picture.minY)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    static let smallWidth: CGFloat = 130
    static func width(_ picture: CGRect) -> CGFloat { max(BattleHud.small(picture) ? smallWidth : 148, 360 * picture.height / 1080) }
    static let mpText = Color(red: 0.72, green: 0.86, blue: 1), mpBar = Color(red: 0.36, green: 0.64, blue: 0.98)
    static let atb = Color(red: 0.94, green: 0.88, blue: 0.44)
}

/// The same status side by side in the strip under a small picture (PlayLayout.partyRow), so the
/// fighters stay in view: name and HP, the HP bar with MP and its bar beside it, ATB, barriers.
struct PartyRow: View {
    let state: CompanionSnapshot
    let row: CGRect
    @Environment(\.remastered) private var remastered

    /// Remastered: the game's narrow figures, without a separator in them.
    private func figure(_ n: Int, _ size: CGFloat) -> Text {
        remastered ? Text(verbatim: "\(n)").font(.figure(size + 1.5)) : Text("\(n)").font(.system(size: size, weight: .bold))
    }

    var body: some View {
        let gap: CGFloat = row.width < 240 ? 7 : 10, w = (row.width - 2 * gap) / 3      // three places, as in the game
        let track = Color.white.opacity(0.22)       // on black
        let hpW = w * 0.46, mpText: CGFloat = 20, mpW = w - hpW - mpText - 6
        HStack(alignment: .top, spacing: gap) {
            ForEach(state.party.prefix(3).indices, id: \.self) { i in
                let m = state.party[i]
                let f = Double(m.hp) / Double(max(m.mhp, 1)), g = Double(m.mp) / Double(max(m.mmp, 1))
                VStack(spacing: 1.5) {
                    HStack(alignment: .firstTextBaseline, spacing: 3) {
                        Text(m.name).lineLimit(1).minimumScaleFactor(0.6).layoutPriority(1)
                        Spacer(minLength: 0)
                        figure(m.hp, 10).monospacedDigit().lineLimit(1).fixedSize()
                            .foregroundStyle(CompanionPanel.levelColor(m.hp, m.mhp, .white))
                    }
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.white)
                    HStack(spacing: 3) {
                        BattleHud.bar(f, BattleHud.hpColor(f), width: hpW, height: 3, track: track)
                        figure(m.mp, 9).monospacedDigit()
                            .lineLimit(1).minimumScaleFactor(0.7)
                            .foregroundStyle(CompanionPanel.levelColor(m.mp, m.mmp, PartyHud.mpText))
                            .frame(width: mpText, height: 10, alignment: .trailing)
                        BattleHud.bar(g, PartyHud.mpBar, width: mpW, height: 3, track: track)
                    }
                    WithAtb(member: m) { BattleHud.bar($0, PartyHud.atb, width: w, height: 1.5, track: track, live: true) }
                    if BarrierBars.up(m) { BarrierBars(member: m, height: 2, icon: 7, track: track).frame(height: 8) }
                }
                .frame(width: w)
            }
        }
        .frame(width: row.width, height: row.height, alignment: .topLeading)
        .offset(x: row.minX, y: row.minY)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// The side tray's grab handle: a short upright bar on a dark tab, so it shows over any scene.
struct SideTrayHandle: View {
    /// Something can be missed in this part of the story (the side tray's Auto tab lists it): the
    /// grip glows light yellow.
    var glow = false
    /// For the right edge: rounded on its left.
    var right = false
    @Environment(\.remastered) private var remastered

    var body: some View {
        shape
            .fill(Color.black.opacity(0.45))
            .frame(width: 14, height: 64)
            .overlay(
                Capsule().fill(remastered ? Remaster.rgb(0xDDE5F8) : .white.opacity(0.55)).frame(width: 4, height: 40).opacity(glow ? 0 : 1)
            )
            .overlay { if glow { SideTrayGlow(shape: shape, grip: true) } }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: right ? .trailing : .leading)
            .accessibilityLabel(glow ? "Side tray: something can be missed here" : "Side tray")
    }

    private var shape: UnevenRoundedRectangle {
        right ? UnevenRoundedRectangle(topLeadingRadius: 10, bottomLeadingRadius: 10)
              : UnevenRoundedRectangle(bottomTrailingRadius: 10, topTrailingRadius: 10)
    }

}

/// The side tray's round button, in place of the handle (SideTrayOpener): the player puts it anywhere.
struct SideTrayButton: View {
    /// As the handle's.
    var glow = false
    /// The tray comes from the right edge.
    var right = false
    let side: CGFloat
    @Environment(\.remastered) private var remastered

    var body: some View {
        Image(systemName: right ? "sidebar.right" : "sidebar.left")
            .font(.system(size: side * 0.4, weight: .semibold))
            .foregroundStyle(glow ? SideTrayGlow<Circle>.yellow : .white.opacity(0.9))
            .frame(width: side, height: side)
            .background(Color.black.opacity(0.45), in: Circle())
            .overlay {
                if glow {
                    SideTrayGlow(shape: Circle())
                } else if remastered {
                    Circle().strokeBorder(LinearGradient(colors: WindowFrame.metal, startPoint: .topLeading, endPoint: .bottomTrailing).opacity(0.8), lineWidth: 1.5)
                } else {
                    Circle().strokeBorder(.white.opacity(0.55), lineWidth: 1.5)
                }
            }
            .accessibilityLabel(glow ? "Side tray: something can be missed here" : "Side tray")
    }
}

/// The light yellow glow of the side tray's handle or button. A view of its own, so that nothing pulses
/// while nothing glows: a pulse has the whole screen gone through for each frame, and they are there
/// all the time.
private struct SideTrayGlow<S: InsettableShape>: View {
    let shape: S
    /// The handle: only its bar glows, with no outline.
    var grip = false
    @State private var pulse = false
    static var yellow: Color { Color(red: 1, green: 0.92, blue: 0.55) }

    var body: some View {
        ZStack {
            if grip {
                Capsule().fill(Self.yellow).frame(width: 4, height: 40)
                    .shadow(color: Self.yellow.opacity(pulse ? 0.9 : 0.4), radius: pulse ? 6 : 3)
            } else {
                shape.strokeBorder(Self.yellow.opacity(pulse ? 0.95 : 0.45), lineWidth: 2)
                    .shadow(color: Self.yellow.opacity(pulse ? 0.9 : 0.3), radius: pulse ? 6 : 3)
            }
        }
        .onAppear { withAnimation(.easeInOut(duration: 1.2).repeatForever()) { pulse = true } }
    }
}
