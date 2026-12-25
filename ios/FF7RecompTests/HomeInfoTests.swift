import XCTest
@testable import FF7Recomp

/// What the home screen reads out of a save file (GameSaves), with a file made here.
final class HomeInfoTests: XCTestCase {
    private let slotSize = 0x10F4

    /// A save file with these places in use, `last` being the one saved to last.
    private func file(last: UInt8, _ slots: [Int: (inout [UInt8]) -> Void]) -> Data {
        var b: [UInt8] = [0x71, 0x73, 0x27, 0x06, last, 0, 0, 0, 0]
        for n in 0..<15 {
            var s = [UInt8](repeating: 0, count: slotSize)
            slots[n]?(&s)
            b += s
        }
        return Data(b)
    }

    private func put(_ v: Int, _ size: Int, at o: Int, in s: inout [UInt8]) {
        for i in 0..<size { s[o + i] = UInt8(v >> (8 * i) & 0xFF) }
    }

    private func put(_ t: String, _ size: Int, at o: Int, in s: inout [UInt8]) {
        for i in 0..<size { s[o + i] = 0xFF }
        for (i, c) in t.utf8.enumerated() { s[o + i] = c - 0x20 }
    }

    private func save(_ s: inout [UInt8], place: String, seconds: Int, gil: Int = 0) {
        put(0x1234, 4, at: 0, in: &s)
        s[4] = 7
        s[5] = 0; s[6] = 0xFF; s[7] = 2
        put("Cloud", 16, at: 8, in: &s)
        put(gil, 4, at: 0x20, in: &s)
        put(seconds, 4, at: 0x24, in: &s)
        put(place, 32, at: 0x28, in: &s)
        for (n, who) in ["Cloud", "Barret", "Tifa"].enumerated() {
            let r = 0x54 + n * 0x84
            s[r] = UInt8(n); s[r + 1] = UInt8(7 + n)
            put(who, 12, at: r + 0x10, in: &s)
            put(300 + n, 2, at: r + 0x2C, in: &s)
            put(400 + n, 2, at: r + 0x38, in: &s)
        }
    }

    func testTheLastPlaceSavedTo() throws {
        let data = file(last: 2, [
            0: { self.save(&$0, place: "Sector 7", seconds: 90_000) },
            2: { self.save(&$0, place: "Kalm Inn", seconds: 19_345, gil: 108_662); $0[0x48] = 0x12; $0[0x49] = 0x34; $0[0x4A] = 0x56 }])
        let g = try XCTUnwrap(GameSaves.newest(in: data))
        XCTAssertEqual(g.place, "Kalm Inn")
        XCTAssertEqual(g.seconds, 19_345)
        XCTAssertEqual(g.gil, 108_662)
        XCTAssertFalse(g.resumes)
        XCTAssertEqual(g.colors, [0x123456, 0, 0, 0])
        // the empty second place is left out
        XCTAssertEqual(g.party, [.init(id: 0, name: "Cloud", lv: 7, hp: 300, mhp: 400), .init(id: 2, name: "Tifa", lv: 9, hp: 302, mhp: 402)])
    }

    func testAnEmptyLastPlaceGivesTheLongestGame() {
        let data = file(last: 5, [1: { self.save(&$0, place: "Junon", seconds: 50) }, 3: { self.save(&$0, place: "Cosmo Canyon", seconds: 60) }])
        XCTAssertEqual(GameSaves.newest(in: data)?.place, "Cosmo Canyon")
    }

    func testNoSaves() {
        XCTAssertNil(GameSaves.newest(in: file(last: 0, [:])))
        XCTAssertNil(GameSaves.newest(in: Data([1, 2, 3])))
        XCTAssertNil(GameSaves.newest(in: Data(repeating: 0, count: 65_109)))
        XCTAssertNil(GameSaves.newest(in: FileManager.default.temporaryDirectory.appendingPathComponent("no-such-folder")))
    }

    func testACutFile() {
        // only the first place is whole: the one saved to last is missing
        let data = file(last: 4, [0: { self.save(&$0, place: "Nibelheim", seconds: 10) }, 4: { self.save(&$0, place: "Wutai", seconds: 20) }])
        XCTAssertEqual(GameSaves.newest(in: data.prefix(9 + slotSize + 100))?.place, "Nibelheim")
    }

    func testLetters() {
        XCTAssertEqual(GameSaves.text([0x23, 0x4C, 0x4F, 0x55, 0x44, 0xFF, 0x21][...]), "Cloud")
        XCTAssertEqual(GameSaves.text([0x36, 0x66, 0x67][...]), "VÜá")
        for c in UInt8.min...UInt8.max { _ = GameSaves.text([c][...]) }   // none is out of the table
    }

    func testThePartyKeptWithTheResumeState() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let paths = AppPaths(root: root)
        let kept = ResumeParty(seconds: 5_000, gil: 12, party: [.init(id: 0, name: "Cloud", lv: 7, hp: 1, mhp: 2)], colors: [1, 2, 3, 4])
        try JSONEncoder().encode(kept).write(to: ResumeParty.file(paths))
        func info(_ s: UInt32) -> ResumeState.Info { .init(location: "", playSeconds: s, savedAt: .now) }
        XCTAssertEqual(ResumeParty.of(info(5_001), paths: paths)?.party, kept.party)
        XCTAssertNil(ResumeParty.of(info(5_100), paths: paths))   // from another state
    }
}
