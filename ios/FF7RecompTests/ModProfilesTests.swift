import XCTest
@testable import FF7Recomp

final class ModProfilesTests: XCTestCase {
    private var root: URL!
    private var paths: AppPaths { AppPaths(root: root) }
    private var library: ModLibrary { ModLibrary(paths: paths) }

    override func setUpWithError() throws {
        root = FileManager.default.temporaryDirectory.appendingPathComponent("profiletests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: paths.mods.appendingPathComponent("A"), withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: paths.mods.appendingPathComponent("B"), withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: root)
    }

    private func enabled() -> [String] { library.load().mods.filter(\.enabled).map(\.fileName) }

    private func setEnabled(_ names: Set<String>) throws {
        var mods = library.load().mods
        for i in mods.indices { mods[i].enabled = names.contains(mods[i].fileName) }
        try library.save(mods, language: "en")
    }

    /// The first save makes the current list the Default profile; the Profiles folder isn't a mod.
    func testFirstSaveMakesDefault() throws {
        try setEnabled(["A"])
        let store = library.profiles
        XCTAssertEqual(store.names(), ["Default"])
        XCTAssertEqual(store.active, "Default")
        XCTAssertEqual(library.load().mods.map(\.fileName), ["A", "B"])
    }

    /// Switching keeps each profile's own list, and saves go to the active one.
    func testSwitchKeepsEachList() throws {
        try setEnabled(["A"])
        let store = library.profiles
        try store.create("Vanilla", profile: ModProfile(language: "en", mods: [
            .init(path: "B", enabled: false), .init(path: "A", enabled: false)]))
        try store.switchTo("Vanilla")
        XCTAssertEqual(enabled(), [])
        XCTAssertEqual(library.load().mods.map(\.fileName), ["B", "A"])
        try setEnabled(["B"])
        try store.switchTo("Default")
        XCTAssertEqual(enabled(), ["A"])
        try store.switchTo("Vanilla")
        XCTAssertEqual(enabled(), ["B"])
    }

    /// A mod added later shows up, switched off, in every profile.
    func testNewModInEveryProfile() throws {
        try setEnabled(["A"])
        let store = library.profiles
        try store.create("Other", profile: ModProfile(language: "en", mods: [.init(path: "A", enabled: true)]))
        try FileManager.default.createDirectory(at: paths.mods.appendingPathComponent("C"), withIntermediateDirectories: true)
        try store.switchTo("Other")
        let mods = library.load().mods
        XCTAssertEqual(mods.map(\.fileName), ["A", "B", "C"])
        XCTAssertEqual(mods.filter(\.enabled).map(\.fileName), ["A"])
    }

    func testRenameAndDeleteActive() throws {
        try setEnabled(["A"])
        let store = library.profiles
        try store.create("Second", profile: ModProfile(language: "en", mods: [.init(path: "B", enabled: true)]))
        try store.rename("Default", to: "Main")
        XCTAssertEqual(store.active, "Main")
        XCTAssertEqual(store.names(), ["Main", "Second"])
        try store.delete("Main")
        XCTAssertEqual(store.names(), ["Second"])
        XCTAssertEqual(store.active, "Second")
        XCTAssertEqual(enabled(), ["B"])
        try store.delete("Second")                 // the last one stays
        XCTAssertEqual(store.names(), ["Second"])
    }

    func testNameChecks() throws {
        try setEnabled([])
        let store = library.profiles
        XCTAssertNotNil(store.check(""))
        XCTAssertNotNil(store.check(".hidden"))
        XCTAssertNotNil(store.check("a/b"))
        XCTAssertNotNil(store.check("default"))
        XCTAssertNil(store.check("default", except: "Default"))
        XCTAssertNil(store.check("Original look"))
    }

    /// A broken profile file doesn't replace the mod list.
    func testBrokenProfileDoesNotSwitch() throws {
        try setEnabled(["A"])
        let store = library.profiles
        try Data("not xml".utf8).write(to: store.url(of: "Broken"))
        XCTAssertThrowsError(try store.switchTo("Broken"))
        XCTAssertEqual(store.active, "Default")
        XCTAssertEqual(enabled(), ["A"])
    }
}
