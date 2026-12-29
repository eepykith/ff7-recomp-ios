import XCTest
@testable import FF7Recomp

final class SnapshotCacheTests: XCTestCase {
    /// Decoded once for as long as the text is the same, and again for any change in it.
    func testDecodesOnlyNews() {
        let cache = SnapshotCache()
        func read(_ text: String) -> CompanionSnapshot? {
            cache.read { out, cap in
                let b = Array(text.utf8CString)
                precondition(b.count <= Int(cap))
                memcpy(out!, b, b.count)
                return Int32(b.count - 1)
            }
        }
        XCTAssertNil(read(""))
        XCTAssertEqual(read(#"{"ready":1,"mode":"battle","gil":100}"#)?.gil, 100)
        XCTAssertEqual(read(#"{"ready":1,"mode":"battle","gil":100}"#)?.mode, "battle")
        XCTAssertEqual(cache.decoded, 1)
        XCTAssertEqual(read(#"{"ready":1,"mode":"battle","gil":101}"#)?.gil, 101)      // as long as before
        XCTAssertEqual(read(#"{"ready":1,"mode":"field"}"#)?.mode, "field")            // shorter
        XCTAssertEqual(cache.decoded, 3)
        // no game for a moment, then the same again
        XCTAssertNil(read(""))
        XCTAssertEqual(read(#"{"ready":1,"mode":"field"}"#)?.mode, "field")
        XCTAssertEqual(cache.decoded, 3)
        XCTAssertEqual(read("not JSON"), .empty)
    }
}
