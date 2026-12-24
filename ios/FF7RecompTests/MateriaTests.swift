import XCTest
@testable import FF7Recomp

/// The materia part of the snapshot: linked slots, and a game built by an engine that doesn't
/// send them yet.
final class MateriaTests: XCTestCase {
    private func member(_ json: String) -> CompanionSnapshot.Member? {
        try? JSONDecoder().decode(CompanionSnapshot.Member.self, from: Data(json.utf8))
    }

    func testLinkedSlots() {
        let m = member(#"{"name":"Cloud","ws":[6,7,5,0,0,0,0,0],"as":[2,3,2,3,1,0,0,0],"mat":[{"n":"Fire","ap":2500,"nx":18000,"lv":2,"lvs":4,"arm":0,"s":0,"k":3,"pv":2000,"sp":[["Fire",1],["Fire2",1],["Fire3",0]],"h":"Equips Fire magic "},{"n":"All","ap":0,"nx":1500,"lv":1,"lvs":5,"arm":0,"s":1,"k":2,"pv":0,"sp":[],"h":""}]}"#)
        XCTAssertTrue(m?.hasSlots == true)
        XCTAssertTrue(m?.linked(0) == 1 && m?.linked(1) == 0)
        XCTAssertTrue(m?.linked(2) == nil && m?.linked(3) == nil)
        XCTAssertTrue(m?.linked(8) == 9 && m?.linked(11) == 10 && m?.linked(12) == nil)
        XCTAssertTrue(m?.linked(16) == nil && m?.linked(-1) == nil)
        XCTAssertTrue(m?.partner(of: m!.mat[0])?.n == "All" && m?.partner(of: m!.mat[1])?.n == "Fire")
        XCTAssertTrue(m?.mat[0].kind == .magic && m?.mat[0].help == "Equips Fire magic")
        XCTAssertTrue(m?.mat[0].spells.map(\.learned) == [true, true, false])
        XCTAssertTrue(abs((m?.mat[0].progress ?? 0) - 500.0 / 16000) < 1e-9)
    }

    func testAnOlderEngine() {
        let m = member(#"{"name":"Cloud","mat":[{"n":"Fire","ap":1200,"nx":2000,"lv":1,"lvs":4,"arm":0}]}"#)
        XCTAssertTrue(m?.hasSlots == false && m?.mat.count == 1)
        XCTAssertTrue(m?.mat[0].slot == -1)
        XCTAssertTrue(m?.partner(of: m!.mat[0]) == nil)
    }
}
