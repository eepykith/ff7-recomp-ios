import CoreGraphics
import SwiftUI
import XCTest
@testable import FF7Recomp

/// Remastered: where the portraits go in their frames, and how the bottom row is shared out.
@MainActor final class RemasterFitTests: XCTestCase {
    private let picture = CGSize(width: 84, height: 96)

    /// The frames in use: party cards, the turn card, small battle cards, the main page, a circle.
    private let frames = [CGSize(width: 83, height: 83), CGSize(width: 70, height: 86), CGSize(width: 27, height: 34),
                          CGSize(width: 36, height: 44), CGSize(width: 97, height: 71), CGSize(width: 30, height: 30), CGSize(width: 55, height: 90)]

    func testAFaceAlwaysCoversItsFrame() {
        for id in -1...9 { for f in frames { for zoom in [1.0, 1.06, 1.14] as [CGFloat] {
            let r = FacePlace.rect(id, picture: picture, frame: f, lean: f.height * 0.2, zoom: zoom)
            XCTAssertLessThanOrEqual(r.minX, 0.001); XCTAssertLessThanOrEqual(r.minY, 0.001)
            XCTAssertGreaterThanOrEqual(r.maxX, f.width - 0.001); XCTAssertGreaterThanOrEqual(r.maxY, f.height - 0.001)
            XCTAssertEqual(r.width / r.height, picture.width / picture.height, accuracy: 0.001)
        } } }
    }

    func testAFaceIsInTheMiddleOfWhatTheSlantLeaves() {
        let f = CGSize(width: 83, height: 83), lean = f.height * 0.2, middle = (f.width - lean / 2) / 2
        for (id, m) in FacePlace.middles.enumerated() {
            let r = FacePlace.rect(id, picture: picture, frame: f, lean: lean, zoom: 1.14)
            // in the middle, or with the picture's edge at the frame's: as near as it goes
            let x = r.minX + r.width * m.x
            if x > middle + 0.5 { XCTAssertEqual(r.maxX, f.width, accuracy: 0.01, "\(id) across") }
            if x < middle - 0.5 { XCTAssertEqual(r.minX, 0, accuracy: 0.01, "\(id) across") }
            XCTAssertEqual(x, middle, accuracy: f.width * 0.15, "\(id) across")
            XCTAssertEqual(r.minY + r.height * m.y, f.height / 2, accuracy: f.height * 0.04, "\(id) down")
        }
    }

    /// The turn card at 218 pt: across it is covered, below the face it may end.
    func testATallNarrowFrameShowsAWholeFace() {
        for id in FacePlace.middles.indices {
            let r = FacePlace.rect(id, picture: picture, frame: CGSize(width: 27, height: 72), lean: 14, zoom: 1.14)
            XCTAssertLessThanOrEqual(r.minX, 0.001); XCTAssertGreaterThanOrEqual(r.maxX, 26.999)
            XCTAssertEqual(r.minY, 0); XCTAssertEqual(r.width, 27 * 1.5, accuracy: 0.01); XCTAssertGreaterThan(r.maxY, 72 * 0.6)
        }
    }

    func testEveryCharacterHasAMiddle() { XCTAssertEqual(FacePlace.middles.count, Portraits.files.count) }

    func testEqualKeysWhereTheWordsFit() {
        for look in PanelLook.allCases {
            for w in [330, 384, 640] as [CGFloat] { XCTAssertNil(DeckFit(w, look: look), "\(look) \(w)") }
            XCTAssertNil(DeckFit(0, look: look))
        }
    }

    func testANarrowRowIsSharedOutByTheWords() throws {
        for look in PanelLook.allCases { for w in [218, 240, 270] as [CGFloat] {     // 218: the closed iPhone Duo, side by side
            let fit = try XCTUnwrap(DeckFit(w, look: look), "\(look) \(w)")
            XCTAssertEqual(fit.widths.count, 7)
            XCTAssertEqual(fit.widths.reduce(0, +) + fit.spacing * 6, w, accuracy: 0.5)
            XCTAssertGreaterThanOrEqual(fit.widths.min() ?? 0, min(28, (w - (look == .classic ? 24 : 0)) / 7) - 0.01)
            XCTAssertGreaterThan(fit.size, look == .classic ? 6 : 6.5)
            for (name, width) in zip(DeckFit.names, fit.widths) {
                XCTAssertLessThanOrEqual(WordWidth.of(name, fit.size, .semibold), width - (look == .classic ? 4 : 2), "\(name) at \(w), \(look)")
            }
        } }
    }

    /// Equal keys, on any width where the row has them: the longest names fit at the smallest they are scaled to.
    func testNoNameIsCutOffOnEqualKeys() {
        for w in stride(from: 200, through: 420, by: 1) as StrideThrough<CGFloat> {
            for name in DeckFit.names + ["Speed 1.5\u{D7}", "Slow \u{BD}\u{D7}"] {
                let classic = (w - 24) / 7, equal = w / 7
                if DeckFit(w, look: .classic) == nil { XCTAssertLessThanOrEqual(WordWidth.of(name, CompanionDeck.classicSize(classic) * 0.7), classic - 6, "\(name) at \(w)") }
                if DeckFit(w, look: .refined) == nil { XCTAssertLessThanOrEqual(WordWidth.of(name, CompanionDeck.refinedSize(equal) * 0.75, .medium), equal - 4, "\(name) at \(w)") }
                if DeckFit(w, look: .remastered) == nil { XCTAssertLessThanOrEqual(WordWidth.of(name, min(11.5, max(9.5, equal * 0.18)) * 0.7), equal - 4, "\(name) at \(w)") }
            }
        }
    }

    func testNarrowTilesStackTheEnemysNameAndHP() {
        var e = CompanionSnapshot.Enemy(); e.name = "Custom Sweeper"; e.hp = 300; e.mhp = 300
        XCTAssertTrue(RemasterFoe.stacks([e], width: 90))
        XCTAssertFalse(RemasterFoe.stacks([e], width: 170))
        var hurt = e; hurt.hp = 7
        XCTAssertEqual(RemasterFoe.stacks([hurt], width: 120), RemasterFoe.stacks([e], width: 120))     // no change with a hit
    }

    /// The Extras tab keeps inside its panel, with auto battle's settings on it; 218: the closed iPhone Duo, side by side.
    func testExtrasIsNoWiderThanItsPanel() {
        var s = CompanionSnapshot(); s.ready = 1; s.stance = .auto; s.items = .bosses
        s.stats.battles = 1234; s.stats.kills = 12345; s.stats.races = 100; s.stats.countdown = 600
        for names in [["Cloud", "Aerith", "Tifa"], ["Cait Sith", "Sephiroth", "Red XIII"], ["Cloud"]] {
            s.party = names.enumerated().map { var m = CompanionSnapshot.Member(); m.id = $0; m.name = $1; m.hp = 1; m.own = .balanced; return m }
            for look in PanelLook.allCases { for w in [210, 218, 236, 262, 285, 330] as [CGFloat] {
                let host = UIHostingController(rootView: PanelExtras(state: s).panelLook(look))
                XCTAssertLessThanOrEqual(host.sizeThatFits(in: CGSize(width: w, height: 600)).width, w + 0.5, "\(names[0]) in \(look) at \(w)")
            } }
        }
    }
}
