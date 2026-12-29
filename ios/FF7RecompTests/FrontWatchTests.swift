import SwiftUI
import XCTest
@testable import FF7Recomp

final class FrontWatchTests: XCTestCase {
    func testPhaseAlone() {
        var w = FrontWatch()
        XCTAssertFalse(w.away(hold: false))
        w.moved(to: .inactive)
        XCTAssertTrue(w.away(hold: false))
        XCTAssertFalse(w.away(hold: true))
        w.moved(to: .background)
        XCTAssertTrue(w.away(hold: true))
        w.moved(to: .active)
        XCTAssertFalse(w.away(hold: false))
        XCTAssertFalse(w.find())   // nothing to put right
        XCTAssertFalse(w.leave())
    }

    /// Background, then "inactive" and never "active" (the player's Duo).
    func testStuckInactive() {
        var w = FrontWatch()
        w.moved(to: .background)
        w.moved(to: .inactive)
        XCTAssertTrue(w.find())
        XCTAssertFalse(w.find())   // once
        XCTAssertFalse(w.away(hold: false))
        w.moved(to: .background)   // leaving again stops the game
        XCTAssertTrue(w.away(hold: false))
        w.moved(to: .inactive)
        XCTAssertTrue(w.away(hold: false))
    }

    func testLeavingWithoutAPhaseChange() {
        var w = FrontWatch()
        w.moved(to: .inactive)
        XCTAssertTrue(w.find())
        XCTAssertTrue(w.leave())
        XCTAssertTrue(w.away(hold: false))
        XCTAssertFalse(w.leave())
    }
}
