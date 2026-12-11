import SwiftUI
import UIKit

/// Direct touch, phase 1 (docs/direct-touch-plan.md): no on-screen pad; the whole screen takes
/// gestures and turns them into the pad presses a player would make (PadInput).
///
/// | Gesture | Does |
/// | --- | --- |
/// | Tap | OK |
/// | Drag | Walk: a stick that starts under the finger (a faint ring shows while held) |
/// | Drag far from the start | Run (Back held while walking, as FF7 runs) |
/// | Touch and hold | OK held, until lift |
/// | Tap with a second finger while walking | OK, without stopping |
/// | Two-finger tap | Back |
/// | Three-finger tap | Switch (X) |
/// | Two-finger swipe left / right | L1 / R1 |
/// | Swipe down from the top edge | Menu (Y; in battle, the next ready member) |
/// | Swipe up from the bottom edge | The companion sheet |
///
/// Later phases hit test taps against what the game shows (menu rows, enemies, people) before
/// falling back to OK.
struct GestureSurface: UIViewRepresentable {
    var onSheet: () -> Void

    func makeUIView(context: Context) -> GestureTouchView {
        let v = GestureTouchView()
        v.isMultipleTouchEnabled = true
        v.backgroundColor = .clear
        v.onSheet = onSheet
        return v
    }

    func updateUIView(_ v: GestureTouchView, context: Context) {
        v.onSheet = onSheet
    }

    static func dismantleUIView(_ v: GestureTouchView, coordinator: ()) {
        v.releaseAll()
    }
}

final class GestureTouchView: UIView {
    var onSheet: (() -> Void)?

    // distances in points
    private static let slop: CGFloat = 12          // a finger moving less is still a tap
    private static let deadzone: CGFloat = 14      // stick: no direction this close to the start
    private static let runRadius: CGFloat = 80     // stick: running beyond this
    private static let maxRadius: CGFloat = 130    // stick: the start follows a finger beyond this
    /// Edge swipes start this close to the edge. Generous: iOS keeps the last 20 points or so
    /// for its own swipes (home, Notification Center), deferred to a second swipe at best.
    private static let edge: CGFloat = 64
    private static let edgeTravel: CGFloat = 50
    private static let pairSwipe: CGFloat = 60     // two-finger swipe for L1 / R1
    // times in seconds
    private static let tapTime: TimeInterval = 0.3
    private static let holdTime: TimeInterval = 0.45
    private static let flickTime: TimeInterval = 0.25   // an edge swipe covers its travel this fast

    private static let ok = UInt16(FF7_PAD_B), back = UInt16(FF7_PAD_A)
    private static let menu = UInt16(FF7_PAD_Y), swap = UInt16(FF7_PAD_X)
    private static let l1 = UInt16(FF7_PAD_LEFT_SHOULDER), r1 = UInt16(FF7_PAD_RIGHT_SHOULDER)
    private static let up = UInt16(FF7_PAD_DPAD_UP), down = UInt16(FF7_PAD_DPAD_DOWN)
    private static let left = UInt16(FF7_PAD_DPAD_LEFT), right = UInt16(FF7_PAD_DPAD_RIGHT)

    private enum Edge { case top, bottom }

    private final class Finger {
        let start: CGPoint
        var origin: CGPoint            // the stick's centre (follows a finger that goes far)
        var now: CGPoint
        let began: TimeInterval
        var last: TimeInterval         // the latest move
        let edge: Edge?
        var moved = false
        /// A tap by a second finger while another walks: OK on lift.
        var extra = false
        init(at p: CGPoint, time: TimeInterval, edge: Edge?) {
            start = p; origin = p; now = p; began = time; last = time; self.edge = edge
        }
    }

    /// One gesture: from the first finger down until the last is up.
    private struct Session {
        var began: TimeInterval = 0
        var fingers = 0               // the most fingers down at once (not counting extras)
        var consumed = false          // a drag, hold, swipe or edge gesture already used it
        var drag: ObjectIdentifier?   // the finger that walks
        var hold = false
        var moved = false             // a finger (not an extra) went beyond the tap slop
    }

    private var fingers: [ObjectIdentifier: Finger] = [:]
    private var session = Session()
    private var held: UInt16 = 0
    private var holdTimer: Timer?

    private let ring = CAShapeLayer()
    private let dot = CAShapeLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        for l in [ring, dot] {
            l.fillColor = UIColor.clear.cgColor
            l.isHidden = true
            layer.addSublayer(l)
        }
        ring.strokeColor = UIColor.white.withAlphaComponent(0.18).cgColor
        ring.lineWidth = 2
        dot.fillColor = UIColor.white.withAlphaComponent(0.22).cgColor
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    // MARK: touches

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        for t in touches {
            let p = t.location(in: self)
            let edge: Edge? = p.y < Self.edge ? .top : p.y > bounds.height - Self.edge ? .bottom : nil
            let f = Finger(at: p, time: t.timestamp, edge: edge)
            if fingers.isEmpty {
                session = Session(began: t.timestamp)
            }
            if session.drag != nil {
                f.extra = true                      // walking: another finger's tap is OK
            } else {
                session.fingers += 1
            }
            fingers[ObjectIdentifier(t)] = f
        }
        restartHoldTimer()
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        for t in touches {
            guard let f = fingers[ObjectIdentifier(t)] else { continue }
            f.now = t.location(in: self)
            f.last = t.timestamp
            if hypot(f.now.x - f.start.x, f.now.y - f.start.y) > Self.slop {
                f.moved = true
                if !f.extra { session.moved = true }
            }
        }
        if session.hold {
            if fingers.values.contains(where: { $0.moved && !$0.extra }) { endHold() }
        }
        if session.drag == nil, !session.consumed { recognize() }
        if let id = session.drag, let f = fingers[id] { steer(f) }
        publish()
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { end(touches) }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        session.consumed = true                  // a cancelled touch is never a tap
        end(touches)
    }

    private func end(_ touches: Set<UITouch>) {
        for t in touches {
            let id = ObjectIdentifier(t)
            guard let f = fingers.removeValue(forKey: id) else { continue }
            if f.extra {
                if !f.moved, t.timestamp - f.began < Self.tapTime { PadInput.shared.tap(Self.ok) }
                continue
            }
            if id == session.drag {
                session.drag = nil
                hideStick()
            }
        }
        if fingers.values.allSatisfy(\.extra) {
            // the gesture is over: a quick tap of one, two or three fingers that moved nowhere
            let quick = (touches.first?.timestamp ?? 0) - session.began < Self.tapTime
            if !session.consumed, !session.hold, !session.moved, quick {
                switch session.fingers {
                case 1: PadInput.shared.tap(Self.ok)
                case 2: PadInput.shared.tap(Self.back)
                case 3: PadInput.shared.tap(Self.swap)
                default: break
                }
            }
            if session.hold { endHold() }
            session.consumed = true
            if fingers.isEmpty { session = Session() }
        }
        holdTimer?.invalidate()
        publish()
    }

    func releaseAll() {
        holdTimer?.invalidate()
        fingers.removeAll()
        session = Session()
        hideStick()
        publish()
    }

    // MARK: recognising

    /// A finger (or two) moved: decide what the gesture is, once.
    private func recognize() {
        let main = fingers.filter { !$0.value.extra }
        guard main.values.contains(where: \.moved) else { return }
        if session.fingers >= 2 {
            // two fingers sliding the same way across: L1 or R1
            let fs = Array(main.values)
            guard fs.count == 2 else { session.consumed = true; return }
            let dx0 = fs[0].now.x - fs[0].start.x, dx1 = fs[1].now.x - fs[1].start.x
            let dy = max(abs(fs[0].now.y - fs[0].start.y), abs(fs[1].now.y - fs[1].start.y))
            if abs(dx0) > Self.pairSwipe, abs(dx1) > Self.pairSwipe, dx0.sign == dx1.sign, dy < Self.pairSwipe {
                PadInput.shared.tap(dx0 < 0 ? Self.l1 : Self.r1)
                session.consumed = true
            } else if dy > Self.pairSwipe {
                session.consumed = true
            }
            return
        }
        guard let (id, f) = main.first(where: { $0.value.moved }) else { return }
        let dx = f.now.x - f.start.x, dy = f.now.y - f.start.y
        if let edge = f.edge, abs(dy) > abs(dx), f.last - f.began < Self.flickTime {
            // a quick flick from an edge, inward and mostly straight: the menu (top) or the
            // sheet (bottom). Slower, it is a walk like any drag.
            if edge == .top, dy > Self.edgeTravel {
                PadInput.shared.tap(Self.menu)
                session.consumed = true
                return
            } else if edge == .bottom, -dy > Self.edgeTravel {
                session.consumed = true
                onSheet?()
                return
            } else if (edge == .top && dy > 0) || (edge == .bottom && dy < 0) {
                return                          // inward, not far yet: wait for more
            }
        }
        session.drag = id
        session.consumed = true
        endHold()
        holdTimer?.invalidate()
        steer(f)
    }

    /// The walking finger: the start follows it when it goes beyond the stick's reach, so
    /// turning back answers at once.
    private func steer(_ f: Finger) {
        var dx = f.now.x - f.origin.x, dy = f.now.y - f.origin.y
        let d = hypot(dx, dy)
        if d > Self.maxRadius {
            let k = (d - Self.maxRadius) / d
            f.origin.x += dx * k; f.origin.y += dy * k
            dx = f.now.x - f.origin.x; dy = f.now.y - f.origin.y
        }
        showStick(origin: f.origin, finger: f.now, running: hypot(dx, dy) > Self.runRadius)
    }

    private func stickBits(_ f: Finger) -> UInt16 {
        let dx = f.now.x - f.origin.x, dy = f.now.y - f.origin.y
        let d = hypot(dx, dy)
        guard d > Self.deadzone else { return 0 }
        // 8 sectors of 45°: right, down-right, down, ... (screen y grows down)
        let sector = Int((atan2(dy, dx) / (.pi / 4)).rounded()) & 7
        let dirs: [UInt16] = [Self.right, Self.right | Self.down, Self.down, Self.down | Self.left,
                              Self.left, Self.left | Self.up, Self.up, Self.up | Self.right]
        return dirs[sector] | (d > Self.runRadius ? Self.back : 0)
    }

    // MARK: hold

    /// One finger resting still: OK held until it lifts (the minigames, fast text).
    private func restartHoldTimer() {
        holdTimer?.invalidate()
        guard session.fingers == 1, session.drag == nil, !session.consumed else { return }
        holdTimer = Timer.scheduledTimer(withTimeInterval: Self.holdTime, repeats: false) { [weak self] _ in
            guard let self, self.session.fingers == 1, self.session.drag == nil, !self.session.consumed,
                  self.fingers.values.contains(where: { !$0.extra && !$0.moved }) else { return }
            self.session.hold = true
            self.publish()
        }
    }

    private func endHold() {
        guard session.hold else { return }
        session.hold = false
        session.consumed = true
        publish()
    }

    // MARK: output

    private func publish() {
        var bits: UInt16 = session.hold ? Self.ok : 0
        if let id = session.drag, let f = fingers[id] { bits |= stickBits(f) }
        guard bits != held else { return }
        held = bits
        PadInput.shared.setTouchButtons(bits)
    }

    private func showStick(origin: CGPoint, finger: CGPoint, running: Bool) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        let r = Self.runRadius
        ring.path = UIBezierPath(ovalIn: CGRect(x: origin.x - r, y: origin.y - r, width: 2 * r, height: 2 * r)).cgPath
        ring.strokeColor = UIColor.white.withAlphaComponent(running ? 0.3 : 0.18).cgColor
        dot.path = UIBezierPath(ovalIn: CGRect(x: finger.x - 22, y: finger.y - 22, width: 44, height: 44)).cgPath
        ring.isHidden = false
        dot.isHidden = false
        CATransaction.commit()
    }

    private func hideStick() {
        ring.isHidden = true
        dot.isHidden = true
    }
}

/// Settings › Controls › Touch gestures: the table above, for players.
struct TouchGesturesHelp: View {
    private let rows: [(String, String)] = [
        ("Tap", "OK"),
        ("Drag anywhere", "Walk, toward where you drag"),
        ("Drag further", "Run"),
        ("Touch and hold", "Hold OK"),
        ("Tap with another finger while walking", "OK, without stopping"),
        ("Two-finger tap", "Back"),
        ("Three-finger tap", "Switch"),
        ("Two-finger swipe left or right", "L1 or R1"),
        ("Swipe down from the top", "Menu (in battle: the next ready member)"),
        ("Swipe up from the bottom", "Status panel, save states, boosters, guide and Quit; the game slows almost to a stop while it's open"),
    ]

    var body: some View {
        List {
            Section {
                ForEach(rows, id: \.0) { row in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(row.0).font(.body.weight(.semibold))
                        Text(row.1).font(.subheadline).foregroundStyle(.secondary)
                    }
                }
            } footer: {
                Text("A game controller works alongside the gestures.")
            }
        }
        .navigationTitle("Touch gestures")
    }
}
