import SwiftUI

/// Play is landscape only (direct touch, docs/direct-touch-plan.md): the whole game is played
/// by touching the picture, so it always fills a screen on its side, the iPhone Duo open or
/// shut and an iPad alike.
enum PlayOrientation {
    /// A large screen near 4:3: the shorter side at least 600 pt and the longer under 1.6 times
    /// it (an iPad), not a regular iPhone (about 2.2:1).
    static func isNear4by3(_ size: CGSize) -> Bool {
        let short = min(size.width, size.height), long = max(size.width, size.height)
        return short >= 600 && long / short < 1.6
    }

    static func lock() {
        OrientationLock.set(.landscape)
    }
}

extension View {
    /// Reports the iPhone Duo's hinge: true when open or half open, false when shut, nil when the
    /// device has no hinge. Does nothing before iOS 27.1.
    @ViewBuilder
    func watchHinge(_ action: @escaping (Bool?) -> Void) -> some View {
        if #available(iOS 27.1, *) {
            onHingeChange { _, context in
                action(context.hinge.map { $0.status != .closed })
            }
        } else {
            self
        }
    }
}
