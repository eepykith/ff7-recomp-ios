import SwiftUI
import UIKit

/// The whole screen as one OK button, while the slot reels of Tifa's and Cait Sith's Limits run in
/// Single Screen Mode. OK is down for as long as a finger is, from the moment it touches, as with the
/// pad's own button: when a reel stops is a matter of timing.
struct ReelsTapView: UIViewRepresentable {
    func makeUIView(context: Context) -> ReelsTouchView {
        let v = ReelsTouchView()
        v.backgroundColor = .clear
        v.isAccessibilityElement = true
        v.accessibilityTraits = .button
        v.accessibilityLabel = "OK: stops the next reel"
        return v
    }

    func updateUIView(_ v: ReelsTouchView, context: Context) {}

    static func dismantleUIView(_ v: ReelsTouchView, coordinator: ()) { v.release() }
}

final class ReelsTouchView: UIView {
    static let ok = PadElement.ok.bit
    /// Where the presses go (tests listen in).
    var send: (UInt16) -> Void = { PadInput.shared.setTouchButtons($0) }
    private var down = false

    // one finger at a time: a second one while the first rests on the screen would be no new press
    // to the game
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) { press() }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { release() }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) { release() }
    override func accessibilityActivate() -> Bool {
        PadInput.shared.tap(Self.ok)
        return true
    }

    func press() {
        guard !down else { return }
        down = true
        send(Self.ok)
    }

    /// Also when the reels go while a finger is still down, so that OK doesn't stay held.
    func release() {
        guard down else { return }
        down = false
        send(0)
    }
}

/// Whether the reels are up, and whether to tell that a tap is OK. With auto battle on too: it stops the
/// reels of a Limit it chose, but leaves those of one the player chose. The game doesn't tell the two
/// apart, but auto battle makes no move within 3 s of a press of the player's: reels that open sooner
/// are the player's. So the taps work in both, and the hint is there when they are needed.
struct ReelsWatch: Equatable {
    static let autoWaits: TimeInterval = 3
    private(set) var up = false
    private(set) var hint = false

    /// `lastPress`: the player's (PadInput), in the same clock as `now`.
    mutating func note(_ reels: Bool, auto: Bool, lastPress: TimeInterval, now: TimeInterval) {
        let opened = reels && !up
        up = reels
        hint = reels && (hint || !auto || (opened && now - lastPress < Self.autoWaits))
    }
}

struct ReelsHint: View {
    static let height: CGFloat = 26

    /// Under the picture where there is room, else just above the game's window with the reels
    /// (from y 334 of 480), never over it.
    static func top(picture: CGRect, bottom: CGFloat) -> CGFloat {
        picture.maxY + 4 + height <= bottom ? picture.maxY + 4 : picture.minY + picture.height * 334 / 480 - height - 6
    }

    var body: some View {
        Text("Tap anywhere for OK")
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(.white.opacity(0.95))
            .padding(.horizontal, 14)
            .frame(height: Self.height)
            .background(.black.opacity(0.6), in: Capsule())
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
