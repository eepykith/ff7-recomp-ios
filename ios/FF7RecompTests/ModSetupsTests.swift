import XCTest
@testable import FF7Recomp

final class ModSetupsTests: XCTestCase {
    private var root: URL!
    private var paths: AppPaths { AppPaths(root: root) }
    private var library: ModLibrary { ModLibrary(paths: paths) }

    override func setUpWithError() throws {
        root = FileManager.default.temporaryDirectory.appendingPathComponent("setuptests-\(UUID().uuidString)")
        for m in ["Mine", "UI", "Music", "Models"] {
            try FileManager.default.createDirectory(at: paths.mods.appendingPathComponent(m), withIntermediateDirectories: true)
        }
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: root)
    }

    /// The app's copy of the list reads, and matches setups/setups.json in the repository.
    func testBundledListReads() throws {
        let list = try ModSetups.parse(Data(ModSetups.bundled.utf8))
        XCTAssertEqual(list.map(\.id), ["remastered", "lite", "chibi", "original"])
        XCTAssertTrue(list[3].mods.isEmpty)
        XCTAssertTrue(list[0].mods.allSatisfy { $0.catalogID == $0.catalogID.lowercased() })
        let repo = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("setups/setups.json")
        if let data = try? Data(contentsOf: repo) {
            XCTAssertEqual(try ModSetups.parse(data), list)
        }
    }

    func testNewerFormatIsRefused() {
        XCTAssertThrowsError(try ModSetups.parse(Data(#"{"format": 99, "setups": []}"#.utf8)))
    }

    /// A finished download takes its place in the setup's order, switched on with its options;
    /// the plan forgets it.
    func testWaitingModTakesItsPlace() throws {
        // the setup's profile: UI first, then Music (waiting), then Models; Mine off at the end
        try library.save([
            ModItem(fileName: "UI", kind: .folder, enabled: true, options: [], info: nil),
            ModItem(fileName: "Models", kind: .folder, enabled: true, options: [], info: nil),
            ModItem(fileName: "Mine", kind: .folder, enabled: false, options: [], info: nil),
        ], language: "en")
        let plans = ModSetupPlans(profiles: library.profiles)
        plans.set(ModSetupPlan(order: ["ui", "music", "models"],
                               waiting: [.init(id: "music", name: "Music", options: ["track": 2])]),
                  for: library.profiles.active)
        let files = ["ui": "UI", "music": "Music", "models": "Models"]
        XCTAssertTrue(plans.place(library: library, fileOf: { files[$0] }))
        let mods = library.load().mods
        XCTAssertEqual(mods.map(\.fileName), ["UI", "Music", "Models", "Mine"])
        XCTAssertEqual(mods.filter(\.enabled).map(\.fileName), ["UI", "Music", "Models"])
        XCTAssertEqual(mods[1].options, [.init(id: "track", value: 2)])
        XCTAssertNil(plans.plan(for: library.profiles.active))
    }

    /// A plan follows its profile's renames and goes with it when deleted.
    func testPlanFollowsProfile() throws {
        try library.save(library.load().mods, language: "en")
        let store = library.profiles
        try store.create("Chibi", profile: ModProfile())
        let plans = ModSetupPlans(profiles: store)
        plans.set(ModSetupPlan(order: ["x"], waiting: [.init(id: "x", name: "X", options: [:])]), for: "Chibi")
        XCTAssertTrue(plans.otherWaits(for: "x", except: "Default"))
        try store.rename("Chibi", to: "Small")
        XCTAssertNil(plans.plan(for: "Chibi"))
        XCTAssertNotNil(plans.plan(for: "Small"))
        try store.delete("Small")
        XCTAssertNil(plans.plan(for: "Small"))
    }
}
