import XCTest
@testable import FF7Recomp

final class WorldPlacesTests: XCTestCase {
    private var defaults: UserDefaults!
    private let suite = "ff7.tests.worldplaces"

    override func setUp() {
        defaults = UserDefaults(suiteName: suite)
        defaults.removePersistentDomain(forName: suite)
    }

    override func tearDown() { defaults.removePersistentDomain(forName: suite) }

    private func state(gm: Int = 0, time: Int = 0, field: String? = nil, been: [String] = []) -> CompanionSnapshot {
        var s = CompanionSnapshot()
        s.gm = gm; s.time = time; s.been = been
        if let field { s.map = .init(rev: 1, id: field) }
        return s
    }

    private func decode(_ json: String) throws -> CompanionSnapshot {
        try JSONDecoder().decode(CompanionSnapshot.self, from: Data(json.utf8))
    }

    // MARK: the snapshot

    func testNewKeys() throws {
        let s = try decode(#"{"ready":1,"wx":5,"wz":6,"wt":2,"been":["kalm","farm"],"akey":1,"auto":1,"map":{"rev":3,"id":"elm"}}"#)
        XCTAssertEqual([s.wt, s.akey, s.auto], [2, 1, 1])
        XCTAssertEqual(s.been, ["kalm", "farm"])
        XCTAssertEqual(s.map?.id, "elm")
        XCTAssertNil(s.stance)      // an engine without stances
        XCTAssertEqual(try decode(#"{"ready":1,"stance":2}"#).stance, .balanced)
        XCTAssertNil(try decode(#"{"ready":1,"stance":9}"#).stance)
    }

    /// An older engine's snapshot, and one with something unexpected in the new keys: the rest is read.
    func testMissingOrOddKeys() throws {
        for json in [#"{"ready":1,"gil":7}"#, #"{"ready":1,"gil":7,"wt":"x","been":3,"akey":[],"auto":"on"}"#] {
            let s = try decode(json)
            XCTAssertEqual([s.ready, s.gil, s.wt, s.auto], [1, 7, 0, 0])
            XCTAssertEqual(s.been, [])
            XCTAssertNil(s.akey)
        }
    }

    /// In the snowstorm the position is that map's own.
    func testTheSnowstormIsOnTheGreatGlacier() throws {
        let glacier = try XCTUnwrap(WorldPlaces.of("glacier"))
        let s = try decode(#"{"wx":100,"wz":200,"wt":3}"#)
        XCTAssertEqual(s.you?.x, glacier.x)
        XCTAssertEqual(s.you?.z, glacier.z)
        XCTAssertEqual(try decode(#"{"wx":100,"wz":200,"wt":2}"#).you?.x, 100)
    }

    /// The area map's story marker (kind 13): read as a mark, hidden while its index is in the live "off".
    func testAreaMapStoryMark() {
        let m = AreaMapModel()
        m.read(Data(#"{"rev":4,"name":"Reactor","lv":[0,1],"levels":[[0,9],[900,909]],"s":[[0,0,0,0,9,0,9,9,""],[13,0,5,6,0,0,""]]}"#.utf8), map: 4)
        XCTAssertEqual(m.marks.map(\.kind), [13])
        XCTAssertEqual([m.marks[0].x, m.marks[0].z], [5, 6])
        XCTAssertEqual([m.marks[0].index, m.marks[0].group], [1, 1])
        var s = CompanionSnapshot()
        s.mode = "field"
        s.map = .init(rev: 4, off: [1])
        m.note(s)
        XCTAssertTrue(m.off.contains(m.marks[0].index))
        s.map = .init(rev: 4)
        m.note(s)
        XCTAssertFalse(m.off.contains(m.marks[0].index))
    }

    // MARK: been

    func testBeenByTheStory() {
        let v = WorldVisits(defaults)
        XCTAssertEqual(v.been(state(gm: -1)), [])
        XCTAssertEqual(v.been(state(gm: 343)), ["midgar"])
        XCTAssertEqual(v.been(state(gm: 344)), ["midgar", "kalm"])
        XCTAssertFalse(v.been(state(gm: 1999)).contains("wutai"))       // optional: never by the story
    }

    func testBeenByTheSave() {
        XCTAssertEqual(WorldVisits(defaults).been(state(gm: 0, been: ["wutai", "farm"])), ["midgar", "wutai", "farm"])
    }

    func testVisitsAreKeptWithThePlayTime() {
        let v = WorldVisits(defaults)
        v.visit(state(gm: 500, time: 1000, field: "uutai1"))
        XCTAssertTrue(v.been(state(gm: 500, time: 1000)).contains("wutai"))
        // a game with less time on its clock hasn't been there
        XCTAssertFalse(v.been(state(gm: 500, time: 999)).contains("wutai"))
        // kept for the next start, and the earliest visit counts
        let again = WorldVisits(defaults)
        XCTAssertTrue(again.been(state(gm: 500, time: 2000)).contains("wutai"))
        again.visit(state(gm: 500, time: 3000, field: "uutai2"))
        XCTAssertTrue(again.been(state(gm: 500, time: 1500)).contains("wutai"))
        again.visit(state(gm: 500, time: 600, field: "uutai2"))         // an older save, in the same field
        XCTAssertTrue(again.been(state(gm: 500, time: 700)).contains("wutai"))
    }

    /// Cloud tells of Nibelheim in Kalm; nobody goes there then. Nor does Midgar's stretch count.
    func testStoriesToldAreNoVisits() {
        for (gm, counts) in [(340, false), (341, true), (352, true), (353, false), (384, false), (385, true)] {
            defaults.removePersistentDomain(forName: suite)
            let v = WorldVisits(defaults)
            v.visit(state(gm: gm, time: 10, field: "niv_w"))
            XCTAssertEqual(v.been(state(gm: gm, time: 10)).contains("nibel"), counts, "\(gm)")
        }
    }

    func testFields() throws {
        let icicle = try XCTUnwrap(WorldPlaces.of("icicle"))
        XCTAssertTrue(icicle.contains(field: "snow"))
        XCTAssertFalse(icicle.contains(field: "snow2"))
        XCTAssertTrue(icicle.contains(field: "snmin1"))
        XCTAssertFalse(try XCTUnwrap(WorldPlaces.of("temple")).contains(field: "jtemplb"))
        XCTAssertFalse(try XCTUnwrap(WorldPlaces.of("midgar")).contains(field: "md1stin"))
    }

    // MARK: next

    func testNextAtTheBoundaries() {
        let expected: [(Int, [String])] = [
            (-1, []), (0, []), (340, []), (341, ["kalm"]), (343, ["kalm"]), (344, []), (384, []), (385, ["farm"]), (386, ["farm"]),
            (387, ["junon"]), (408, ["junon"]), (409, []), (414, []), (415, ["mtcorel"]), (421, ["mtcorel"]), (422, ["ncorel"]),
            (468, ["ncorel"]), (469, ["cosmo"]), (522, ["cosmo"]), (523, ["nibel"]), (534, ["nibel"]), (535, ["rocket"]),
            (556, ["rocket"]), (557, ["ncorel"]), (603, ["ncorel"]), (604, ["temple"]), (640, ["temple"]), (641, ["bone"]),
            (651, ["bone"]), (652, ["capital"]), (676, ["capital"]), (677, ["icicle"]), (769, ["icicle"]), (770, []), (1021, []),
            (1022, ["mideel"]), (1105, ["mideel"]), (1106, ["mtcorel", "condor"]), (1115, ["mtcorel", "condor"]), (1116, ["mideel"]),
            (1196, ["mideel"]), (1197, ["junon"]), (1298, ["junon"]), (1299, ["rocket"]), (1317, ["rocket"]), (1318, ["cosmo"]),
            (1390, ["cosmo"]), (1391, ["capital"]), (1392, ["key"]), (1395, ["key"]), (1396, ["capital"]), (1399, ["capital"]),
            (1400, ["midgar"]), (1611, ["midgar"]), (1612, ["crater"]), (1999, ["crater"]),
        ]
        for (gm, keys) in expected {
            XCTAssertEqual(WorldPlaces.next(gm: gm, been: [], hasAncientsKey: false), keys, "\(gm)")
            for k in keys { XCTAssertNotNil(WorldPlaces.of(k), k) }
        }
        XCTAssertEqual(WorldPlaces.next(gm: 385, been: ["farm"], hasAncientsKey: false), ["mythril"])
        XCTAssertEqual(WorldPlaces.next(gm: 523, been: ["nibel"], hasAncientsKey: false), ["rocket"])
    }

    func testTheKeyToTheAncients() {
        var s = state(gm: 1392)
        XCTAssertEqual(WorldPlaces.next(s, been: []), ["capital"])      // the engine doesn't say
        s.akey = 0
        XCTAssertEqual(WorldPlaces.next(s, been: []), ["key"])
        s.akey = 1
        XCTAssertEqual(WorldPlaces.next(s, been: []), ["capital"])
    }

    func testShown() throws {
        let gelnika = try XCTUnwrap(WorldPlaces.of("gelnika")), kalm = try XCTUnwrap(WorldPlaces.of("kalm"))
        XCTAssertFalse(WorldPlaces.shown(gelnika, sea: false, gm: 1298))
        XCTAssertTrue(WorldPlaces.shown(gelnika, sea: false, gm: 1299))
        XCTAssertTrue(WorldPlaces.shown(gelnika, sea: true, gm: 1200))
        XCTAssertTrue(WorldPlaces.shown(kalm, sea: false, gm: 0))
        XCTAssertFalse(WorldPlaces.shown(kalm, sea: true, gm: 1999))
        XCTAssertFalse(WorldPlaces.shown(try XCTUnwrap(WorldPlaces.of("key")), sea: true, gm: 1392))
    }

    // MARK: on the screen

    func testStoryMarkPointsTheWay() {
        let size = CGSize(width: 300, height: 200)
        let here = WorldPlaces.storyMark(CGPoint(x: 100, y: 90), in: size)
        XCTAssertTrue(here.here)
        XCTAssertEqual(here.at.x, 100)
        for (p, angle) in [(CGPoint(x: 900, y: 100), CGFloat(0)), (CGPoint(x: -900, y: 100), .pi),
                           (CGPoint(x: 150, y: 900), .pi / 2), (CGPoint(x: 150, y: -900), -.pi / 2)] {
            let m = WorldPlaces.storyMark(p, in: size)
            XCTAssertFalse(m.here)
            XCTAssertEqual(m.angle, angle, accuracy: 0.001)
            XCTAssertTrue(CGRect(origin: .zero, size: size).contains(m.box), "\(m.box)")
        }
        // under the legend it would not be seen
        XCTAssertFalse(WorldPlaces.storyMark(CGPoint(x: 20, y: 190), in: size, covered: [CGRect(x: 0, y: 170, width: 100, height: 30)]).here)
        // a very low panel
        XCTAssertFalse(WorldPlaces.storyMark(CGPoint(x: 900, y: 10), in: CGSize(width: 100, height: 30)).at.y.isNaN)
    }

    /// Whole world and close-ups, on panels from small to an iPad's: no name on another, on a mark,
    /// on what must stay free or outside the map.
    @MainActor
    func testNamesNeverOverlap() {
        let all = WorldPlaces.all
        let world = CGRect(x: 0.05 * CGFloat(WorldMap.worldW), y: 0.03 * CGFloat(WorldMap.worldH),
                           width: 0.905 * CGFloat(WorldMap.worldW), height: 0.945 * CGFloat(WorldMap.worldH))
        var views = [(world, CGFloat(10), CGFloat(3.2))]
        for p in all { views.append((CGRect(x: CGFloat(p.x) - 28672, y: CGFloat(p.z) - 18000, width: 57344, height: 36000), 12, 4.5)) }
        var most = 0
        for size in [CGSize(width: 200, height: 120), CGSize(width: 300, height: 243), CGSize(width: 420, height: 300), CGSize(width: 800, height: 640)] {
            let box = CGRect(origin: .zero, size: size).insetBy(dx: 2, dy: 2)
            let busy = [CGRect(x: size.width - 110, y: 0, width: 110, height: 34), CGRect(x: 0, y: size.height - 34, width: 120, height: 34)]
            for (view, font, r) in views {
                let at = all.map { CGPoint(x: (CGFloat($0.x) - view.minX) * size.width / view.width, y: (CGFloat($0.z) - view.minY) * size.height / view.height) }
                let shown = all.map { WorldPlaces.shown($0, sea: false, gm: 1999) }
                let sizes = all.map { $0.name.isEmpty ? .zero : CGSize(width: WorldPlaces.width($0.name, font) + 6, height: font + 4) }
                let names = WorldPlaces.names(at: at, sizes: sizes, r: r, box: box, busy: busy, shown: shown, named: all.map { _ in true })
                most = max(most, names.compactMap { $0 }.count)
                for (i, q) in names.enumerated() {
                    guard let q else { continue }
                    XCTAssertTrue(box.contains(q))
                    XCTAssertFalse(busy.contains { $0.intersects(q) })
                    for (j, other) in names.enumerated() where j > i {
                        if let other { XCTAssertFalse(q.intersects(other), "\(all[i].name) and \(all[j].name)") }
                    }
                    for j in all.indices where shown[j] && box.contains(at[j]) {
                        let mark = CGRect(x: at[j].x - r, y: at[j].y - r, width: 2 * r, height: 2 * r).insetBy(dx: 0.01, dy: 0.01)
                        XCTAssertFalse(q.intersects(mark), "\(all[i].name) on \(all[j].key)")
                    }
                }
            }
        }
        XCTAssertGreaterThan(most, 25)      // an iPad has room for nearly all
    }

    func testOnlyVisitedPlacesAreNamed() {
        let all = WorldPlaces.all
        let at = all.indices.map { CGPoint(x: 100, y: CGFloat($0) * 40 + 20) }
        let names = WorldPlaces.names(at: at, sizes: all.map { _ in CGSize(width: 50, height: 14) }, r: 3,
                                      box: CGRect(x: 0, y: 0, width: 400, height: 4000), busy: [],
                                      shown: all.map { _ in true }, named: all.map { $0.key == "kalm" })
        XCTAssertEqual(names.compactMap { $0 }.count, 1)
        XCTAssertNotNil(names[all.firstIndex { $0.key == "kalm" }!])
    }
}
