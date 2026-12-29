import XCTest
@testable import FF7Recomp

final class EnemyNumbersTests: XCTestCase {
    private func enemies(_ json: String) throws -> [CompanionSnapshot.Enemy] {
        try JSONDecoder().decode([CompanionSnapshot.Enemy].self, from: Data(json.utf8))
    }

    func testOneEnemyHasNoLetter() throws {
        let l = EnemyNumbers.lines(try enemies(#"[{"slot":1,"name":"Brain Pod","hp":1920,"mhp":1920,"mp":42,"mmp":46}]"#))
        XCTAssertEqual(l, [.init(id: 1, letter: nil, hp: 1920, mhp: 1920, mp: 42, mmp: 46)])
        XCTAssertEqual(l[0].spoken, "HP 1920 of 1920, MP 42 of 46")
    }

    /// The same letters as over the battle, where the fallen are left out and the last one has none.
    func testLettersFollowTheListOverTheBattle() throws {
        let three = try enemies(#"[{"slot":1,"name":"Grunt","hp":0,"mhp":40},{"slot":2,"name":"Grunt","hp":30,"mhp":40},{"slot":4,"name":"Grunt","hp":7,"mhp":40}]"#)
        let l = EnemyNumbers.lines(three)
        XCTAssertEqual(l.map(\.letter), ["A", "B"])
        XCTAssertEqual(l.map(\.hp), [30, 7])
        XCTAssertEqual(l[1].spoken, "B, HP 7 of 40")
        XCTAssertEqual(EnemyNumbers.lines(Array(three.prefix(2))).map(\.letter), [nil])
        XCTAssertEqual(EnemyNumbers.lines([three[0]]), [])
    }

    /// A game built by an engine that sends no MP: HP alone, not an MP of 0.
    func testNoMPFromAnOlderGame() throws {
        XCTAssertNil(EnemyNumbers.lines(try enemies(#"[{"slot":1,"name":"MP","hp":5,"mhp":9}]"#))[0].mp)
        XCTAssertEqual(EnemyNumbers.lines(try enemies(#"[{"slot":1,"name":"MP","hp":5,"mhp":9,"mp":0,"mmp":0}]"#))[0].mp, 0)
    }
}
