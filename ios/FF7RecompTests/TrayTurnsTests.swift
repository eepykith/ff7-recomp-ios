import XCTest
@testable import FF7Recomp

final class TrayTurnsTests: XCTestCase {
    func testRisesAtOnceAndDropsAfterAMoment() {
        var t = TrayTurns()
        XCTAssertFalse(t.up(choosing: false, auto: false, now: 0))
        XCTAssertTrue(t.up(choosing: true, auto: false, now: 1))
        XCTAssertTrue(t.up(choosing: false, auto: false, now: 2))
        XCTAssertTrue(t.up(choosing: false, auto: false, now: 2.3))
        XCTAssertFalse(t.up(choosing: false, auto: false, now: 2.4))
    }

    /// The window closes for a few frames, or the next member's turn follows: no drop, and the
    /// wait starts over.
    func testAShortGapDoesNotDropIt() {
        var t = TrayTurns()
        XCTAssertTrue(t.up(choosing: true, auto: false, now: 0))
        XCTAssertTrue(t.up(choosing: false, auto: false, now: 1))
        XCTAssertTrue(t.up(choosing: true, auto: false, now: 1.2))
        XCTAssertTrue(t.up(choosing: false, auto: false, now: 1.4))
        XCTAssertTrue(t.up(choosing: false, auto: false, now: 1.6))
        XCTAssertFalse(t.up(choosing: false, auto: false, now: 1.8))
    }

    /// Auto battle's own turns are over before it would rise; one left to the player raises it.
    func testAutoBattle() {
        var t = TrayTurns()
        XCTAssertFalse(t.up(choosing: true, auto: true, now: 0))
        XCTAssertFalse(t.up(choosing: true, auto: true, now: 0.8))
        XCTAssertFalse(t.up(choosing: false, auto: true, now: 0.9))
        XCTAssertFalse(t.up(choosing: true, auto: true, now: 5))
        XCTAssertTrue(t.up(choosing: true, auto: true, now: 6.3))
    }
}
