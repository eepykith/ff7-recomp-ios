import SwiftUI

/// A battle as it looks in one way to play, small: the real panel, trays and what lies over the
/// picture, on this device's own layout, with a drawn battle in the place of the game's. What is off
/// is an outline where it would be (Settings › Game screen).
struct GameScreenPreview: View {
    let way: PlayWay
    let parts: ScreenParts
    /// The app's window: this device's screen, whichever way it is held.
    let window: CGSize
    /// An iPhone Duo's hinge, open or not; nil on a device without one.
    var hingeOpen: Bool?
    /// The game's window colours, from the newest save.
    var colors: [UInt32] = []
    /// A tap on a part, on or off. Nil: a picture only, without outlines.
    var onTap: ((ScreenPart) -> Void)?
    /// A banner to show for a moment, as in play.
    var banner: ScreenPart?

    @AppStorage(PanelLook.key) private var style = PanelLook.standard
    @AppStorage(GameOptions.Key.stretch) private var stretch = false
    @AppStorage(GameOptions.Key.swapSides) private var swapSides = false
    @AppStorage(GameOptions.Key.battleTray) private var battleTray = true
    @AppStorage(GameOptions.Key.battleMinimal) private var battleMinimal = false
    @AppStorage(GameOptions.Key.battleHudAlways) private var battleHudAlways = false
    @AppStorage(GameOptions.Key.sideTray) private var sideTray = true
    @AppStorage(GameOptions.Key.sideTrayRight) private var sideTrayRight = false
    @AppStorage(GameOptions.Key.sideTrayOpener) private var sideTrayOpener = SideTrayOpener.handle
    @AppStorage(PadSettings.shownKey) private var padHidden = ""
    @AppStorage(PadSettings.layoutKey) private var padLayout = ""
    @AppStorage(DpadStyle.key) private var dpadStyle = DpadStyle.ring

    var body: some View {
        let stage = PreviewStage(way: way, window: window, hingeOpen: hingeOpen, stretch: stretch, swapSides: swapSides)
        Color.clear
            .aspectRatio(stage.size.width / max(1, stage.size.height), contentMode: .fit)
            .overlay {
                GeometryReader { g in
                    let k = g.size.width / max(1, stage.size.width)
                    ZStack(alignment: .topLeading) {
                        screen(stage)
                            .frame(width: stage.size.width, height: stage.size.height, alignment: .topLeading)
                            .panelLook(style, windowColors: colors)
                            .environment(\.colorScheme, .dark)
                            .environment(\.dynamicTypeSize, .large)
                            .defaultAppStorage(Self.sampleSettings)
                            .clipped()
                            .allowsHitTesting(false)
                            .scaleEffect(k, anchor: .topLeading)
                        if let onTap { spots(stage, k, onTap) }
                    }
                    .frame(width: g.size.width, height: g.size.height, alignment: .topLeading)
                }
            }
            .background(.black)
            .clipShape(frame)
            .overlay { frame.strokeBorder(Color(white: 0.32), lineWidth: 1.5) }
            .accessibilityHidden(true)
    }

    private var frame: RoundedRectangle { RoundedRectangle(cornerRadius: (way == .tv ? 5 : 14) * (onTap == nil ? 0.5 : 1), style: .continuous) }

    /// The panel's own settings here: its Auto tab, whatever tab it was left on, and nothing that moves.
    private static let sampleSettings: UserDefaults = {
        let d = UserDefaults(suiteName: "preview") ?? .standard
        d.set(PanelTab.auto.rawValue, forKey: PanelTab.key)
        d.set(false, forKey: PanelLook.motionKey)
        d.set(false, forKey: PanelLook.rollingKey)
        return d
    }()

    // ---- what is on ----------------------------------------------------------------------------

    /// Single Screen Mode: the battle tray is down between turns, as this shows it.
    private var quiet: Bool { battleTray && battleMinimal }
    private var windowsOn: Bool { way == .single ? !battleTray : parts.shows(.windows, way) }
    private var enemiesOn: Bool { parts.shows(.enemies, way) && (way != .single || battleTray || battleHudAlways) }
    private var partyOn: Bool { parts.shows(.party, way) && (way == .single ? quiet : !windowsOn) }
    private var handleOn: Bool { parts.shows(.handle, way) && sideTray }

    /// What a tap can change now: a part that has nothing to show for another setting's sake is left out.
    private var spotParts: [ScreenPart] {
        switch way {
        case .single: [.enemies] + (quiet ? [.party] : []) + (sideTray ? [.handle] : [])
        case .upright, .beside, .tv: [.windows, .enemies] + (windowsOn ? [] : [.party])
        }
    }

    private func isOn(_ part: ScreenPart) -> Bool {
        switch part {
        case .windows: windowsOn
        case .enemies: enemiesOn
        case .party: partyOn
        case .handle: handleOn
        case .skills, .awards: parts.shows(part, way)
        }
    }

    // ---- the screen ----------------------------------------------------------------------------

    @ViewBuilder
    private func screen(_ stage: PreviewStage) -> some View {
        let layout = stage.layout
        let state = way == .single && quiet ? Self.waiting : Self.choosing
        let pad = layout?.padItems(shown: PadSettings.shown(padHidden), adjust: PadSettings.layouts(padLayout)[layout?.padKey ?? ""] ?? [:]) ?? []
        ZStack(alignment: .topLeading) {
            BattleScene()
                .frame(width: stage.picture.width, height: stage.picture.height)
                .offset(x: stage.picture.minX, y: stage.picture.minY)
            if windowsOn {
                GameWindows(colors: colors)
                    .frame(width: stage.picture.width, height: stage.picture.height)
                    .offset(x: stage.picture.minX, y: stage.picture.minY)
                    .transition(.opacity)
            }
            if let panel = layout?.panel {
                CompanionPanel(state: state)
                    .frame(width: panel.width, height: panel.height)
                    .offset(x: panel.minX, y: panel.minY)
            }
            if let deck = layout?.deck, let columns = layout?.deckColumns {
                CompanionDeck(state: state, columns: columns) { _ in }
                    .frame(width: deck.width, height: deck.height)
                    .offset(x: deck.minX, y: deck.minY)
            }
            if enemiesOn {
                BattleHud(state: state, picture: stage.clear, whole: stage.picture, pad: way == .single ? [] : pad.map(\.frame),
                          onTV: way == .tv, wide: AspectMode.current == .widescreen)
                    .transition(.opacity)
            }
            if partyOn {
                Group {
                    if let row = layout?.partyRow(safe: stage.safe, pad: pad) { PartyRow(state: state, row: row) } else { PartyHud(state: state, picture: stage.clear) }
                }
                .transition(.opacity)
            }
            if way != .single || !battleTray {
                ForEach(pad) { item in PadItemView(item: item, held: 0, dpadStyle: dpadStyle) }.opacity(0.7)
            }
            if way == .single { trays(stage, state) }
            if let banner {
                Group {
                    if banner == .awards { AchievementBanner(name: "First Blood", points: 5, onTV: way == .tv) }
                    else { ESkillBanner(text: "Matra Magic (Custom Sweeper)", onTV: way == .tv) }
                }
                .frame(width: stage.picture.width)
                .offset(x: stage.picture.minX, y: stage.picture.minY + (way == .tv ? stage.picture.height * 0.04 : 10))
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }

    @ViewBuilder
    private func trays(_ stage: PreviewStage, _ state: CompanionSnapshot) -> some View {
        let size = stage.size, drawn = stage.picture
        if battleTray && !battleMinimal {
            let height = max(0, size.height - drawn.minY - drawn.height * 342 / 480)
            BattleTray(state: state, onHide: {}, inset: EdgeInsets(top: 0, leading: stage.safe.leading, bottom: stage.safe.bottom * 0.5, trailing: stage.safe.trailing))
                .frame(width: size.width, height: height)
                .offset(y: size.height - height)
        } else if quiet {
            Capsule().fill(.white.opacity(0.3)).frame(width: 44, height: 4)
                .offset(x: (size.width - 44) / 2, y: size.height - stage.safe.bottom - 18)
        }
        if handleOn {
            let r = opener(stage)
            Group {
                if sideTrayOpener == .button { SideTrayButton(right: sideTrayRight, side: r.width) } else { SideTrayHandle(right: sideTrayRight) }
            }
            .frame(width: r.width, height: r.height)
            .offset(x: r.minX, y: r.minY)
            .transition(.opacity)
        }
    }

    /// The side tray's handle, or its round button where the player has it.
    private func opener(_ stage: PreviewStage) -> CGRect {
        guard sideTrayOpener == .button, let layout = stage.layout else { return stage.handle(right: sideTrayRight) }
        let trayUp = battleTray && !battleMinimal
        return layout.trayButton(safe: stage.safe, right: sideTrayRight, adjust: PadSettings.layouts(padLayout)[layout.padKey]?[.tray],
                                 above: trayUp ? stage.picture.minY + stage.picture.height * 342 / 480 - 4 : nil).frame
    }

    // ---- taps ----------------------------------------------------------------------------------

    private func spots(_ stage: PreviewStage, _ k: CGFloat, _ onTap: @escaping (ScreenPart) -> Void) -> some View {
        ForEach(spotParts, id: \.self) { part in
            let r = part == .handle ? opener(stage) : stage.spot(part, right: sideTrayRight, windowsOn: windowsOn)
            // no smaller to the finger than this
            let w = r.width * k, h = r.height * k, tapW = max(w, 40), tapH = max(h, 40)
            Button { onTap(part) } label: {
                ZStack {
                    if !isOn(part) {
                        let ghost = RoundedRectangle(cornerRadius: 5, style: .continuous)
                        ghost.fill(.black.opacity(0.35))
                        ghost.strokeBorder(.white.opacity(0.55), style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                        if part == .handle {
                            Image(systemName: "plus").font(.system(size: 8, weight: .bold))
                        } else {
                            let name = Text(part.spot).font(.system(size: 11, weight: .semibold)).lineLimit(1)
                            ViewThatFits(in: .horizontal) {
                                HStack(spacing: 3) {
                                    Image(systemName: "plus").font(.system(size: 8, weight: .bold))
                                    name
                                }
                                // a small picture: the name alone
                                name.minimumScaleFactor(0.6)
                            }
                            .padding(.horizontal, 2)
                        }
                    }
                }
                .foregroundStyle(.white.opacity(0.85))
                .frame(width: w, height: h)
                .frame(width: tapW, height: tapH)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .position(x: min(max(r.midX * k, tapW / 2), stage.size.width * k - tapW / 2), y: r.midY * k)
        }
    }

    // ---- a battle to show ------------------------------------------------------------------------

    /// Someone's turn.
    private static let choosing: CompanionSnapshot = {
        var s = waiting
        s.bm.st = 1; s.bm.who = 0
        s.bm.cmds = [("Attack", 1, 0, 0), ("Magic", 2, 0, 1), ("Summon", 3, 0, 2), ("Item", 4, 0, 3), ("Steal", 5, 1, 0), ("Sense", 6, 1, 1)]
            .map { BattleMenuState.Command(id: $0.1, c: $0.2, r: $0.3, n: $0.0) }
        s.bm.xmax = 2
        s.party[0].atb = 65535
        return s
    }()

    /// Nobody's.
    private static let waiting: CompanionSnapshot = {
        var s = CompanionSnapshot()
        s.ready = 1; s.mode = "battle"; s.speedx = "1"
        s.party = [("Cloud", 0, 1257, 1450, 248, 0.45), ("Aerith", 3, 1005, 1094, 245, 0.72), ("Tifa", 2, 811, 1260, 134, 0.9)].map {
            var m = CompanionSnapshot.Member()
            (m.name, m.id, m.lv, m.hp, m.mhp, m.mp, m.mmp) = ($0.0, $0.1, 24, $0.2, $0.3, $0.4, 248)
            m.atb = Int($0.5 * 65535)
            return m
        }
        s.enemies = [(1, 400), (2, 230)].map {
            var e = CompanionSnapshot.Enemy()
            (e.slot, e.name, e.hp, e.mhp, e.lv, e.weak) = ($0.0, "Custom Sweeper", $0.1, 400, 15, ["Lightning"])
            return e
        }
        s.bm.lim = [120, 188, 90]
        return s
    }()
}

/// Where everything is on the screen a preview shows, in that screen's own points.
private struct PreviewStage {
    let way: PlayWay
    let size: CGSize
    /// Nil on the TV, which has the picture alone.
    let layout: PlayLayout?
    let safe: EdgeInsets
    /// The game's picture as drawn (Stretch to fill counted), and the part clear of the screen's corners and camera.
    let picture: CGRect, clear: CGRect

    init(way: PlayWay, window: CGSize, hingeOpen: Bool?, stretch: Bool, swapSides: Bool) {
        self.way = way
        let aspect = AspectMode.current.ratio
        if way == .tv {
            size = CGSize(width: 1280, height: 720)
            layout = nil; safe = EdgeInsets()
            let width = min(size.width, size.height * aspect)
            picture = CGRect(x: (size.width - width) / 2, y: (size.height - width / aspect) / 2, width: width, height: width / aspect)
            clear = picture.insetBy(dx: picture.width * 0.03, dy: picture.height * 0.03)
            return
        }
        let short = min(window.width, window.height), long = max(window.width, window.height)
        if way == .upright {
            // closed, an iPhone Duo's window is its outer screen, which isn't played upright: the inner one's size
            size = PlayOrientation.allowsPortrait(window, hingeOpen: hingeOpen) ? CGSize(width: short, height: long) : CGSize(width: 669, height: 951)
        } else {
            size = CGSize(width: long, height: short)
        }
        safe = PadSettings.insets(for: size) ?? EdgeInsets()
        let l = PlayLayout(size: size, safe: safe, aspect: aspect, fold: hingeOpen != nil,
                           sideBySide: way == .beside ? (swapSides ? .left : .right) : nil)
        layout = l
        let whole = CGRect(origin: .zero, size: size)
        if stretch && way == .single && AspectMode.current == .widescreen {
            picture = whole
        } else if stretch && way == .upright {
            picture = CGRect(x: 0, y: l.picture.minY, width: size.width, height: l.picture.height)
        } else {
            picture = l.picture
        }
        let left = max(picture.minX, safe.leading), top = max(picture.minY, safe.top)
        clear = CGRect(x: left, y: top, width: min(picture.maxX, size.width - safe.trailing) - left,
                       height: min(picture.maxY, size.height - safe.bottom * 0.5) - top)
    }

    func handle(right: Bool) -> CGRect {
        CGRect(x: right ? size.width - 28 : 0, y: (size.height - 96) / 2, width: 28, height: 96)
    }

    /// Where a part is, near enough for a finger and an outline.
    func spot(_ part: ScreenPart, right: Bool, windowsOn: Bool) -> CGRect {
        let s = clear.height / 1080, small = BattleHud.small(clear)
        switch part {
        case .enemies:
            let onTV = way == .tv, line = BattleHud.nameSize(clear, onTV: onTV)
            let width = small ? min(96, clear.width - PartyHud.smallWidth - 40) : BattleHud.barWidth(clear, onTV: onTV)
            let top = max(clear.minY + max(14, 58 * s), picture.minY + picture.height * BattleHud.start(wide: AspectMode.current == .widescreen, onTV: onTV) + 2)
            return CGRect(x: clear.minX + 6, y: top - 6, width: width + 2 * line, height: 4.6 * line + 12)
        case .party:
            if let row = layout?.partyRow(safe: safe, pad: []) { return row }
            let line = BattleHud.textSize(clear), width = PartyHud.width(clear) + 20
            let height = 3 * (line * 1.9) + 2 * max(small ? 4 : 6, 18 * s) + 12
            return CGRect(x: clear.maxX - width, y: clear.maxY - height - 4, width: width - 6, height: height)
        case .windows:
            // their place; off, only the part that isn't the party's status now
            let all = GameWindows.band(in: picture)
            return windowsOn ? all : CGRect(x: all.minX, y: all.minY, width: all.width * 0.5, height: all.height)
        case .handle: return handle(right: right)
        case .skills, .awards: return CGRect(x: picture.midX - 100, y: picture.minY + 10, width: 200, height: 44)
        }
    }
}

/// The game's own battle windows, near enough to know them by.
private struct GameWindows: View {
    let colors: [UInt32]

    /// In the middle 4:3 of a wide picture, at its foot.
    static func band(in p: CGRect) -> CGRect {
        let w = min(p.width, p.height * 4 / 3)
        return CGRect(x: p.midX - w / 2, y: p.minY + p.height * 0.77, width: w, height: p.height * 0.225)
    }

    var body: some View {
        GeometryReader { g in
            let r = Self.band(in: CGRect(origin: .zero, size: g.size)), u = r.height / 108
            HStack(spacing: 0) {
                window {
                    HStack(alignment: .top, spacing: 44 * u) {
                        column(["Cloud", "Aerith", "Tifa"], u)
                        column(["Attack", "Magic", "Item"], u)
                    }
                }
                .frame(width: r.width * 0.56)
                window {
                    HStack(alignment: .top, spacing: 16 * u) {
                        column(["1257", "1005", "811"], u)
                        column(["248", "245", "134"], u)
                        bars([0.47, 0.74, 0.35], Color(red: 0.55, green: 0.9, blue: 0.95), u)
                        bars([1, 0.72, 0.9], Color(red: 0.95, green: 0.92, blue: 0.6), u)
                    }
                }
            }
            .frame(width: r.width, height: r.height)
            .offset(x: r.minX, y: r.minY)
        }
    }

    private func window(@ViewBuilder _ content: () -> some View) -> some View {
        content()
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .background { Image(uiImage: WindowPaint.image(colors.count == 4 ? colors : Remaster.gameColors, level: 80)).resizable() }
            .overlay { RoundedRectangle(cornerRadius: 3).strokeBorder(Color(white: 0.82), lineWidth: 2.5) }
            .clipShape(RoundedRectangle(cornerRadius: 3))
    }

    private func column(_ words: [String], _ u: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 6 * u) {
            ForEach(words, id: \.self) { Text(verbatim: $0).font(.system(size: 20 * u, weight: .semibold)).lineLimit(1).frame(height: 24 * u) }
        }
        .foregroundStyle(.white)
        .fixedSize()
    }

    private func bars(_ parts: [Double], _ color: Color, _ u: CGFloat) -> some View {
        VStack(spacing: 6 * u) {
            ForEach(parts, id: \.self) { f in
                ZStack(alignment: .leading) {
                    Rectangle().fill(.black.opacity(0.4))
                    Rectangle().fill(color).frame(width: 60 * u * f)
                }
                .frame(width: 60 * u, height: 11 * u)
                .overlay { Rectangle().strokeBorder(Color(white: 0.75), lineWidth: 1.5) }
                .frame(height: 24 * u)
            }
        }
    }
}

/// A battlefield at night in the place of the game's, which FF7Recomp doesn't come with.
private struct BattleScene: View {
    var body: some View {
        GeometryReader { g in
            let w = g.size.width, h = g.size.height
            ZStack(alignment: .topLeading) {
                LinearGradient(stops: [.init(color: Color(red: 0.03, green: 0.05, blue: 0.1), location: 0),
                                       .init(color: Color(red: 0.07, green: 0.16, blue: 0.2), location: 0.36),
                                       .init(color: Color(red: 0.2, green: 0.42, blue: 0.4), location: 0.52)],
                               startPoint: .top, endPoint: .bottom)
                // the plant behind: columns and pipes against the light
                Canvas { c, size in
                    let dark = Color(red: 0.03, green: 0.06, blue: 0.09)
                    for (x, wide, top) in [(0.02, 0.07, 0.2), (0.15, 0.04, 0.3), (0.24, 0.1, 0.12), (0.41, 0.03, 0.28), (0.5, 0.08, 0.22),
                                           (0.63, 0.05, 0.33), (0.72, 0.12, 0.16), (0.9, 0.06, 0.26)] {
                        c.fill(Path(CGRect(x: x * size.width, y: top * size.height, width: wide * size.width, height: size.height)), with: .color(dark.opacity(0.85)))
                    }
                    for (y, high) in [(0.34, 0.02), (0.42, 0.035)] {
                        c.fill(Path(CGRect(x: 0, y: y * size.height, width: size.width, height: high * size.height)), with: .color(dark.opacity(0.7)))
                    }
                }
                .frame(width: w, height: h * 0.54)
                .clipped()
                Rectangle()
                    .fill(LinearGradient(colors: [Color(red: 0.2, green: 0.25, blue: 0.24), Color(red: 0.05, green: 0.06, blue: 0.07)], startPoint: .top, endPoint: .bottom))
                    .frame(width: w, height: h * 0.48).offset(y: h * 0.52)
                Ellipse()
                    .fill(RadialGradient(colors: [Color(red: 0.55, green: 0.95, blue: 0.85).opacity(0.32), .clear], center: .center, startRadius: 0, endRadius: w * 0.4))
                    .frame(width: w * 0.95, height: h * 0.5).offset(x: w * 0.02, y: h * 0.42)
                figure(.machine, x: 0.24, y: 0.62, high: 0.24, w, h)
                figure(.machine, x: 0.4, y: 0.74, high: 0.28, w, h)
                figure(.swordsman, x: 0.66, y: 0.6, high: 0.25, w, h)
                figure(.mage, x: 0.8, y: 0.68, high: 0.25, w, h)
                figure(.fighter, x: 0.7, y: 0.755, high: 0.25, w, h)
            }
        }
        .clipped()
    }

    /// Its feet at `y`, on a shadow; the light is behind it.
    private func figure(_ who: Silhouette.Who, x: Double, y: Double, high: Double, _ w: CGFloat, _ h: CGFloat) -> some View {
        let size = high * h, shape = Silhouette(who: who)
        return ZStack(alignment: .bottom) {
            Ellipse().fill(.black.opacity(0.5)).frame(width: size * 1.05, height: size * 0.16).offset(y: size * 0.07)
            shape.fill(LinearGradient(colors: [Color(red: 0.16, green: 0.27, blue: 0.3), Color(red: 0.03, green: 0.05, blue: 0.07)], startPoint: .top, endPoint: .bottom))
                .overlay { shape.stroke(Color(red: 0.6, green: 0.95, blue: 0.88).opacity(0.5), lineWidth: max(0.6, size * 0.008)) }
                .frame(width: size, height: size)
        }
        .position(x: x * w, y: y * h - size / 2)
    }
}

/// A fighter against the light, in a square with the feet on its lower edge.
private struct Silhouette: Shape {
    enum Who { case swordsman, mage, fighter, machine }
    let who: Who

    func path(in r: CGRect) -> Path {
        var all = Path()
        for piece in pieces {
            var p = Path()
            p.addLines(piece.map { CGPoint(x: r.minX + $0.0 * r.width, y: r.minY + $0.1 * r.height) })
            p.closeSubpath()
            all = all.union(p)
        }
        for (x, y, rx, ry) in rounds {
            all = all.union(Path(ellipseIn: CGRect(x: r.minX + (x - rx) * r.width, y: r.minY + (y - ry) * r.height, width: 2 * rx * r.width, height: 2 * ry * r.height)))
        }
        return all
    }

    /// Heads, joints: centre and radii.
    private var rounds: [(Double, Double, Double, Double)] {
        switch who {
        case .swordsman: [(0.55, 0.2, 0.058, 0.07), (0.63, 0.33, 0.06, 0.05)]
        case .mage: [(0.5, 0.17, 0.052, 0.066)]
        case .fighter: [(0.46, 0.2, 0.054, 0.066), (0.27, 0.36, 0.036, 0.036), (0.36, 0.42, 0.036, 0.036)]
        case .machine: [(0.5, 0.2, 0.15, 0.09), (0.36, 0.66, 0.07, 0.07), (0.66, 0.66, 0.07, 0.07)]
        }
    }

    private var pieces: [[(Double, Double)]] {
        switch who {
        case .swordsman: [
            // hair
            [(0.49, 0.2), (0.42, 0.13), (0.49, 0.13), (0.47, 0.03), (0.54, 0.1), (0.59, 0.0), (0.61, 0.1), (0.7, 0.06), (0.64, 0.16), (0.7, 0.2), (0.61, 0.23)],
            // body and belt
            [(0.49, 0.28), (0.65, 0.28), (0.63, 0.5), (0.5, 0.5)],
            // legs, apart
            [(0.49, 0.48), (0.59, 0.5), (0.5, 0.74), (0.48, 0.95), (0.49, 1.0), (0.34, 1.0), (0.36, 0.95), (0.39, 0.72)],
            [(0.55, 0.49), (0.64, 0.48), (0.73, 0.73), (0.78, 0.95), (0.82, 1.0), (0.67, 1.0), (0.66, 0.94), (0.6, 0.75)],
            // both arms to the hilt
            [(0.5, 0.29), (0.55, 0.36), (0.42, 0.47), (0.36, 0.43)],
            [(0.62, 0.32), (0.65, 0.38), (0.44, 0.5), (0.4, 0.46)],
            // the great sword
            [(0.44, 0.52), (0.4, 0.55), (0.33, 0.45), (0.37, 0.41)],
            [(0.38, 0.38), (0.29, 0.47), (-0.06, 0.1), (-0.06, -0.02), (0.05, 0.02)]]
        case .mage: [
            // hair, with its long braid
            [(0.44, 0.17), (0.46, 0.08), (0.54, 0.08), (0.58, 0.15), (0.58, 0.26), (0.62, 0.42), (0.6, 0.52), (0.56, 0.42), (0.54, 0.24)],
            // the dress, wide at its foot
            [(0.45, 0.24), (0.56, 0.24), (0.56, 0.42), (0.65, 0.93), (0.37, 0.93), (0.44, 0.42)],
            // boots
            [(0.42, 0.9), (0.49, 0.9), (0.49, 1.0), (0.38, 1.0)], [(0.54, 0.9), (0.61, 0.9), (0.65, 1.0), (0.54, 1.0)],
            // arms out to the staff
            [(0.45, 0.26), (0.47, 0.33), (0.34, 0.46), (0.29, 0.42)], [(0.55, 0.27), (0.56, 0.34), (0.42, 0.55), (0.37, 0.52)],
            [(0.17, 0.15), (0.2, 0.14), (0.47, 0.76), (0.44, 0.77)],
            [(0.12, 0.13), (0.14, 0.04), (0.22, 0.02), (0.26, 0.1), (0.21, 0.17), (0.15, 0.18)]]
        case .fighter: [
            // hair, down her back
            [(0.41, 0.17), (0.44, 0.1), (0.53, 0.1), (0.57, 0.18), (0.63, 0.4), (0.66, 0.58), (0.6, 0.55), (0.53, 0.3)],
            [(0.42, 0.27), (0.55, 0.27), (0.54, 0.48), (0.57, 0.56), (0.41, 0.56), (0.44, 0.45)],
            // a deep stance
            [(0.41, 0.53), (0.51, 0.55), (0.38, 0.76), (0.32, 0.94), (0.33, 1.0), (0.18, 1.0), (0.22, 0.94), (0.28, 0.72)],
            [(0.48, 0.54), (0.57, 0.52), (0.71, 0.72), (0.75, 0.94), (0.79, 1.0), (0.64, 1.0), (0.64, 0.94), (0.59, 0.76)],
            // fists up
            [(0.42, 0.28), (0.45, 0.35), (0.36, 0.45), (0.27, 0.39), (0.27, 0.33), (0.36, 0.37)],
            [(0.53, 0.29), (0.55, 0.36), (0.45, 0.5), (0.35, 0.45), (0.37, 0.4), (0.45, 0.43)]]
        case .machine: [
            // a walking gun turret
            [(0.3, 0.22), (0.7, 0.22), (0.8, 0.36), (0.74, 0.56), (0.28, 0.56), (0.22, 0.36)],
            [(0.44, 0.02), (0.47, 0.02), (0.48, 0.14), (0.44, 0.14)],
            [(0.7, 0.3), (0.86, 0.3), (0.86, 0.36), (1.06, 0.38), (1.06, 0.44), (0.86, 0.46), (0.86, 0.52), (0.72, 0.5)],
            [(0.3, 0.4), (0.12, 0.42), (0.08, 0.56), (0.2, 0.6), (0.34, 0.54)],
            [(0.32, 0.54), (0.46, 0.54), (0.42, 0.68), (0.3, 0.68)], [(0.58, 0.54), (0.72, 0.54), (0.72, 0.68), (0.6, 0.68)],
            [(0.31, 0.66), (0.41, 0.66), (0.38, 0.93), (0.46, 1.0), (0.18, 1.0), (0.28, 0.93)],
            [(0.61, 0.66), (0.71, 0.66), (0.74, 0.93), (0.84, 1.0), (0.56, 1.0), (0.64, 0.93)]]
        }
    }
}
