import XCTest
@testable import FF7Recomp

/// What shows over the game's picture in each way to play (Settings › Game screen).
final class ScreenPartsTests: XCTestCase {
    /// Untouched, everything is as it was before there was a choice.
    func testFollowsTheOldSwitches() {
        let plain = ScreenParts()
        let minimal = ScreenParts(minimal: true)
        for way in [PlayWay.upright, .beside, .tv] {
            XCTAssertTrue(plain.shows(.windows, way))
            XCTAssertFalse(plain.shows(.enemies, way))
            XCTAssertFalse(minimal.shows(.windows, way))
            XCTAssertTrue(minimal.shows(.enemies, way))
            XCTAssertTrue(minimal.shows(.party, way))
        }
        XCTAssertTrue(plain.shows(.enemies, .single))
        XCTAssertTrue(minimal.shows(.enemies, .single))
        XCTAssertFalse(ScreenParts(enemyHP: false).shows(.enemies, .single))
        for way in PlayWay.allCases {
            XCTAssertTrue(plain.shows(.skills, way))
            XCTAssertTrue(plain.shows(.awards, way))
        }
        XCTAssertTrue(plain.shows(.handle, .single))
    }

    /// A choice counts for its own way only, and is still there when read back.
    func testAChoiceIsForOneWay() {
        var parts = ScreenParts(minimal: true)
        parts.set(.enemies, .upright, false)
        parts.set(.party, .tv, false)
        parts.set(.windows, .beside, true)
        let back = ScreenParts(parts.text, minimal: true)
        XCTAssertEqual(back, parts)
        XCTAssertFalse(back.shows(.enemies, .upright))
        XCTAssertTrue(back.shows(.enemies, .tv))
        XCTAssertFalse(back.shows(.party, .tv))
        XCTAssertTrue(back.shows(.party, .upright))
        XCTAssertTrue(back.shows(.windows, .beside))
        XCTAssertFalse(back.shows(.windows, .upright))
    }

    /// The game's windows switched off bring the enemies' HP, unless that was switched off itself.
    func testWindowsOffBringTheEnemies() {
        var parts = ScreenParts()
        parts.set(.windows, .upright, false)
        XCTAssertTrue(parts.shows(.enemies, .upright))
        XCTAssertTrue(parts.shows(.party, .upright))
        XCTAssertFalse(parts.shows(.enemies, .beside))
        parts.set(.enemies, .upright, false)
        XCTAssertFalse(parts.shows(.enemies, .upright))
        parts.set(.windows, .upright, true)
        XCTAssertFalse(parts.shows(.enemies, .upright))
    }

    /// What a way doesn't have never shows, and text that isn't ours does no harm.
    func testOddText() {
        XCTAssertFalse(ScreenParts("upright.handle=1").shows(.handle, .upright))
        XCTAssertFalse(ScreenParts("single.windows=1").shows(.windows, .single))
        let odd = ScreenParts("  = tv.party single.party=0 x=1=2")
        XCTAssertTrue(odd.shows(.party, .tv))
        XCTAssertFalse(odd.shows(.party, .single))
    }
}
