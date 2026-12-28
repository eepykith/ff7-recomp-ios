import SwiftUI
import UIKit

/// Panel style Remastered: FF7's menu as it would be drawn for today's screens. The windows are the
/// game's, four colours blended from the corners (the player's own, from its Config menu) in a metal
/// frame; the labels are its light blue ones, the cursor its white glove. Portraits, gauges and light
/// are new. This file has the pieces everything is made of; RemasterPanel.swift the panel's and the
/// trays' own.
enum Remaster {
    /// The game's own window colours, as a new game has them: upper left, upper right, lower left, lower right.
    static let gameColors: [UInt32] = [0x0058B0, 0x000050, 0x000080, 0x000020]
    static let foeColors: [UInt32] = [0x86203A, 0x3E0C22, 0x4C0E24, 0x16040C]
    static let limitColors: [UInt32] = [0x8A2C92, 0x43126A, 0x5C1660, 0x1A0626]
    static let turnColors: [UInt32] = [0x0C7A5E, 0x07304E, 0x07483F, 0x041C26]

    static let ink = rgb(0x060A18)          // behind the windows, and on light pieces
    static let label = rgb(0x7FE6F2)        // HP, MP, LV: the game's light blue
    static let soft = rgb(0xBAC6EA)
    static let gold = rgb(0xFFD768), goldDeep = rgb(0xE39A2D)
    static let turn = rgb(0x6BF5B8)
    static let alarm = rgb(0xFF7266)
    static let limit = rgb(0xFF9AD4)
    static let steel = rgb(0x8FA2CF)

    static let hp = [rgb(0x27C07A), rgb(0x9CF7C0)], hpHalf = [rgb(0xE08A1E), rgb(0xFFE08A)], hpLow = [rgb(0xD22B33), rgb(0xFF8F7A)]
    static let mp = [rgb(0x2C6BFF), rgb(0x86D3FF)]
    static let limitBar = [rgb(0xC92C93), rgb(0xFFA6DC)]
    static let atb = [rgb(0xE8962A), rgb(0xFFE79A)]
    static let foe = [rgb(0xC4213A), rgb(0xFF8A70)]

    static let corner: CGFloat = 11, cell: CGFloat = 8

    static func rgb(_ hex: UInt32) -> Color { Refined.rgb(hex) }

    /// Between two colours, `t` of the way to the second.
    static func mix(_ a: UInt32, _ b: UInt32, _ t: Double) -> Color {
        func part(_ s: UInt32) -> Double { Double(a >> s & 0xFF) * (1 - t) + Double(b >> s & 0xFF) * t }
        return Color(red: part(16) / 255, green: part(8) / 255, blue: part(0) / 255)
    }

    static func hpBar(_ f: Double) -> [Color] { f <= 0.2 ? hpLow : f <= 0.5 ? hpHalf : hp }

    /// Each character's light, by the game's character number (Cloud, Barret, Tifa, Aerith, Red XIII,
    /// Yuffie, Cait Sith, Vincent, Cid).
    static func lightHex(_ id: Int) -> UInt32 {
        let all: [UInt32] = [0x5FB4FF, 0xF09A55, 0xFF5F7C, 0xFF9CCB, 0xFF8447, 0x9BE86F, 0xF6E3A4, 0xF0405A, 0x74D2F2, 0x5FB4FF, 0xC9D2E8]
        return all.indices.contains(id) ? all[id] : 0xA9BBEE
    }
    static func light(_ id: Int) -> Color { rgb(lightHex(id)) }

    /// A battle command's light and symbol, by the game's command number.
    static func command(_ id: Int) -> (accent: UInt32, symbol: String) {
        switch id {
        case 1, 0x18, 0x19, 0x1A, 0x1B: return (0x5B86FF, "figure.fencing")
        case 2, 0x15: return (0x34CF86, "sparkles")
        case 3, 0x16: return (0xA47CFF, "flame.fill")
        case 4, 0x17: return (0xF2A63A, "cross.vial.fill")
        case 5, 0x11: return (0x42C5D4, "hand.raised.fill")
        case 6: return (0x66ADFF, "magnifyingglass")
        case 7: return (0xE9C15A, "centsign.circle.fill")                       // Coin
        case 8: return (0xE07C5A, "paperplane.fill")                            // Throw
        case 9: return (0xC58CF2, "arrow.triangle.2.circlepath")                // Morph
        case 0xA: return (0xF0605E, "target")                                   // Deathblow
        case 0xB: return (0xD58BE8, "brain.head.profile")                       // Manipulate
        case 0xC: return (0x9AB0E6, "person.2.fill")                            // Mime
        case 0xD: return (0x35C3F2, "eye.fill")
        case 0x12: return (0x93A6DE, "arrow.left.arrow.right")                  // Change
        case 0x13: return (0xFF6E80, "shield.fill")                             // Defend
        case 0x14: return (0xFF6FC8, "bolt.fill")
        default: return (0x9AA8D8, "circle.fill")
        }
    }

    /// The game's elements in the order of its bits, as symbols; the core names them in English.
    static let elements: [(name: String, symbol: String, color: UInt32)] = [
        ("Fire", "flame.fill", 0xFF7F52), ("Ice", "snowflake", 0x9BE2FF), ("Lightning", "bolt.fill", 0xFFD84F),
        ("Earth", "mountain.2.fill", 0xD9A766), ("Poison", "allergens.fill", 0xB6E35C), ("Gravity", "hurricane", 0xC09BFF),
        ("Water", "drop.fill", 0x6FB0FF), ("Wind", "wind", 0xA8F3DA), ("Holy", "sun.max.fill", 0xFFF1BE),
        ("Restorative", "heart.fill", 0x8AF5B6), ("Cut", "scissors", 0xD5DCF2), ("Hit", "hammer.fill", 0xD5DCF2),
        ("Punch", "figure.boxing", 0xD5DCF2), ("Shoot", "scope", 0xD5DCF2), ("Shout", "speaker.wave.2.fill", 0xD5DCF2), ("Hidden", "questionmark", 0xD5DCF2)]
    static func element(_ mask: Int) -> (name: String, symbol: String, color: UInt32)? {
        elements.indices.first { mask & (1 << $0) != 0 }.map { elements[$0] }
    }
    static func element(named n: String) -> (name: String, symbol: String, color: UInt32)? { elements.first { $0.name == n } }
}

private struct WindowColorsKey: EnvironmentKey { static let defaultValue = Remaster.gameColors }

extension EnvironmentValues {
    /// The game's window colours (Remaster.gameColors' order).
    var windowColors: [UInt32] {
        get { self[WindowColorsKey.self] }
        set { self[WindowColorsKey.self] = newValue }
    }
}

extension Font {
    /// Figures: narrow and even, so four digits fit where three did.
    static func figure(_ size: CGFloat, _ weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight).width(.condensed).monospacedDigit()
    }
    /// The small capitals before them (HP, MP, LV).
    static func tag(_ size: CGFloat) -> Font { .system(size: size, weight: .heavy).width(.condensed) }
}

// ---- windows -----------------------------------------------------------------------------------

/// Four colours blended from the corners, as the game's own windows.
@MainActor enum WindowPaint {
    private struct Key: Hashable { let colors: [UInt32], level: Int }
    private static var made: [Key: UIImage] = [:]

    /// `level`: how bright, in percent. A light colour is brought down until white reads on it (7:1).
    static func image(_ colors: [UInt32], level: Int) -> UIImage {
        let key = Key(colors: colors, level: level)
        if let img = made[key] { return img }
        if made.count > 40 { made = [:] }
        let c = colors.map { corner($0, Double(level) / 100) }
        let n = 48
        var px = [UInt8](repeating: 255, count: n * n * 4)
        for y in 0..<n { for x in 0..<n {
            let u = Double(x) / Double(n - 1), v = Double(y) / Double(n - 1)
            for k in 0..<3 {
                let top = c[0][k] * (1 - u) + c[1][k] * u, low = c[2][k] * (1 - u) + c[3][k] * u
                px[(y * n + x) * 4 + k] = UInt8(max(0, min(255, (top * (1 - v) + low * v).rounded())))
            }
        } }
        let ctx = CGContext(data: &px, width: n, height: n, bitsPerComponent: 8, bytesPerRow: n * 4,
                            space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)
        let img = ctx?.makeImage().map { UIImage(cgImage: $0) } ?? UIImage()
        made[key] = img
        return img
    }

    private static func corner(_ hex: UInt32, _ level: Double) -> [Double] {
        var c = [16, 8, 0].map { Double(hex >> UInt32($0) & 0xFF) * level }
        func light() -> Double {
            zip(c, [0.2126, 0.7152, 0.0722]).map { v, w in
                let s = v / 255
                return w * (s <= 0.04045 ? s / 12.92 : pow((s + 0.055) / 1.055, 2.4))
            }.reduce(0, +)
        }
        while light() > 0.1 { c = c.map { $0 * 0.94 } }
        return c
    }
}

/// The frame of the game's windows: a metal edge lit from the upper left, dark on both sides.
struct WindowFrame: View {
    var corner = Remaster.corner
    var width: CGFloat = 1.6
    /// Another metal: gold for the cursor and what is ready, red for a command that waits.
    var colors: [Color] = WindowFrame.metal

    static let metal = [Color(white: 0.98), Remaster.rgb(0xAFBEE2), Remaster.rgb(0x61739F), Remaster.rgb(0x8C9DC6), Remaster.rgb(0xDDE5F8)]
    static let steel = [Remaster.rgb(0x8093C4), Remaster.rgb(0x46557F), Remaster.rgb(0x2E3A5E), Remaster.rgb(0x4A5A86)]
    static let gold = [Remaster.rgb(0xFFF3C8), Remaster.gold, Remaster.goldDeep, Remaster.gold, Remaster.rgb(0xFFF3C8)]
    static let red = [Remaster.rgb(0xFFC4B8), Remaster.alarm, Remaster.rgb(0xA8262E), Remaster.alarm]
    static let green = [Remaster.rgb(0xDFFFF0), Remaster.turn, Remaster.rgb(0x1C8A68), Remaster.rgb(0x4FD8A4)]

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: corner, style: .continuous)
        ZStack {
            shape.strokeBorder(Color.black.opacity(0.6), lineWidth: 0.75)
            shape.inset(by: 0.75).strokeBorder(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: width)
            shape.inset(by: 0.75 + width).strokeBorder(Color.black.opacity(0.4), lineWidth: 0.75)
        }
        .allowsHitTesting(false)
    }
}

/// A window's or a group's ground, or a key's on one (FF7Window's kinds).
struct RemasterGround: View {
    var kind = FF7Window.Kind.window
    var colors: [UInt32]?
    var highlight: Color?
    var corner: CGFloat?
    var frame: [Color]?
    /// Without its frame, for a card that draws a portrait between the two.
    var framed = true
    @Environment(\.windowColors) private var windowColors

    var body: some View {
        let r = corner ?? (kind == .cell ? Remaster.cell : Remaster.corner)
        let shape = RoundedRectangle(cornerRadius: r, style: .continuous)
        ZStack {
            switch kind {
            case .window, .group:
                Image(uiImage: WindowPaint.image(colors ?? windowColors, level: kind == .group ? 42 : 88))
                    .resizable().interpolation(.medium)
                    .clipShape(shape)
                // light caught by the glass, along the top
                shape.fill(LinearGradient(stops: [.init(color: .white.opacity(kind == .group ? 0.05 : 0.13), location: 0), .init(color: .white.opacity(0.02), location: 0.32), .init(color: .clear, location: 0.33)],
                                          startPoint: .topLeading, endPoint: .bottomTrailing))
                if framed { WindowFrame(corner: r, width: kind == .group ? 1 : 1.6, colors: frame ?? (kind == .group ? WindowFrame.steel : WindowFrame.metal)) }
            case .cell:
                if let colors {
                    Image(uiImage: WindowPaint.image(colors, level: 100)).resizable().interpolation(.medium).clipShape(shape)
                } else {
                    shape.fill(LinearGradient(colors: [.white.opacity(0.15), .white.opacity(0.05)], startPoint: .top, endPoint: .bottom))
                }
                shape.strokeBorder(LinearGradient(colors: frame ?? [.white.opacity(0.34), .white.opacity(0.08)], startPoint: .top, endPoint: .bottom), lineWidth: frame == nil ? 0.75 : 1.5)
            }
            if let highlight { shape.fill(highlight) }
        }
    }
}

/// A window whose contents may scroll: they go under its frame, and fade a little at its edges.
struct RemasterWindow: ViewModifier {
    var kind = FF7Window.Kind.window
    var colors: [UInt32]?
    var highlight: Color?
    func body(content: Content) -> some View {
        content
            .clipShape(RoundedRectangle(cornerRadius: Remaster.corner, style: .continuous))
            .background { RemasterGround(kind: kind, colors: colors, highlight: highlight, framed: false) }
            .overlay { WindowFrame(width: kind == .group ? 1 : 1.6, colors: kind == .group ? WindowFrame.steel : WindowFrame.metal) }
    }
}

private struct ScrollFade: ViewModifier {
    let edge: CGFloat
    @Environment(\.remastered) private var remastered
    func body(content: Content) -> some View {
        if remastered {
            content.mask {
                VStack(spacing: 0) {
                    LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom).frame(height: edge)
                    Rectangle()
                    LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom).frame(height: edge)
                }
            }
        } else {
            content
        }
    }
}

extension View {
    /// Remastered: what scrolls fades out at the top and the bottom. Nothing in the other styles.
    func scrollFade(_ edge: CGFloat = 8) -> some View { modifier(ScrollFade(edge: edge)) }
}

// ---- shapes ------------------------------------------------------------------------------------

/// A box whose sides lean: `lean` is how far the top is to the right of the bottom.
struct Leaning: Shape {
    var lean: CGFloat
    /// The left side stands straight.
    var straightLeft = false
    func path(in r: CGRect) -> Path {
        let s = min(lean, r.width)
        var p = Path()
        p.move(to: CGPoint(x: r.minX + (straightLeft ? 0 : s), y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX - s, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX, y: r.maxY))
        p.closeSubpath()
        return p
    }
}

/// Its right side alone, to draw light along.
struct LeaningEdge: Shape {
    var lean: CGFloat
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: r.maxX, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX - lean, y: r.maxY))
        return p
    }
}

/// A gauge: leaning, glossy, on a dark track. What was just lost stays white for a moment and then
/// drains away (`trail`).
struct RemasterGauge: View {
    let fraction: Double
    var colors = Remaster.hp
    var height: CGFloat = 5
    var trail = false
    /// Full: light runs through all the colours (a Limit).
    var prism = false
    var track = Color.black.opacity(0.5)
    /// An ATB, whose length is new twenty times a second (LiveFill).
    var live = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { g in
            let f = max(0, min(1, fraction)), lean = height * 0.7
            let full = f <= 0 ? 0 : max(lean + 1.5, g.size.width * f)
            let shape = Leaning(lean: lean)
            ZStack(alignment: .leading) {
                shape.fill(track)
                if trail {
                    shape.fill(Color.white.opacity(0.85)).frame(width: full)
                        .animation(reduceMotion ? nil : .easeOut(duration: 0.55).delay(0.4), value: full)
                }
                if live {
                    LiveFill(fraction: f, colors: colors, lean: lean, gloss: height >= 4, glides: !reduceMotion)
                } else if prism && f >= 1 {
                    PrismLight().clipShape(shape)
                } else {
                    shape.fill(LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing)).frame(width: full)
                        .animation(reduceMotion ? nil : .linear(duration: 0.25), value: full)
                }
                // a gloss on its upper half
                if height >= 4 && !live {
                    shape.fill(LinearGradient(stops: [.init(color: .white.opacity(0.42), location: 0), .init(color: .white.opacity(0.05), location: 0.5), .init(color: .clear, location: 0.51)],
                                              startPoint: .top, endPoint: .bottom)).frame(width: full)
                }
                shape.stroke(Color.white.opacity(0.22), lineWidth: 0.5)
            }
        }
        .frame(height: height)
    }
}

/// A gauge's colour where its length changes all the time. It glides from one length to the next, and
/// the system moves it: as an animation of SwiftUI's, which never came to an end, the whole panel was
/// gone through for each frame.
private struct LiveFill: UIViewRepresentable {
    let fraction: Double
    let colors: [Color]
    let lean: CGFloat
    /// On its upper half.
    let gloss: Bool
    let glides: Bool

    func makeUIView(context: Context) -> Bar { Bar() }
    func updateUIView(_ v: Bar, context: Context) {
        v.fill.colors = colors.map { UIColor($0).cgColor }
        v.gloss.isHidden = !gloss
        v.lean = lean; v.glides = glides; v.fraction = fraction
    }

    final class Bar: UIView {
        let fill = CAGradientLayer(), gloss = CAGradientLayer()
        var lean: CGFloat = 0, glides = true
        var fraction = 0.0 { didSet { if fraction != oldValue { place(glides && window != nil) } } }
        override init(frame: CGRect) {
            super.init(frame: frame)
            isUserInteractionEnabled = false
            fill.startPoint = CGPoint(x: 0, y: 0.5); fill.endPoint = CGPoint(x: 1, y: 0.5)
            fill.anchorPoint = CGPoint(x: 0, y: 0.5)
            fill.allowsEdgeAntialiasing = true
            // as long as the whole gauge, and the fill shows its part of it
            gloss.colors = [0.42, 0.05, 0].map { UIColor(white: 1, alpha: $0).cgColor }
            gloss.locations = [0, 0.5, 0.51]
            fill.masksToBounds = true
            fill.addSublayer(gloss)
            layer.addSublayer(fill)
        }
        required init?(coder: NSCoder) { fatalError() }
        override func layoutSubviews() { super.layoutSubviews(); place(false) }

        /// The shape is Leaning's: a box, leaning.
        private func place(_ glide: Bool) {
            let h = bounds.height, full = fraction <= 0 ? 0 : max(lean + 1.5, bounds.width * fraction)
            guard h > 0 else { return }
            CATransaction.begin()
            CATransaction.setDisableActions(!glide)
            CATransaction.setAnimationDuration(0.1)
            CATransaction.setAnimationTimingFunction(CAMediaTimingFunction(name: .linear))
            fill.setAffineTransform(CGAffineTransform(a: 1, b: 0, c: -lean / h, d: 1, tx: 0, ty: 0))
            fill.position = CGPoint(x: lean / 2, y: h / 2)
            fill.bounds = CGRect(x: 0, y: 0, width: max(0, full - lean), height: h)
            CATransaction.setDisableActions(true)
            gloss.frame = CGRect(x: 0, y: 0, width: bounds.width, height: h)
            CATransaction.commit()
        }
    }
}

// ---- light that moves ----------------------------------------------------------------------------

/// Whether light may move: its switch, and not with Reduce Motion or in Low Power Mode.
@MainActor @propertyWrapper struct PanelMotion: DynamicProperty {
    @AppStorage(PanelLook.motionKey) private var on = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ObservedObject private var power = LowPower.shared
    var wrappedValue: Bool { on && !reduceMotion && !power.on }
}

@MainActor private final class LowPower: ObservableObject {
    static let shared = LowPower()
    @Published var on = ProcessInfo.processInfo.isLowPowerModeEnabled
    private init() {
        NotificationCenter.default.addObserver(forName: .NSProcessInfoPowerStateDidChange, object: nil, queue: .main) { _ in
            MainActor.assumeIsolated { LowPower.shared.on = ProcessInfo.processInfo.isLowPowerModeEnabled }
        }
    }
}

extension CAFrameRateRange {
    /// Enough for light and a hand, whatever the game runs at.
    static let panel = CAFrameRateRange(minimum: 20, maximum: 40, preferred: 30)
}

/// A layer the system moves by itself, so that nothing of ours runs for each frame. The animations
/// aren't removed "on completion", which is also when the app goes to the background.
private final class LightView: UIView {
    let light = CAGradientLayer()
    var run: ((LightView) -> Void)?
    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        clipsToBounds = true
        layer.addSublayer(light)
    }
    required init?(coder: NSCoder) { fatalError() }
    override func layoutSubviews() { super.layoutSubviews(); run?(self) }
    override func didMoveToWindow() { super.didMoveToWindow(); if window != nil { run?(self) } }       // off screen the animations end
}

/// The colours of a full Limit, running through.
struct PrismLight: View {
    var opacity = 1.0
    @PanelMotion private var moves
    var body: some View { Layer(moves: moves).opacity(opacity).allowsHitTesting(false).accessibilityHidden(true) }

    private struct Layer: UIViewRepresentable {
        let moves: Bool
        func makeUIView(context: Context) -> LightView { LightView() }
        func updateUIView(_ v: LightView, context: Context) {
            let moves = moves
            v.run = { v in
                // twice round the hues over twice the width: moved by one width it is where it began
                CATransaction.begin(); CATransaction.setDisableActions(true)
                v.light.colors = (0...12).map { UIColor(hue: CGFloat($0 % 6) / 6, saturation: 0.55, brightness: 1, alpha: 1).cgColor }
                v.light.startPoint = CGPoint(x: 0, y: 0.5); v.light.endPoint = CGPoint(x: 1, y: 0.5)
                v.light.frame = CGRect(x: -v.bounds.width, y: 0, width: v.bounds.width * 2, height: v.bounds.height)
                CATransaction.commit()
                v.light.removeAllAnimations()
                guard moves, v.window != nil, v.bounds.width > 0 else { return }
                let a = CABasicAnimation(keyPath: "transform.translation.x")
                a.fromValue = 0; a.toValue = v.bounds.width; a.duration = 1.8; a.repeatCount = .infinity; a.isRemovedOnCompletion = false
                a.preferredFrameRateRange = .panel
                v.light.add(a, forKey: "run")
            }
            v.setNeedsLayout()
        }
    }
}

/// A band of light that crosses a window now and then: whose turn it is.
struct SheenLight: View {
    var every = 3.4
    var strength = 0.16
    @PanelMotion private var moves
    var body: some View { if moves { Layer(every: every, strength: strength).allowsHitTesting(false).accessibilityHidden(true) } }

    private struct Layer: UIViewRepresentable {
        let every: Double, strength: Double
        func makeUIView(context: Context) -> LightView { LightView() }
        func updateUIView(_ v: LightView, context: Context) {
            let every = every, strength = strength
            v.run = { v in
                // the band leans as the gauges do: leaning the layer and not its gradient, which would
                // be cut off at the layer's sides
                let h = v.bounds.height, w = max(50, h * 1.2), out = w / 2 + h * 0.18
                CATransaction.begin(); CATransaction.setDisableActions(true)
                v.light.colors = [0, strength * 0.35, strength, strength * 0.35, 0].map { UIColor(white: 1, alpha: $0).cgColor }
                v.light.startPoint = CGPoint(x: 0, y: 0.5); v.light.endPoint = CGPoint(x: 1, y: 0.5)
                v.light.bounds = CGRect(x: 0, y: 0, width: w, height: h)
                v.light.position = CGPoint(x: -out, y: h / 2)
                v.light.setAffineTransform(CGAffineTransform(a: 1, b: 0, c: -0.36, d: 1, tx: 0, ty: 0))
                CATransaction.commit()
                v.light.removeAllAnimations()
                guard v.window != nil, v.bounds.width > 0 else { return }
                let a = CAKeyframeAnimation(keyPath: "position.x")
                a.values = [-out, v.bounds.width + out, v.bounds.width + out]
                a.keyTimes = [0, 0.38, 1]; a.duration = every; a.repeatCount = .infinity; a.isRemovedOnCompletion = false
                a.timingFunctions = [CAMediaTimingFunction(name: .easeInEaseOut), CAMediaTimingFunction(name: .linear)]
                a.preferredFrameRateRange = .panel
                v.light.add(a, forKey: "run")
            }
            v.setNeedsLayout()
        }
    }
}

// ---- the cursor ----------------------------------------------------------------------------------

/// The game's cursor, a white glove pointing right, drawn anew.
enum Glove {
    static let box = CGSize(width: 46, height: 24)

    private static func outline() -> UIBezierPath {
        let p = UIBezierPath()
        func at(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x + 1, y: y + 1) }
        p.move(to: at(12, 3.4))
        p.addCurve(to: at(25, 2.4), controlPoint1: at(15.5, 0), controlPoint2: at(21, -0.4))
        p.addLine(to: at(39.6, 3.1))
        p.addCurve(to: at(39.6, 9.1), controlPoint1: at(44.6, 3.4), controlPoint2: at(44.6, 9))
        p.addLine(to: at(30.4, 9.5))
        p.addCurve(to: at(29.2, 14.2), controlPoint1: at(33, 10.8), controlPoint2: at(32.4, 14.1))
        p.addCurve(to: at(25.9, 18), controlPoint1: at(30.9, 16.2), controlPoint2: at(28.9, 18.6))
        p.addCurve(to: at(21, 20.7), controlPoint1: at(26.4, 20.6), controlPoint2: at(23.4, 21.8))
        p.addCurve(to: at(11.6, 19), controlPoint1: at(17, 22.6), controlPoint2: at(13.2, 21.4))
        p.addCurve(to: at(1.2, 16), controlPoint1: at(8.2, 21.9), controlPoint2: at(1.8, 20.6))
        p.addCurve(to: at(2.8, 4.8), controlPoint1: at(-0.6, 12.2), controlPoint2: at(-0.2, 7.2))
        p.addCurve(to: at(12, 3.4), controlPoint1: at(5.4, 1.4), controlPoint2: at(9.8, 1.2))
        p.close()
        return p
    }

    private static func folds() -> UIBezierPath {
        let p = UIBezierPath()
        func at(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x + 1, y: y + 1) }
        p.move(to: at(12, 3.4)); p.addCurve(to: at(11.6, 19), controlPoint1: at(9, 8), controlPoint2: at(9, 14.4))
        p.move(to: at(30.4, 9.5)); p.addCurve(to: at(22.6, 11.6), controlPoint1: at(27.4, 9), controlPoint2: at(23.8, 9.6))
        p.move(to: at(29.2, 14.2)); p.addCurve(to: at(22.4, 14.6), controlPoint1: at(26.6, 14.6), controlPoint2: at(24, 14))
        p.move(to: at(25.9, 18)); p.addCurve(to: at(21, 17.4), controlPoint1: at(23.8, 18.2), controlPoint2: at(22, 17.8))
        p.move(to: at(16.4, 8)); p.addCurve(to: at(20.8, 12), controlPoint1: at(19, 8), controlPoint2: at(20.8, 9.6))
        return p
    }

    @MainActor static let image: UIImage = {
        let f = UIGraphicsImageRendererFormat(); f.scale = 4; f.opaque = false
        return UIGraphicsImageRenderer(size: box, format: f).image { r in
            let c = r.cgContext, p = outline()
            c.saveGState(); p.addClip()
            let g = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB), colors: [UIColor.white.cgColor, UIColor(white: 1, alpha: 1).cgColor, UIColor(red: 0.66, green: 0.72, blue: 0.87, alpha: 1).cgColor] as CFArray, locations: [0, 0.4, 1])!
            c.drawLinearGradient(g, start: CGPoint(x: 0, y: 1), end: CGPoint(x: 0, y: 22), options: [.drawsAfterEndLocation])
            c.restoreGState()
            UIColor(red: 0.45, green: 0.52, blue: 0.71, alpha: 1).setStroke()
            let d = folds(); d.lineWidth = 1.1; d.lineCapStyle = .round; d.stroke()
            UIColor(red: 0.05, green: 0.08, blue: 0.2, alpha: 1).setStroke()
            p.lineWidth = 1.7; p.lineJoinStyle = .round; p.stroke()
        }
    }()
}

/// The glove, moving to and fro as the game's does.
struct GloveCursor: View {
    var width: CGFloat = 27
    @PanelMotion private var moves
    var body: some View {
        Layer(moves: moves).frame(width: width, height: width * Glove.box.height / Glove.box.width).allowsHitTesting(false).accessibilityHidden(true)
    }

    private struct Layer: UIViewRepresentable {
        let moves: Bool
        final class Hand: UIView {
            let hand = UIImageView(image: Glove.image)
            var moves = false { didSet { run() } }
            override init(frame: CGRect) {
                super.init(frame: frame)
                isUserInteractionEnabled = false
                hand.layer.shadowOpacity = 0.55; hand.layer.shadowRadius = 1.5; hand.layer.shadowOffset = CGSize(width: 0, height: 1.5)
                addSubview(hand)
            }
            required init?(coder: NSCoder) { fatalError() }
            override func layoutSubviews() { super.layoutSubviews(); hand.frame = bounds }
            override func didMoveToWindow() { super.didMoveToWindow(); run() }
            private func run() {
                hand.layer.removeAllAnimations()
                guard moves, window != nil else { return }
                let a = CABasicAnimation(keyPath: "transform.translation.x")
                a.fromValue = -2; a.toValue = 1.5; a.duration = 0.42; a.autoreverses = true; a.repeatCount = .infinity; a.isRemovedOnCompletion = false
                a.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
                a.preferredFrameRateRange = .panel
                hand.layer.add(a, forKey: "run")
            }
        }
        func makeUIView(context: Context) -> Hand { Hand() }
        func updateUIView(_ v: Hand, context: Context) { if v.moves != moves { v.moves = moves } }
    }
}

/// What the cursor is on: a gold frame with light around it, and the glove at its left.
struct RemasterCursor: View {
    var corner = Remaster.cell
    let hand: Bool
    var body: some View {
        ZStack(alignment: .leading) {
            let shape = RoundedRectangle(cornerRadius: corner + 1.5, style: .continuous)
            Glow(shape: shape, color: Remaster.gold).padding(-1)
            shape.strokeBorder(LinearGradient(colors: WindowFrame.gold, startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 2.25).padding(-1.5)
            if hand { GloveCursor(width: 25).offset(x: -17.5) }
        }
        .allowsHitTesting(false)
    }
}

/// The game's yellow mark over whoever acts.
struct TurnMark: View {
    var size: CGFloat = 11
    var body: some View {
        StoryMarkerShape().fill(LinearGradient(colors: [Remaster.rgb(0xFFF6B0), Remaster.rgb(0xF2B92E)], startPoint: .top, endPoint: .bottom))
            .overlay(StoryMarkerShape().stroke(Remaster.rgb(0x6A4A08), lineWidth: 0.75))
            .frame(width: size, height: size * 0.72)
            .accessibilityHidden(true)
    }
}

/// A window's contents as it opens: they come up in a moment, from just below. Taps work throughout.
private struct WindowOpens: ViewModifier {
    @Environment(\.remastered) private var remastered
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var open = false
    func body(content: Content) -> some View {
        let shown = open || !remastered || reduceMotion
        content
            .opacity(shown ? 1 : 0)
            .offset(y: shown ? 0 : 7)
            .onAppear { withAnimation(.easeOut(duration: 0.18)) { open = true } }
    }
}

private struct WindowOpensAgain: ViewModifier {
    let id: AnyHashable
    @Environment(\.remastered) private var remastered
    func body(content: Content) -> some View { content.modifier(WindowOpens()).id(remastered ? id : AnyHashable(0)) }
}

extension View {
    /// Remastered: comes up as a window opens; again when `id` changes. Nothing in the other styles.
    func windowOpens(_ id: some Hashable) -> some View { modifier(WindowOpensAgain(id: AnyHashable(id))) }
}

// ---- figures -------------------------------------------------------------------------------------

/// HP or MP in Remastered: the game's light blue label, the figure large, its most small.
struct RemasterAmount: View {
    var label = ""
    let cur: Int, most: Int
    var size: CGFloat = 16
    var showsMost = true
    var color = Color.white
    @AppStorage(PanelLook.rollingKey) private var rolling = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let small = max(8.5, size * 0.66)
        let name = Text(label.isEmpty ? "" : label + " ").font(.tag(small)).foregroundStyle(Remaster.label)
        let now = Text(verbatim: "\(cur)").font(.figure(size)).foregroundStyle(CompanionPanel.levelColor(cur, most, color))
        let top = Text(verbatim: showsMost ? "/\(most)" : "").font(.figure(small, .semibold)).foregroundStyle(Remaster.soft)
        let roll = rolling && !reduceMotion
        Text("\(name)\(now)\(top)")
            .lineLimit(1).minimumScaleFactor(0.65)
            .contentTransition(roll ? .numericText(value: Double(cur)) : .identity)
            .animation(roll ? .snappy(duration: 0.35) : nil, value: cur)
    }
}

/// The portraits lit in each character's colour, made once each. Most are painted on white: the light
/// takes its place, brightest behind the face. Without HP they are grey.
@MainActor enum LitFaces {
    private static var made: [Int: (from: UIImage, lit: UIImage)] = [:]

    static func image(_ id: Int, _ face: UIImage, down: Bool) -> UIImage {
        let key = id * 2 + (down ? 1 : 0)
        if let m = made[key], m.from === face { return m.lit }
        let box = CGRect(x: 0, y: 0, width: face.size.width * face.scale * 3, height: face.size.height * face.scale * 3)
        let f = UIGraphicsImageRendererFormat(); f.scale = 1; f.opaque = true
        let light = down ? 0xA8AEC0 : Remaster.lightHex(id)
        let lit = UIGraphicsImageRenderer(size: box.size, format: f).image { r in
            let c = r.cgContext
            let colors = [UIColor.white, UIColor(Remaster.mix(light, 0xFFFFFF, 0.72)), UIColor(Remaster.mix(light, 0x0A1026, 0.1)), UIColor(Remaster.mix(light, 0x0A1026, 0.55))].map(\.cgColor)
            let g = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB), colors: colors as CFArray, locations: [0, 0.42, 0.78, 1])!
            let mid = CGPoint(x: box.width * 0.52, y: box.height * 0.55)
            c.drawRadialGradient(g, startCenter: mid, startRadius: 0, endCenter: mid, endRadius: box.height * 0.78, options: .drawsAfterEndLocation)
            c.interpolationQuality = .high
            face.draw(in: box, blendMode: .multiply, alpha: 1)
            if down {
                UIColor.black.setFill(); c.setBlendMode(.saturation); c.fill(box)
                c.setBlendMode(.normal); UIColor(white: 0, alpha: 0.28).setFill(); c.fill(box)
            }
        }
        made[key] = (face, lit)
        return lit
    }
}

/// Light around a line, in a few strokes: a blur would be worked out anew for every frame beside
/// anything that moves.
struct Glow<S: Shape>: View {
    let shape: S
    let color: Color
    var width: CGFloat = 2
    var body: some View {
        ZStack {
            shape.stroke(color.opacity(0.1), lineWidth: width + 7)
            shape.stroke(color.opacity(0.16), lineWidth: width + 4.5)
            shape.stroke(color.opacity(0.28), lineWidth: width + 2)
        }
        .allowsHitTesting(false)
    }
}

/// Where a portrait goes in its frame: the pictures have the face in a different place each, so each
/// has the middle of its own, and that goes to the middle of what the frame shows.
enum FacePlace {
    /// The middle of the face, as parts of the picture's width and height, by savemap character id
    /// (Portraits.files).
    static let middles: [CGPoint] = [
        CGPoint(x: 0.53, y: 0.64), CGPoint(x: 0.42, y: 0.50), CGPoint(x: 0.46, y: 0.55),
        CGPoint(x: 0.49, y: 0.62), CGPoint(x: 0.45, y: 0.56), CGPoint(x: 0.55, y: 0.61),
        CGPoint(x: 0.46, y: 0.48), CGPoint(x: 0.64, y: 0.60), CGPoint(x: 0.38, y: 0.60),
        CGPoint(x: 0.52, y: 0.61), CGPoint(x: 0.40, y: 0.56),
    ]

    /// The picture's rectangle in the frame. `lean`: what a slanted right edge takes away at the
    /// bottom. `zoom`: how much wider than the frame the picture is at least, which is the room to move
    /// it; in a tall frame it is wider already. The picture covers the frame, so a face near its edge
    /// gets as close to the middle as it can. Only a frame more than twice as tall as wide (the turn
    /// card on the narrowest panel) is not covered to the bottom, or it would show half a face.
    static func rect(_ id: Int, picture: CGSize, frame: CGSize, lean: CGFloat = 0, zoom: CGFloat) -> CGRect {
        let across = frame.width / max(picture.width, 1)
        let fill = max(across * zoom, min(frame.height / max(picture.height, 1), across * 1.5))
        let w = picture.width * fill, h = picture.height * fill
        let mid = middles.indices.contains(id) ? middles[id] : CGPoint(x: 0.5, y: 0.5)
        return CGRect(x: min(0, max(frame.width - w, (frame.width - lean / 2) / 2 - w * mid.x)),
                      y: h < frame.height ? 0 : min(0, max(frame.height - h, frame.height / 2 - h * mid.y)), width: w, height: h)
    }
}

/// A member's face in the middle of a place it fills, without a frame. Whoever uses it cuts it to shape.
struct RemasterFace: View {
    let member: CompanionSnapshot.Member
    /// See FacePlace.rect.
    var lean: CGFloat = 0
    var zoom: CGFloat = 1.14
    @ObservedObject private var portraits = Portraits.shared
    var body: some View {
        ZStack {
            Remaster.ink
            if let img = portraits.face(member.id) {
                GeometryReader { g in
                    let r = FacePlace.rect(member.id, picture: img.size, frame: g.size, lean: lean, zoom: zoom)
                    Image(uiImage: LitFaces.image(member.id, img, down: member.hp <= 0)).resizable().interpolation(.high)
                        .frame(width: r.width, height: r.height)
                        .mask {      // ends above the frame's bottom edge: it fades out
                            LinearGradient(stops: [.init(color: .black, location: 0.72), .init(color: r.maxY < g.size.height - 0.5 ? .clear : .black, location: 1)], startPoint: .top, endPoint: .bottom)
                        }
                        .offset(x: r.minX, y: r.minY)
                }
            } else {
                LinearGradient(colors: [Remaster.light(member.id).opacity(0.75), Remaster.light(member.id).opacity(0.2)], startPoint: .topLeading, endPoint: .bottomTrailing)
                GeometryReader { g in
                    Text(member.name.prefix(1)).font(.system(size: g.size.height * 0.6, weight: .heavy)).foregroundStyle(.white.opacity(0.9))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
        }
        .accessibilityHidden(true)
        .onAppear { portraits.load() }
    }
}

/// A face at a card's left end: it reaches the window's edges and is cut at a slant, with a line of
/// light along the cut in the character's colour (or whose turn it is, or a Limit's).
struct FaceCut: View {
    let member: CompanionSnapshot.Member
    var light: Color?
    var limitReady = false
    var body: some View {
        GeometryReader { g in
            let lean = g.size.height * 0.2, glow = light ?? Remaster.light(member.id)
            ZStack {
                RemasterFace(member: member, lean: lean)
                    .frame(width: g.size.width, height: g.size.height)
                    .clipShape(Leaning(lean: lean, straightLeft: true))
                if limitReady {
                    PrismLight().mask(LeaningEdge(lean: lean).stroke(lineWidth: 4.5))
                } else {
                    Glow(shape: LeaningEdge(lean: lean), color: glow, width: 1.5)
                    LeaningEdge(lean: lean).stroke(glow, lineWidth: 1.75)
                }
            }
        }
    }
}

/// What a banner over the game stands on: dark glass, or in Remastered one of the game's windows.
private struct BannerGround: ViewModifier {
    @Environment(\.remastered) private var remastered
    func body(content: Content) -> some View {
        if remastered {
            content.background { RemasterGround() }
        } else {
            content
                .background(.black.opacity(0.75), in: RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(.white.opacity(0.15)))
        }
    }
}

extension View {
    func bannerGround() -> some View { modifier(BannerGround()) }
}
