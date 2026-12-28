import XCTest
@testable import FF7Recomp

final class ReelsTapTests: XCTestCase {
    private func menu(_ json: String) throws -> BattleMenuState {
        try JSONDecoder().decode(BattleMenuState.self, from: Data(json.utf8))
    }

    /// Tifa's reels and Cait Sith's slots only; other windows without a page keep the pad.
    func testOnlyTheReels() throws {
        for st in [0x1A, 0x1B] {
            let m = try menu("{\"st\":\(st),\"who\":1}")
            XCTAssertTrue(m.reels)
            XCTAssertTrue(m.needsPad)
        }
        for st in [-1, 0, 1, 2, 3, 0x15, 0x18] { XCTAssertFalse(try menu("{\"st\":\(st),\"who\":1}").reels) }
        XCTAssertFalse(try menu("{\"st\":27,\"who\":-1}").reels)
    }

    func testTheHintKeepsOffTheReels() {
        // black under the picture (an iPhone Duo), and none (other iPhones)
        XCTAssertEqual(ReelsHint.top(picture: CGRect(x: 0, y: 42, width: 678, height: 381), bottom: 456), 427)
        let top = ReelsHint.top(picture: CGRect(x: 0, y: 0, width: 700, height: 402), bottom: 392)
        XCTAssertLessThan(top + ReelsHint.height, 402 * 334 / 480)
    }

    @MainActor
    func testOKIsHeldWhileTheFingerIsAndLetGoOnce() {
        let v = ReelsTouchView()
        var sent: [UInt16] = []
        v.send = { sent.append($0) }
        v.press(); v.press()
        v.release(); v.release()
        v.press(); v.release()
        XCTAssertEqual(sent, [ReelsTouchView.ok, 0, ReelsTouchView.ok, 0])
    }
}
