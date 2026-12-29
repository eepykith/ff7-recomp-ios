import SwiftUI
import UIKit

/// Whether FF7Recomp is in front, for the game's pause. SwiftUI's scene phase says so, but it can
/// miss the way back: a player's iPhone Duo came back from the background to "inactive" and never
/// to "active", with the app in front and taking touches, and the game stayed paused for good.
/// So while the phase isn't active, the play view also asks UIKit once a second, and takes a
/// touch on the game as proof (iOS gives the app none while something else is in front).
struct FrontWatch: Equatable {
    private(set) var phase: ScenePhase = .active
    /// In front although the phase says otherwise; until the phase changes or the app is left.
    private(set) var found = false

    var inFront: Bool { phase == .active || found }

    /// The game must stop. `hold`: still on screen until the resume state is taken.
    func away(hold: Bool) -> Bool { !inFront && (phase == .background || !hold) }

    mutating func moved(to new: ScenePhase) {
        phase = new
        found = false
    }

    /// True when this is news: the phase had it wrong.
    mutating func find() -> Bool {
        guard !inFront else { return false }
        found = true
        return true
    }

    /// UIKit says the app is being left. True when only `found` had it in front.
    mutating func leave() -> Bool {
        defer { found = false }
        return found && phase != .active
    }

    /// The device's own window (not the TV's) as UIKit sees it.
    @MainActor static var windowActive: Bool {
        UIApplication.shared.connectedScenes.contains { $0.session.role == .windowApplication && $0.activationState == .foregroundActive }
    }

    static func isDevice(_ note: Notification) -> Bool {
        (note.object as? UIScene)?.session.role == .windowApplication
    }

    #if DEBUG
    /// FF7_TEST_STUCK=uikit: the phase never comes back to active once left; =touch: UIKit doesn't say so either.
    static let stuckTest = ProcessInfo.processInfo.environment["FF7_TEST_STUCK"] ?? ""
    #else
    static let stuckTest = ""
    #endif
}
