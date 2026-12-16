import SwiftUI

/// Direct touch's companion (docs/direct-touch-plan.md): the status panel and its buttons, with
/// the guide and Quit, in a sheet that rises from the bottom of the game (swipe up from the
/// bottom edge). While it is open the game runs in near-pause slow motion (GameSpeed), and the
/// speed it had comes back when it closes. Close it with its button or drag it down; a tap
/// beside it is OK.
struct CompanionSheet: View {
    let state: CompanionSnapshot
    /// The speed the game had before the sheet slowed it: the deck's Speed and Slow show this.
    let ownSpeed: Double
    /// Shown on the panel for a moment (Saving state…).
    let note: String?
    let onNote: (String) -> Void
    let onGuide: () -> Void
    let onQuit: () -> Void
    let onClose: () -> Void

    @State private var drag: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            let landscape = geo.size.width > geo.size.height
            let width = min(geo.size.width - 16, landscape ? 720 : 760)
            let height = landscape ? geo.size.height - 24 : min(geo.size.height * 0.62, 900)
            ZStack(alignment: .bottom) {
                // a tap on the game beside the sheet is OK, as it is with the sheet down
                Color.black.opacity(0.35)
                    .contentShape(Rectangle())
                    .onTapGesture { PadInput.shared.tap(UInt16(FF7_PAD_B)) }
                VStack(spacing: 8) {
                    header
                    CompanionPanel(state: state, reserveTrailing: 0, reserveOutside: false)
                        .overlay(alignment: .bottom) {
                            if let note {
                                Text(note)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(Color(red: 1, green: 0.88, blue: 0.38))
                                    .padding(.horizontal, 10).padding(.vertical, 4)
                                    .background(.black.opacity(0.7), in: Capsule())
                                    .padding(.bottom, 6)
                                    .transition(.opacity)
                            }
                        }
                    CompanionDeck(state: deckState, columns: 7, keys: true, onNote: onNote)
                }
                .padding(.horizontal, 8)
                .padding(.bottom, max(geo.safeAreaInsets.bottom, 8))
                .frame(width: width, height: height)
                .background(Color(white: 0.05).opacity(0.94), in: UnevenRoundedRectangle(topLeadingRadius: 18, topTrailingRadius: 18))
                .offset(y: max(0, drag))
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .ignoresSafeArea(edges: .bottom)
    }

    /// The snapshot with the player's own speed in place of the sheet's slow motion, while the
    /// game is still at the sheet's speed (a Speed or Slow tap here shows its own result).
    private var deckState: CompanionSnapshot {
        var s = state
        guard abs(GameSpeed.current(state) - GameSpeed.sheet) < 0.01 else { return s }
        if ownSpeed < 0.99 {
            s.slow = Int((ownSpeed * 100).rounded()); s.speed = 1; s.speedx = "1"
        } else {
            s.slow = 0
            s.speed = Int(ownSpeed.rounded(.up))
            s.speedx = ownSpeed == ownSpeed.rounded() ? "\(Int(ownSpeed))" : "\(ownSpeed)"
        }
        return s
    }

    /// Close (or drag the grabber down), the guide, and Quit.
    private var header: some View {
        ZStack {
            Capsule()
                .fill(.white.opacity(0.35))
                .frame(width: 40, height: 5)
            HStack(spacing: 10) {
                circleButton("chevron.down", label: "Close", action: onClose)
                Spacer()
                circleButton("book", label: "Guide", action: onGuide)
                circleButton("power", label: "Quit", action: onQuit)
            }
        }
        .frame(height: 40)
        .padding(.top, 4)
        .contentShape(Rectangle())
        .gesture(DragGesture()
            .onChanged { drag = $0.translation.height }
            .onEnded { v in
                if v.translation.height > 80 || v.predictedEndTranslation.height > 200 { onClose() }
                withAnimation(.spring(duration: 0.3)) { drag = 0 }
            })
    }

    private func circleButton(_ icon: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.callout.weight(.semibold))
                .frame(width: 34, height: 34)
                .background(Color.white.opacity(0.14), in: Circle())
                .foregroundStyle(.white.opacity(0.9))
        }
        .accessibilityLabel(label)
    }
}

/// The game's speed, set through the core's speed commands (boosters.cpp): 1 steps the speed
/// up (1x, 2x, 3x, as Settings › Game boosters sets the steps), 6 steps slow motion (1x, 0.5x,
/// 0.25x). One command goes through per game frame, so each step waits for the snapshot to
/// show it. The core shows "Speed: …" on the game at each step.
@MainActor enum GameSpeed {
    /// The slow motion of the open sheet: the slowest the core offers today (the plan's 0.1x
    /// needs a core change).
    static let sheet = 0.25

    /// The speed now, from a snapshot: slow motion below 1, else the speed hack's.
    static func current(_ s: CompanionSnapshot) -> Double {
        s.slow > 0 ? Double(s.slow) / 100 : Double(s.speedx) ?? Double(max(1, s.speed))
    }

    private static var queue: Task<Void, Never>?

    /// Steps the speed toward `target`, after any earlier request. `unless`: skipped when the
    /// speed is no longer that by the time this runs (the player changed it in the sheet).
    static func set(_ target: Double, unless: Double? = nil) {
        let previous = queue
        queue = Task {
            await previous?.value
            let from = current(CompanionSnapshot.read())
            if let unless, abs(from - unless) > 0.01 {
                EventLog.write("sheet speed: left at \(from)x (changed in the sheet)")
                return
            }
            for _ in 0..<8 {
                let now = current(CompanionSnapshot.read())
                if abs(now - target) < 0.01 {
                    EventLog.write("sheet speed: \(from)x -> \(now)x")
                    return
                }
                // into slow motion with 6; out of it, and between the fast speeds, with 1
                let command: Int32 = target < 0.99 && (now >= 0.99 || now > target) ? 6 : 1
                ff7_ios_companion_command(command)
                // wait for the snapshot to show the step (it refreshes every 50-100 ms), so a
                // late reading never sends a second step past the target
                for _ in 0..<30 {
                    try? await Task.sleep(nanoseconds: 50_000_000)
                    if abs(current(CompanionSnapshot.read()) - now) > 0.01 { break }
                }
            }
        }
    }
}
