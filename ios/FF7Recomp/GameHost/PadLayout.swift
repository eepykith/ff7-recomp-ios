import SwiftUI

/// One part of the on-screen pad. The labels follow the game's own prompts: B (right) is OK,
/// A (bottom) is Back, Y is the menu, X switches (targets, the battle window).
enum PadElement: String, CaseIterable, Identifiable, Codable {
    case dpad, ok, back, menu, swap, l1, r1, select, start
    /// The side tray's round button (SideTrayOpener). It presses nothing in the game and stays when
    /// the pad goes, so it isn't one of `allCases`; it only shares the pad's sizes and layouts.
    case tray

    static let allCases: [PadElement] = [.dpad, .ok, .back, .menu, .swap, .l1, .r1, .select, .start]

    var id: String { rawValue }

    /// The name in Settings and the layout editor.
    var label: String {
        switch self {
        case .dpad: return "D-pad"
        case .ok: return "OK (A)"
        case .back: return "Back (B)"
        case .menu: return "Menu (Y)"
        case .swap: return "Switch (X)"
        case .l1: return "L1"
        case .r1: return "R1"
        case .select: return "Select"
        case .start: return "Start"
        case .tray: return "Side tray"
        }
    }

    /// The letter on the button, and the word under it.
    var face: (title: String, caption: String?) {
        switch self {
        case .ok: return ("A", "OK")
        case .back: return ("B", "Back")
        case .menu: return ("Y", "Menu")
        case .swap: return ("X", "Switch")
        case .l1: return ("L1", nil)
        case .r1: return ("R1", nil)
        case .select: return ("Select", nil)
        case .start: return ("Start", nil)
        case .dpad, .tray: return ("", nil)
        }
    }

    /// The pad bit (none for the d-pad: its direction depends on where the thumb is).
    var bit: UInt16 {
        switch self {
        case .dpad, .tray: return 0
        case .ok: return UInt16(FF7_PAD_B)
        case .back: return UInt16(FF7_PAD_A)
        case .menu: return UInt16(FF7_PAD_Y)
        case .swap: return UInt16(FF7_PAD_X)
        case .l1: return UInt16(FF7_PAD_LEFT_SHOULDER)
        case .r1: return UInt16(FF7_PAD_RIGHT_SHOULDER)
        case .select: return UInt16(FF7_PAD_BACK)
        case .start: return UInt16(FF7_PAD_START)
        }
    }

    /// Round face buttons: a finger can slide from one to another.
    var isFace: Bool { [.ok, .back, .menu, .swap].contains(self) }
    var isRound: Bool { self == .dpad || self == .tray || isFace }
}

/// A pad part where it is drawn and touched.
struct PadItem: Identifiable, Equatable {
    let element: PadElement
    var center: CGPoint
    var size: CGSize
    var id: PadElement { element }
    var frame: CGRect {
        CGRect(x: center.x - size.width / 2, y: center.y - size.height / 2,
               width: size.width, height: size.height)
    }
    var radius: CGFloat { min(size.width, size.height) / 2 }
}

/// A player's change to one part: moved by (dx, dy) points, resized by `scale`.
struct PadAdjust: Codable, Equatable {
    var dx: CGFloat = 0
    var dy: CGFloat = 0
    var scale: CGFloat = 1
    static let none = PadAdjust()
}

/// Settings › Single Screen Mode › Side tray › Open with. A swipe in from the edge works with both.
enum SideTrayOpener: String, CaseIterable, Identifiable {
    /// The small grab handle at the edge.
    case handle
    /// A round button, which the player puts anywhere (PadLayoutEditor).
    case button
    var id: String { rawValue }
    var label: String { self == .handle ? "Handle" : "Round button" }
}

/// Settings > Controls > D-pad style: what the d-pad looks like. It is pressed the same way in
/// each, diagonals too (PadTouchView).
enum DpadStyle: String, CaseIterable, Identifiable {
    case ring, cross, buttons
    static let key = "ff7.dpadStyle"
    var id: String { rawValue }
    var label: String {
        switch self {
        case .ring: return "Ring"
        case .cross: return "Cross"
        case .buttons: return "Four buttons"
        }
    }
}

/// Settings > Controls: which buttons show, and the player's layout. A layout is kept per
/// screen size, so the iPhone Duo's outer screen, open in landscape, and upright each have
/// their own.
enum PadSettings {
    static let shownKey = "ff7.padShown"
    static let layoutKey = "ff7.padLayout"

    /// The stored value: the hidden parts, comma-separated (empty: everything shows).
    static func shown(_ hiddenList: String) -> Set<PadElement> {
        let hidden = Set(hiddenList.split(separator: ",").compactMap { PadElement(rawValue: String($0)) })
        return Set(PadElement.allCases).subtracting(hidden)
    }

    static func hiddenList(_ shown: Set<PadElement>) -> String {
        PadElement.allCases.filter { !shown.contains($0) }.map(\.rawValue).joined(separator: ",")
    }

    typealias Layouts = [String: [PadElement: PadAdjust]]

    static func screenKey(_ size: CGSize) -> String {
        "\(Int(size.width.rounded()))x\(Int(size.height.rounded()))"
    }

    /// The play screen's safe area on each screen size, kept when the game shows, so the layout
    /// editor lays the pad out exactly as play does (the launcher's own insets differ a little).
    static func rememberInsets(_ safe: EdgeInsets, for size: CGSize) {
        let key = "ff7.padInsets." + screenKey(size)
        UserDefaults.standard.set([safe.top, safe.leading, safe.bottom, safe.trailing], forKey: key)
    }

    static func insets(for size: CGSize) -> EdgeInsets? {
        guard let v = UserDefaults.standard.array(forKey: "ff7.padInsets." + screenKey(size)) as? [Double],
              v.count == 4 else { return nil }
        return EdgeInsets(top: v[0], leading: v[1], bottom: v[2], trailing: v[3])
    }

    static func layouts(_ json: String) -> Layouts {
        guard let data = json.data(using: .utf8),
              let raw = try? JSONDecoder().decode([String: [String: PadAdjust]].self, from: data)
        else { return [:] }
        return raw.mapValues { screen in
            Dictionary(uniqueKeysWithValues: screen.compactMap { k, v in
                PadElement(rawValue: k).map { ($0, v) }
            })
        }
    }

    static func json(_ layouts: Layouts) -> String {
        let raw = layouts.mapValues { screen in
            Dictionary(uniqueKeysWithValues: screen.map { ($0.key.rawValue, $0.value) })
        }.filter { !$0.value.isEmpty }
        guard let data = try? JSONEncoder().encode(raw) else { return "" }
        return String(decoding: data, as: UTF8.self)
    }
}

extension PlayLayout {
    /// The pad's parts on this screen: where PlayLayout puts them, then the player's changes,
    /// kept on screen. Only the parts that show (Settings > Buttons shown).
    func padItems(shown: Set<PadElement>, adjust: [PadElement: PadAdjust]) -> [PadItem] {
        guard showsPad else { return [] }
        return defaultPadItems().compactMap { item in
            guard shown.contains(item.element) else { return nil }
            let a = adjust[item.element] ?? .none
            var it = item
            it.size = CGSize(width: item.size.width * a.scale, height: item.size.height * a.scale)
            it.center = CGPoint(x: item.center.x + a.dx, y: item.center.y + a.dy)
            return clamped(it)
        }
    }

    /// Where the game draws its box with a move's name ("Can't escape!") in battle, on a picture drawn
    /// in this rect. Measured: 3.4 to 13 % down; 16.4 to 83.6 % across a 16:9 picture (stretched or
    /// not), 5.1 to 94.9 % across a 4:3 one. With a little room around it.
    func nameBox(in drawn: CGRect) -> CGRect {
        let from: CGFloat = picture.width > picture.height * 1.5 ? 0.164 : 0.051
        return CGRect(x: drawn.minX + drawn.width * from, y: drawn.minY + drawn.height * 0.034,
                      width: drawn.width * (1 - 2 * from), height: drawn.height * 0.096).insetBy(dx: -3, dy: -3)
    }

    /// Side of the round buttons at the top (quit, the guide, Run), and from one to the next.
    var topSide: CGFloat { 36 * scale }
    var topStep: CGFloat { topSide + 10 * scale }

    /// The centres of the guide button and the Run button: left of quit, in a row. One that would
    /// cover `box` (the game's box with a move's name) goes under quit instead, below one another.
    func topButtons(box: CGRect? = nil) -> (guide: CGPoint, run: CGPoint) {
        let quit = CGPoint(x: quitX, y: quitY + topSide / 2)
        var below = quit
        func place(_ n: CGFloat) -> CGPoint {
            let own = CGPoint(x: quit.x - n * topStep, y: quit.y)
            guard let box, topFrame(own).intersects(box) else { return own }
            below.y += topStep
            return below
        }
        if guideBelowQuit { return (CGPoint(x: quit.x, y: quit.y + topStep), place(2)) }
        return (place(1), place(2))
    }

    /// Where the side tray's grab handle (28 x 96, its left at `x`) goes on an edge that is `height`
    /// long: halfway down it, or lower, where it isn't over one of these buttons.
    static func handleFrame(x: CGFloat, height: CGFloat, buttons: [CGRect]) -> CGRect {
        let middle = CGRect(x: x, y: (height - 96) / 2, width: 28, height: 96)
        var r = middle
        for b in buttons.sorted(by: { $0.minY < $1.minY }) where b.intersects(r) { r.origin.y = b.maxY + 4 }
        return r.maxY <= height ? r : middle
    }

    /// The side tray's round button as it comes: at the tray's edge, clear of a camera there, halfway
    /// between the pad's top row and its d-pad or face buttons.
    func trayButtonBase(safe: EdgeInsets, right: Bool) -> PadItem {
        let side = 44 * scale, x = Self.edge + side / 2
        return PadItem(element: .tray,
                       center: CGPoint(x: right ? screen.width - safe.trailing - x : safe.leading + x,
                                       y: (topY + 40 * scale + clusterY - column / 2) / 2),
                       size: CGSize(width: side, height: side))
    }

    /// Where the player has it. A move is kept as measured from the left, so it is mirrored when the
    /// tray goes to the right side. It ends above `above` (the battle tray), and goes to the nearest free
    /// place where it would cover quit, the guide or Run, or one of `buttons`.
    func trayButton(safe: EdgeInsets, right: Bool, adjust: PadAdjust?, above: CGFloat? = nil, box: CGRect? = nil,
                    buttons: [CGRect] = []) -> PadItem {
        let a = adjust ?? .none, limit = above ?? screen.height, gap: CGFloat = 4
        var it = trayButtonBase(safe: safe, right: right)
        it.size = CGSize(width: it.size.width * a.scale, height: it.size.height * a.scale)
        it.center = CGPoint(x: it.center.x + (right ? -a.dx : a.dx), y: it.center.y + a.dy)
        it = clamped(it)
        let r = it.radius
        it.center.y = max(r, min(it.center.y, limit - r))
        let top = topButtons(box: box)
        let taken = [topFrame(CGPoint(x: quitX, y: quitY + topSide / 2)), topFrame(top.guide), topFrame(top.run)] + buttons
        func free(_ p: PadItem) -> Bool { !taken.contains { $0.intersects(p.frame) } }
        guard !free(it) else { return it }
        let c = it.center
        let places = taken.flatMap { b in
            [CGPoint(x: c.x, y: b.minY - gap - r), CGPoint(x: c.x, y: b.maxY + gap + r),
             CGPoint(x: b.minX - gap - r, y: c.y), CGPoint(x: b.maxX + gap + r, y: c.y)]
        }.map { PadItem(element: .tray, center: $0, size: it.size) }
        let area = CGRect(x: 0, y: 0, width: screen.width, height: limit)
        return places.filter { area.contains($0.frame) && free($0) }
            .min { hypot($0.center.x - c.x, $0.center.y - c.y) < hypot($1.center.x - c.x, $1.center.y - c.y) } ?? it
    }

    func topFrame(_ center: CGPoint) -> CGRect {
        CGRect(x: center.x - topSide / 2, y: center.y - topSide / 2, width: topSide, height: topSide)
    }

    /// Start by itself, while the battle tray has the pad's place. Where the player has it, unless
    /// the tray is there (it starts at `above`): then where it comes. In battle it keeps clear of
    /// the game's `box` with a move's name too, and of the buttons that made way for that: then it
    /// takes R1's place, which is free, or goes under the box.
    func startAlone(shown: Set<PadElement>, adjust: [PadElement: PadAdjust], above: CGFloat, box: CGRect? = nil) -> [PadItem] {
        func start(_ a: [PadElement: PadAdjust]) -> PadItem? {
            padItems(shown: shown.intersection([.start]), adjust: a).first
        }
        guard let own = start(adjust), let first = start([:]) else { return [] }
        var places = [own, first]
        var taken: [CGRect] = []
        if let box {
            let top = topButtons(box: box)
            taken = [box, topFrame(top.guide), topFrame(top.run)]
            if let r1 = defaultPadItems().first(where: { $0.element == .r1 }) {
                places += [own, first].map { clamped(PadItem(element: .start, center: r1.center, size: $0.size)) }
            }
            places.append(PadItem(element: .start, center: CGPoint(x: first.center.x, y: box.maxY + 5 + first.size.height / 2),
                                  size: first.size))
        }
        let free = places.first { p in p.frame.maxY <= above && !taken.contains { $0.intersects(p.frame) } }
        return [free ?? (own.frame.maxY <= above ? own : first)]
    }

    static let partyRowHeight: CGFloat = 40

    /// Side by side on a small screen (an iPhone, the Duo's outer one): the black strip right under
    /// the picture, where Minimal battle windows puts the party's status, as over a picture this
    /// small it hides the fighters. The widest part the pad's buttons leave free; nil on a larger
    /// picture, in any other layout, and where there is no room for three.
    func partyRow(safe: EdgeInsets, pad: @autoclosure () -> [PadItem]) -> CGRect? {
        guard panelSide != nil, !tv, picture.height < 280 else { return nil }
        let y = picture.maxY + 2
        guard y + Self.partyRowHeight <= screen.height - safe.bottom else { return nil }
        let strip = CGRect(x: picture.minX, y: y, width: picture.width, height: Self.partyRowHeight)
        var best: (CGFloat, CGFloat) = (0, 0), x = strip.minX
        let taken = pad().map(\.frame).filter { $0.intersects(strip) }.sorted { $0.minX < $1.minX }
        for (from, to) in taken.map({ ($0.minX - 6, $0.maxX + 6) }) + [(strip.maxX, strip.maxX)] {
            if min(from, strip.maxX) - x > best.1 - best.0 { best = (x, min(from, strip.maxX)) }
            x = max(x, to)
        }
        guard best.1 - best.0 >= 195 else { return nil }
        return CGRect(x: best.0, y: y, width: best.1 - best.0, height: Self.partyRowHeight)
    }

    func clamped(_ item: PadItem) -> PadItem {
        var it = item
        let hw = it.size.width / 2, hh = it.size.height / 2
        it.center.x = min(max(it.center.x, hw), max(hw, screen.width - hw))
        it.center.y = min(max(it.center.y, hh), max(hh, screen.height - hh))
        return it
    }

    /// The pad as it comes: a round d-pad in the left column; in the right column a big OK (A)
    /// with Back (B) below to its left, and the smaller Menu (Y) and Switch (X) above them;
    /// L1 / Select and Start / R1 in pairs at the top of the columns. Side by side with the panel
    /// on the right, the face buttons stand in a column at the screen's edge instead; with Swap
    /// sides, OK and Back take the bottom-right corner and the d-pad the panel's lower left.
    func defaultPadItems() -> [PadItem] {
        let s = scale
        let dpad = CGPoint(x: leftX, y: clusterY)
        let face = CGPoint(x: rightX, y: clusterY)
        func at(_ c: CGPoint, _ dx: CGFloat, _ dy: CGFloat) -> CGPoint {
            CGPoint(x: c.x + dx * s, y: c.y + dy * s)
        }
        func circle(_ d: CGFloat) -> CGSize { CGSize(width: d * s, height: d * s) }
        let pill = CGSize(width: 72 * s, height: 40 * s)
        let pairGap = PlayLayout.gap * 2 * s
        let rowY = topY + pill.height / 2
        // TV mode, sideways: two rows at the left
        let stacked = tv && panelSide == .right
        let step = pill.height + pairGap
        func row(_ x: CGFloat, _ n: CGFloat) -> CGPoint {
            CGPoint(x: x, y: rowY + (stacked ? n * step : 0))
        }
        let half = (pairGap + pill.width) / 2
        let corner = CGPoint(x: screen.width, y: screen.height)   // bottom right
        var dpadAt = dpad, dpadSide = PlayLayout.cluster
        var ok = (at(face, 40, 8), CGFloat(70)), back = (at(face, -30, 44), CGFloat(62))
        var menu = (at(face, 30, -58), CGFloat(50)), swap = (at(face, -36, -48), CGFloat(50))
        switch panelSide {
        case .right where tv:
            // TV mode: the face buttons as side by side; the side by side d-pad at the left, level
            // with OK; L1 / R1 and Select / Start at the top (placed below)
            ok.0 = at(corner, -40, -197); back.0 = at(corner, -57, -129)
            menu.0 = at(corner, -31, -264); swap.0 = at(corner, -33, -321)
            dpadAt = CGPoint(x: leftX, y: ok.0.y)
            dpadSide = PlayLayout.cluster * 0.73
        case .right:
            // side by side, panel on the right: the face buttons one above another in the column
            // at the screen's right edge, curving in a little at the bottom for the thumb: Switch
            // and Menu together, then a gap, then OK and Back. A smaller d-pad, low in its corner.
            ok.0 = at(corner, -40, -197); back.0 = at(corner, -57, -129)
            menu.0 = at(corner, -31, -264); swap.0 = at(corner, -33, -321)
            dpadAt = CGPoint(x: leftX, y: screen.height - 76 * s)
            dpadSide = PlayLayout.cluster * 0.73
        case .left:
            // Swap sides: a big OK in the bottom-right corner with Back beside it to the left,
            // Menu and Switch above OK at the edge; the d-pad over the panel's lower left
            ok = (at(corner, -49, -112), 86); back = (at(corner, -115, -59), 62)
            menu = (at(corner, -33, -232), 49); swap = (at(corner, -32, -287), 43)
            dpadAt = CGPoint(x: (panel?.minX ?? 0) + 80 * s, y: screen.height - 167 * s)
            dpadSide = 116
        case nil:
            break
        }
        return [
            PadItem(element: .dpad, center: dpadAt, size: circle(dpadSide)),
            PadItem(element: .ok, center: ok.0, size: circle(ok.1)),
            PadItem(element: .back, center: back.0, size: circle(back.1)),
            PadItem(element: .menu, center: menu.0, size: circle(menu.1)),
            PadItem(element: .swap, center: swap.0, size: circle(swap.1)),
            // TV mode: L1 / R1 on top, Select / Start under them
            PadItem(element: .l1, center: row(rowLeftX - half, 0), size: pill),
            PadItem(element: .select, center: stacked ? row(rowLeftX - half, 1) : row(rowLeftX + half, 0), size: pill),
            PadItem(element: .start, center: stacked ? row(rowRightX + half, 1) : row(rowRightX - half, 0), size: pill),
            PadItem(element: .r1, center: row(rowRightX + half, 0), size: pill),
        ]
    }
}

// MARK: drawing

/// The pad's look: see-through outlines over the game, brighter while pressed.
struct PadItemView: View {
    let item: PadItem
    let held: UInt16
    /// false: sized but not placed (the layout editor places it, with its drag).
    var placed = true
    var dpadStyle = DpadStyle.ring

    private static let line = Color.white.opacity(0.6)
    private static let fill = Color.white.opacity(0.08)
    private static let lit = Color.white.opacity(0.38)

    var body: some View {
        Group {
            switch item.element {
            case .dpad: dpad
            default: button
            }
        }
        .frame(width: item.size.width, height: item.size.height)
        .position(placed ? item.center : CGPoint(x: item.size.width / 2, y: item.size.height / 2))
        .frame(width: placed ? nil : item.size.width, height: placed ? nil : item.size.height)
        .accessibilityLabel(item.element.label)
    }

    private var pressed: Bool { (held & item.element.bit) != 0 }

    private var button: some View {
        let h = item.size.height
        let shape = RoundedRectangle(cornerRadius: item.element.isRound ? h / 2 : h * 0.3, style: .continuous)
        let face = item.element.face
        return ZStack {
            shape.fill(pressed ? Self.lit : Self.fill)
            shape.strokeBorder(Self.line, lineWidth: 1.5)
            VStack(spacing: -2) {
                Text(face.title)
                    .font(.system(size: item.element.isRound ? h * 0.36 : h * 0.42, weight: .semibold))
                if let caption = face.caption, h >= 38 {
                    Text(caption).font(.system(size: max(9, h * 0.2), weight: .medium))
                }
            }
            .minimumScaleFactor(0.5)
            .lineLimit(1)
            .padding(.horizontal, 4)
            .foregroundStyle(.white.opacity(0.92))
        }
    }

    private var dpad: some View {
        let d = item.size.width
        let up = UInt16(FF7_PAD_DPAD_UP), down = UInt16(FF7_PAD_DPAD_DOWN)
        let left = UInt16(FF7_PAD_DPAD_LEFT), right = UInt16(FF7_PAD_DPAD_RIGHT)
        let arrows: [(Angle, UInt16)] = [(.degrees(0), up), (.degrees(90), right),
                                         (.degrees(180), down), (.degrees(270), left)]
        // the arrows smaller, and in the middle of their arm or button, off the ring
        let ring = dpadStyle == .ring
        let arrow = ring ? CGSize(width: d * 0.2, height: d * 0.16) : CGSize(width: d * 0.155, height: d * 0.125)
        return ZStack {
            switch dpadStyle {
            case .ring:
                Circle().fill(Self.fill)
                Circle().strokeBorder(Self.line, lineWidth: 1.5)
            case .cross:
                CrossShape().fill(Self.fill)
                ZStack {
                    ForEach(arrows, id: \.1) { angle, bit in
                        if (held & bit) != 0 {
                            Rectangle().fill(Self.lit)
                                .frame(width: d * CrossShape.arm, height: d * (1 - CrossShape.arm) / 2)
                                .offset(y: -d * (1 + CrossShape.arm) / 4)
                                .rotationEffect(angle)
                        }
                    }
                }
                .frame(width: d, height: d)
                .clipShape(CrossShape())
                CrossShape().stroke(Self.line, lineWidth: 1.5)
                Circle().stroke(Self.line, lineWidth: 1.5).frame(width: d * 0.17, height: d * 0.17)
            case .buttons:
                ForEach(arrows, id: \.1) { angle, bit in
                    let shape = RoundedRectangle(cornerRadius: d * 0.06, style: .continuous)
                    ZStack {
                        shape.fill((held & bit) != 0 ? Self.lit : Self.fill)
                        shape.strokeBorder(Self.line, lineWidth: 1.5)
                    }
                    .frame(width: d * 0.32, height: d * 0.32)
                    .offset(y: -d * 0.33)
                    .rotationEffect(angle)
                }
            }
            ForEach(arrows, id: \.1) { angle, bit in
                Triangle()
                    .fill(.white.opacity((held & bit) != 0 ? 0.95 : 0.6))
                    .frame(width: arrow.width, height: arrow.height)
                    .offset(y: -d * (ring ? 0.3 : 0.33))
                    .rotationEffect(angle)
                    .shadow(color: .white.opacity((held & bit) != 0 ? 0.6 : 0), radius: 6)
            }
        }
    }
}

/// The d-pad as a cross: one outline, just inside its frame.
private struct CrossShape: Shape {
    /// An arm's width, of the whole.
    static let arm: CGFloat = 0.34

    func path(in rect: CGRect) -> Path {
        let r = rect.insetBy(dx: 0.75, dy: 0.75), across = r.width * (1 - Self.arm) / 2
        let corner = CGSize(width: r.width * 0.07, height: r.width * 0.07)
        return Path(roundedRect: r.insetBy(dx: across, dy: 0), cornerSize: corner, style: .continuous)
            .union(Path(roundedRect: r.insetBy(dx: 0, dy: across), cornerSize: corner, style: .continuous))
    }
}

private struct Triangle: Shape {
    func path(in r: CGRect) -> Path {
        Path { p in
            p.move(to: CGPoint(x: r.midX, y: r.minY))
            p.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
            p.addLine(to: CGPoint(x: r.minX, y: r.maxY))
            p.closeSubpath()
        }
    }
}
