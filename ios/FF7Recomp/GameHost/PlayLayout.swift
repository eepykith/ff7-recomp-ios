import SwiftUI

/// Where the game's picture (4:3, or 16:9 widescreen: AspectMode) goes on a screen of a given
/// size. Direct touch (docs/direct-touch-plan.md): no pad and no status panel beside the game;
/// the picture is all there is, and the panel lives in the sheet (CompanionSheet).
///
/// Play is landscape only (PlayOrientation): the picture is as large as the screen allows,
/// centred (or at the top, for the screen reflection below it on an iPad in 16:9).
///
/// Recomputed whenever the screen changes size: iPhone Duo folding, split screen.
struct PlayLayout {
    let screen: CGSize
    let picture: CGRect

    /// `aspect`: the picture's width over its height (4:3 or 16:9). `pictureAtTop`: in landscape,
    /// the picture keeps to the top of the screen, for the screen reflection below it.
    init(size: CGSize, safe: EdgeInsets, aspect: CGFloat = 4.0 / 3.0, pictureAtTop: Bool = false) {
        screen = size
        let width = min(size.width, size.height * aspect)
        let height = width / aspect
        picture = CGRect(x: (size.width - width) / 2, y: pictureAtTop ? safe.top : (size.height - height) / 2,
                         width: width, height: height)
    }

    /// Landscape on a screen near 4:3 (an iPad) with a picture that leaves a band below it worth
    /// mirroring into (16:9 does; 4:3 fills the height).
    static func reflectsInLandscape(size: CGSize, aspect: CGFloat) -> Bool {
        guard size.width > size.height, PlayOrientation.isNear4by3(size) else { return false }
        let height = min(size.width, size.height * aspect) / aspect
        return size.height - height >= size.height * 0.12
    }
}
