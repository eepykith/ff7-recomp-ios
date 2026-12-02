import CoreHaptics
import Foundation

/// The engine's rumble (field quakes, hits in battle; the core's rumble.cpp) on the iPhone's
/// Taptic Engine. The engine calls from the game thread; each request replaces the one playing.
/// Off unless boosters.txt asks for it (rumble=1 light, 2 strong), so nothing plays by default.
enum Rumble {
    private static let queue = DispatchQueue(label: "ff7.rumble")
    private static var engine: CHHapticEngine?
    private static var player: CHHapticPatternPlayer?

    /// Hands the engine its rumble handler (before the game starts).
    static func install() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        ff7_platform_set_rumble_handler { amplitude, ms in
            Rumble.play(amplitude: Int(amplitude), ms: Int(ms))
        }
    }

    private static func play(amplitude: Int, ms: Int) {
        queue.async {
            do {
                try player?.stop(atTime: CHHapticTimeImmediate)
                player = nil
                guard amplitude > 0, ms > 0 else { return }
                if engine == nil {
                    let e = try CHHapticEngine()
                    e.isAutoShutdownEnabled = true
                    e.resetHandler = { queue.async { engine = nil; player = nil } }
                    e.stoppedHandler = { _ in queue.async { engine = nil; player = nil } }
                    engine = e
                }
                guard let engine else { return }
                try engine.start()
                let event = CHHapticEvent(
                    eventType: .hapticContinuous,
                    parameters: [
                        CHHapticEventParameter(parameterID: .hapticIntensity, value: Float(min(amplitude, 255)) / 255),
                        CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.3),
                    ],
                    relativeTime: 0,
                    duration: Double(min(ms, 2000)) / 1000)
                let p = try engine.makePlayer(with: CHHapticPattern(events: [event], parameters: []))
                try p.start(atTime: CHHapticTimeImmediate)
                player = p
            } catch {
                player = nil
            }
        }
    }
}
