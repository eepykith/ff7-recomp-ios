import XCTest
@testable import FF7Recomp

/// In battle the panel gets a new state only when something but an ATB on its way is new.
@MainActor final class AtbLiveTests: XCTestCase {
    private func battle(_ atb: [Int], hp: Int = 500, queued: Bool = false) -> CompanionSnapshot {
        var s = CompanionSnapshot(); s.ready = 1; s.mode = "battle"
        s.party = atb.enumerated().map { i, a in
            var m = CompanionSnapshot.Member(); m.name = "M\(i)"; m.id = i; m.hp = hp; m.mhp = 1000; m.atb = a; m.queued = queued && i == 0
            return m
        }
        return s
    }

    override func tearDown() async throws { await MainActor.run { AtbLive.shared.note(.empty) } }

    func testAnATBOnItsWayIsNoNews() {
        XCTAssertFalse(AtbLive.news(battle([2000, 9000, 40000]), to: battle([1000, 8000, 39000])))
        XCTAssertFalse(AtbLive.news(battle([-1, -1, -1]), to: battle([-1, -1, -1])))
        XCTAssertFalse(AtbLive.news(battle([65535, 100, 200]), to: battle([0xFF00, 50, 100])))       // full is full
    }

    func testWhatTheViewsShowIsNews() {
        let was = battle([1000, 8000, 39000])
        XCTAssertTrue(AtbLive.news(battle([1000, 8000, 0xFF00]), to: was), "ready")
        XCTAssertTrue(AtbLive.news(battle([9000, 8000, 39000]), to: was), "another one ahead")
        XCTAssertTrue(AtbLive.news(battle([1000, 8000, 0]), to: was), "acted, and starts over")
        XCTAssertTrue(AtbLive.news(battle([1000, 8000, 39000], hp: 499), to: was), "HP")
        XCTAssertTrue(AtbLive.news(battle([1000, 8000, 39000], queued: true), to: was), "a command waits")
        XCTAssertTrue(AtbLive.news(battle([-1, 8000, 39000]), to: was), "no ATB any more")
        XCTAssertTrue(AtbLive.news(.empty, to: was), "the battle is over")
    }

    func testTheGaugesFollow() {
        let old = battle([0, 0, 0])
        _ = AtbLive.news(battle([0, 32768, 65535]), to: old)
        XCTAssertEqual(AtbLive.shared.fraction(old.party[0]), 0)
        XCTAssertEqual(AtbLive.shared.fraction(old.party[1]), 0.5, accuracy: 0.001)
        XCTAssertEqual(AtbLive.shared.fraction(old.party[2]), 1)
        AtbLive.shared.note(.empty)     // no reading: what the member's own state says
        XCTAssertEqual(AtbLive.shared.fraction(battle([32768]).party[0]), 0.5, accuracy: 0.001)
    }
}
