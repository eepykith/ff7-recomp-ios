import SwiftUI
import XCTest
@testable import FF7Recomp

final class TrayTurnsTests: XCTestCase {
    func testRisesAtOnceAndDropsAfterAMoment() {
        var t = TrayTurns()
        XCTAssertFalse(t.up(choosing: false, auto: false, now: 0))
        XCTAssertTrue(t.up(choosing: true, auto: false, now: 1))
        XCTAssertTrue(t.up(choosing: false, auto: false, now: 2))
        XCTAssertTrue(t.up(choosing: false, auto: false, now: 2.3))
        XCTAssertFalse(t.up(choosing: false, auto: false, now: 2.4))
    }

    /// The window closes for a few frames, or the next member's turn follows: no drop, and the
    /// wait starts over.
    func testAShortGapDoesNotDropIt() {
        var t = TrayTurns()
        XCTAssertTrue(t.up(choosing: true, auto: false, now: 0))
        XCTAssertTrue(t.up(choosing: false, auto: false, now: 1))
        XCTAssertTrue(t.up(choosing: true, auto: false, now: 1.2))
        XCTAssertTrue(t.up(choosing: false, auto: false, now: 1.4))
        XCTAssertTrue(t.up(choosing: false, auto: false, now: 1.6))
        XCTAssertFalse(t.up(choosing: false, auto: false, now: 1.8))
    }

    /// Put away with its handle: back on the next turn, or with auto battle once that is off again.
    func testPutAway() {
        var t = TrayPutAway()
        XCTAssertTrue(t.comesBack(who: 0, auto: false))
        XCTAssertFalse(t.comesBack(who: 0, auto: false))      // the same turn
        XCTAssertFalse(t.comesBack(who: nil, auto: false))
        XCTAssertTrue(t.comesBack(who: 0, auto: false))       // the next one
        XCTAssertTrue(t.comesBack(who: 0, auto: true))        // switched on
        for who in [0, nil, 1, nil, 2, 0] as [Int?] { XCTAssertFalse(t.comesBack(who: who, auto: true)) }
        XCTAssertFalse(t.comesBack(who: 0, auto: false))      // off in the middle of a turn
        XCTAssertTrue(t.comesBack(who: 1, auto: false))
    }

    /// What auto battle chose, from the core's snapshot, and whom it is for in words.
    func testAutoPicks() throws {
        func state(_ picks: String, enemies: String) throws -> CompanionSnapshot {
            try JSONDecoder().decode(CompanionSnapshot.self, from: Data("""
            {"party":[{"name":"Cloud"},{"name":"Aerith"},{"name":"Tifa"}],"enemies":[\(enemies)],"bm":{"st":-1,"who":0\(picks)}}
            """.utf8))
        }
        let two = "{\"slot\":1,\"name\":\"Grunt\",\"hp\":10,\"mhp\":10},{\"slot\":2,\"name\":\"Grunt\",\"hp\":10,\"mhp\":10}"
        XCTAssertEqual(try state("", enemies: two).bm.picks, [])
        let s = try state(",\"pick\":[{\"who\":0,\"to\":2,\"n\":\"Cure2\"},{\"who\":2,\"to\":5,\"n\":\"Attack\"}]", enemies: two)
        XCTAssertEqual(s.bm.picks.map(\.n), ["Cure2", "Attack"])
        XCTAssertEqual(s.bm.picks.map { AutoPicks.target($0, s) }, ["Tifa", "Grunt B"])
        let to = { (who: Int, to: Int, s: CompanionSnapshot) in AutoPicks.target(.init(who: who, to: to, n: "x"), s) }
        XCTAssertEqual(to(1, 1, s), "Self"); XCTAssertEqual(to(1, -1, s), "Party"); XCTAssertEqual(to(1, -2, s), "All enemies")
        let none = try state("", enemies: "{\"slot\":1,\"name\":\"Grunt\",\"hp\":10,\"mhp\":10}")
        XCTAssertEqual(to(1, -2, none), "Grunt"); XCTAssertNil(to(1, 5, none)); XCTAssertNil(to(1, -4, s))
    }

    /// Auto battle's own turns are over before it would rise; one left to the player raises it.
    func testAutoBattle() {
        var t = TrayTurns()
        XCTAssertFalse(t.up(choosing: true, auto: true, now: 0))
        XCTAssertFalse(t.up(choosing: true, auto: true, now: 0.8))
        XCTAssertFalse(t.up(choosing: false, auto: true, now: 0.9))
        XCTAssertFalse(t.up(choosing: true, auto: true, now: 5))
        XCTAssertTrue(t.up(choosing: true, auto: true, now: 6.3))
    }
}

final class PanelWindowsTests: XCTestCase {
    /// The game's windows go only while the panel shows what they do.
    func testHiddenOnlyWhileThePanelShowsTheSame() {
        for choosing in [false, true] {
            XCTAssertTrue(PanelWindows.hidden(tab: .auto, guideOpen: false, choosing: choosing))
            XCTAssertEqual(PanelWindows.hidden(tab: .enemies, guideOpen: false, choosing: choosing), !choosing)
            for tab in PanelTab.allCases where tab != .auto && tab != .enemies {
                XCTAssertFalse(PanelWindows.hidden(tab: tab, guideOpen: false, choosing: choosing))
            }
            for tab in PanelTab.allCases {
                XCTAssertFalse(PanelWindows.hidden(tab: tab, guideOpen: true, choosing: choosing))
            }
        }
    }

    /// Barrier and MBarrier: 254 is a full bar; a member without either has no such keys.
    func testBarriers() throws {
        func member(_ more: String) throws -> CompanionSnapshot.Member {
            try JSONDecoder().decode(CompanionSnapshot.Member.self, from: Data("{\"name\":\"Cloud\"\(more)}".utf8))
        }
        let none = try member("")
        XCTAssertFalse(BarrierBars.up(none))
        let one = try member(",\"bar\":254,\"mbar\":0")
        XCTAssertEqual(one.barrier, 1); XCTAssertEqual(one.mbarrier, 0)
        XCTAssertTrue(BarrierBars.up(one))
        let both = try member(",\"bar\":127,\"mbar\":510")
        XCTAssertEqual(both.barrier, 0.5); XCTAssertEqual(both.mbarrier, 1)
    }
}

final class PartyRowTests: XCTestCase {
    private func row(_ w: CGFloat, _ h: CGFloat, _ safe: EdgeInsets, side: PlayLayout.PanelSide? = .right, padHidden: Bool = false,
                     move: [PadElement: PadAdjust] = [:]) -> (PlayLayout, [PadItem], CGRect?) {
        let l = PlayLayout(size: CGSize(width: w, height: h), safe: safe, padHidden: padHidden, aspect: 16.0 / 9.0, sideBySide: side)
        let pad = l.padItems(shown: Set(PadElement.allCases), adjust: move)
        return (l, pad, l.partyRow(safe: safe, pad: pad))
    }
    private let duoOuter = EdgeInsets(top: 0, leading: 84, bottom: 0, trailing: 0)
    private let phone = EdgeInsets(top: 0, leading: 62, bottom: 20, trailing: 62)

    /// Under the picture, inside its width, clear of every button and of the screen's end.
    func testSmallPictures() {
        for (w, h, safe, hidden) in [(678, 466, duoOuter, false), (678, 466, duoOuter, true), (874, 402, phone, false),
                                     (844, 390, phone, false), (956, 440, phone, false), (956, 440, phone, true),
                                     (667, 375, EdgeInsets(), false)] as [(CGFloat, CGFloat, EdgeInsets, Bool)] {
            let (l, pad, r) = row(w, h, safe, padHidden: hidden)
            XCTAssertTrue(r != nil, "\(w)x\(h)")
            guard let r else { continue }
            XCTAssertTrue(r.minY >= l.picture.maxY && r.maxY <= h - safe.bottom, "\(w)x\(h)")
            XCTAssertTrue(r.minX >= l.picture.minX && r.maxX <= l.picture.maxX && r.width >= 195, "\(w)x\(h)")
            XCTAssertFalse(pad.contains { $0.frame.intersects(r) }, "\(w)x\(h)")
        }
    }

    /// The unfolded Duo's picture is large enough for the status over it; so is any other layout's.
    func testElsewhereOverThePicture() {
        XCTAssertTrue(row(951, 669, EdgeInsets()).2 == nil)
        XCTAssertTrue(row(669, 951, EdgeInsets()).2 == nil)
        XCTAssertTrue(row(874, 402, phone, side: nil).2 == nil)
    }

    /// A d-pad moved into the middle of the strip leaves no room for three.
    func testAMovedPad() {
        XCTAssertTrue(row(678, 466, duoOuter, move: [.dpad: PadAdjust(dx: 75, dy: -60)]).2 == nil)
    }
}

final class BattleHudTests: XCTestCase {
    private let picture = CGRect(x: 80, y: 0, width: 715, height: 402)
    private let list = CGRect(x: 90, y: 21, width: 123, height: 78)

    /// Under the game's box with a move's name, which ends 13.2 % down at most, also where the list
    /// is laid out in a part of the picture.
    func testUnderTheMoveBox() {
        XCTAssertGreaterThan(BattleHud.top(list: list, whole: picture), 402 * 0.132)
        let low = CGRect(x: 0, y: 99, width: 669, height: 376)          // the Duo upright, 16:9
        XCTAssertGreaterThan(BattleHud.top(list: list.offsetBy(dx: 0, dy: 99), whole: low), 99 + 376 * 0.132)
    }

    /// A 4:3 picture's box ends 11.3 % down: the list starts closer to it there. As before on a TV.
    func testCloserIn4to3() {
        let whole = CGRect(x: 29, y: 0, width: 892, height: 669)        // the Duo open, on its side
        let y = BattleHud.top(list: list, whole: whole, start: BattleHud.start(wide: false))
        XCTAssertGreaterThan(y, 669 * 0.113 + 4)
        XCTAssertLessThan(y, 669 * 0.13)
        XCTAssertEqual(BattleHud.start(wide: false, onTV: true), BattleHud.start(wide: true))
        XCTAssertLessThan(BattleHud.nameSize(whole), BattleHud.textSize(whole))
        XCTAssertEqual(BattleHud.nameSize(whole, onTV: true), BattleHud.textSize(whole))
    }

    /// A list that starts lower anyway (under a camera) stays there.
    func testNeverHigher() {
        XCTAssertEqual(BattleHud.top(list: list.offsetBy(dx: 0, dy: 100), whole: picture), 121)
    }

    /// Always show brings the pad back between turns: below L1 and Select on a phone.
    func testClearOfThePad() {
        for (w, h, safe) in [(874, 402, EdgeInsets(top: 0, leading: 62, bottom: 20, trailing: 62)),
                             (678, 466, EdgeInsets(top: 0, leading: 84, bottom: 0, trailing: 0)),
                             (667, 375, EdgeInsets())] as [(CGFloat, CGFloat, EdgeInsets)] {
            let l = PlayLayout(size: CGSize(width: w, height: h), safe: safe, aspect: 16.0 / 9.0)
            let pad = l.padItems(shown: Set(PadElement.allCases), adjust: [:]).map(\.frame)
            XCTAssertFalse(pad.isEmpty)
            var r = CGRect(x: l.picture.minX + 10, y: l.picture.minY + 20, width: 123, height: 78)
            r.origin.y = BattleHud.top(list: r, whole: l.picture, pad: pad)
            XCTAssertFalse(pad.contains { $0.intersects(r) }, "\(w)x\(h)")
            XCTAssertLessThan(r.maxY, l.picture.maxY)
        }
    }

    /// A button moved to where the list can't get under it doesn't push it down the picture.
    func testAMovedButtonIsLeftBe() {
        let y = BattleHud.top(list: list, whole: picture, pad: [CGRect(x: 90, y: 60, width: 150, height: 250)])
        XCTAssertEqual(y, BattleHud.top(list: list, whole: picture))
    }
}

final class StartAloneTests: XCTestCase {
    private let all = Set(PadElement.allCases)

    /// With the battle tray up Start stays, where the pad has it and above the tray.
    func testAboveTheTray() {
        for (w, h, safe) in [(874, 402, EdgeInsets(top: 0, leading: 62, bottom: 20, trailing: 62)),
                             (678, 466, EdgeInsets(top: 0, leading: 84, bottom: 0, trailing: 0)),
                             (951, 669, EdgeInsets()), (667, 375, EdgeInsets())] as [(CGFloat, CGFloat, EdgeInsets)] {
            let l = PlayLayout(size: CGSize(width: w, height: h), safe: safe, aspect: 16.0 / 9.0)
            let tray = l.picture.minY + l.picture.height * 342 / 480
            let start = l.startAlone(shown: all, adjust: [:], above: tray)
            XCTAssertEqual(start, l.padItems(shown: [.start], adjust: [:]), "\(w)x\(h)")
            XCTAssertEqual(start.count, 1)
            XCTAssertLessThan(start[0].frame.maxY, tray)
            // the player's own place for it, but not under the tray
            let near = [PadElement.start: PadAdjust(dx: -40)], low = [PadElement.start: PadAdjust(dy: h)]
            XCTAssertEqual(l.startAlone(shown: all, adjust: near, above: tray), l.padItems(shown: [.start], adjust: near))
            XCTAssertEqual(l.startAlone(shown: all, adjust: low, above: tray), start)
        }
    }

    /// In battle nothing covers the game's box with a move's name, on any screen and picture shape:
    /// not Start, Run or the guide, nor each other, nor the tray; and what is clear of it stays put.
    func testClearOfTheNameBox() {
        let screens: [(CGFloat, CGFloat, EdgeInsets)] = [
            (678, 466, EdgeInsets(top: 0, leading: 84, bottom: 0, trailing: 0)), (678, 466, EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 84)),
            (951, 669, EdgeInsets()), (844, 390, EdgeInsets(top: 0, leading: 47, bottom: 21, trailing: 47)),
            (874, 402, EdgeInsets(top: 0, leading: 62, bottom: 20, trailing: 62)), (956, 440, EdgeInsets(top: 0, leading: 62, bottom: 20, trailing: 62)),
            (667, 375, EdgeInsets()), (1133, 744, EdgeInsets(top: 24, leading: 0, bottom: 20, trailing: 0)),
            (1180, 820, EdgeInsets(top: 24, leading: 0, bottom: 20, trailing: 0)), (1376, 1032, EdgeInsets(top: 24, leading: 0, bottom: 20, trailing: 0))]
        for (w, h, safe) in screens {
            for (aspect, fill) in [(16.0 / 9.0, false), (16.0 / 9.0, true), (4.0 / 3.0, false)] as [(CGFloat, Bool)] {
                let what = "\(w)x\(h) \(aspect) \(fill)"
                let l = PlayLayout(size: CGSize(width: w, height: h), safe: safe, aspect: aspect)
                let drawn = fill ? CGRect(x: 0, y: 0, width: w, height: h) : l.picture
                let box = l.nameBox(in: drawn), tray = drawn.minY + drawn.height * 342 / 480
                let screen = CGRect(x: 0, y: 0, width: w, height: h)
                let quit = l.topFrame(CGPoint(x: l.quitX, y: l.quitY + l.topSide / 2))
                let was = l.topButtons(), top = l.topButtons(box: box)
                for a in [[:], [.start: PadAdjust(dx: -40)], [.start: PadAdjust(scale: 1.4)], [.start: PadAdjust(dy: h)]] as [[PadElement: PadAdjust]] {
                    let start = l.startAlone(shown: all, adjust: a, above: tray, box: box)
                    XCTAssertEqual(start.count, 1, what)
                    let frames = [box, quit, l.topFrame(top.guide), l.topFrame(top.run), start[0].frame]
                    for i in frames.indices {
                        for j in frames.indices where j > i { XCTAssertFalse(frames[i].intersects(frames[j]), "\(what) \(a): \(i) on \(j)") }
                        XCTAssertTrue(screen.contains(frames[i]), "\(what) \(a): \(i) off the screen")
                    }
                    XCTAssertLessThanOrEqual(start[0].frame.maxY, tray, what)
                    let own = l.startAlone(shown: all, adjust: a, above: tray)
                    if !frames.dropLast().contains(where: { $0.intersects(own[0].frame) }) { XCTAssertEqual(start, own, what) }
                }
                // nor the side tray's grab handle, on either side (GameHostView)
                let clear = w < h * 1.6 ? 0 : safe.trailing
                let buttons = [l.topFrame(top.guide), l.topFrame(top.run), l.startAlone(shown: all, adjust: [:], above: tray, box: box)[0].frame]
                let handle = PlayLayout.handleFrame(x: w - 28 - clear, height: tray - 4, buttons: buttons)
                for f in buttons { XCTAssertFalse(handle.intersects(f), "\(what): \(f) under the handle \(handle)") }
                XCTAssertLessThan(handle.maxY, tray, what)
                // on the left there is nothing to keep clear of
                let left = w < h * 1.6 ? 0 : safe.leading
                XCTAssertEqual(PlayLayout.handleFrame(x: left, height: tray - 4, buttons: buttons).minY, (tray - 100) / 2, what)
                if !l.topFrame(was.guide).intersects(box) { XCTAssertEqual(top.guide, was.guide, what) }
                if !l.topFrame(was.run).intersects(box) { XCTAssertEqual(top.run, was.run, what) }
            }
        }
        // the iPhone Duo's outer screen: as measured in the game (16:9, stretched, 4:3)
        let duo = CGSize(width: 678, height: 466)
        let wide = PlayLayout(size: duo, safe: EdgeInsets(), aspect: 16.0 / 9.0)
        let r1 = wide.padItems(shown: [.r1], adjust: [:])[0]
        XCTAssertEqual(wide.startAlone(shown: all, adjust: [:], above: 313, box: wide.nameBox(in: wide.picture))[0].center, r1.center)
        XCTAssertTrue(wide.nameBox(in: wide.picture).contains(CGRect(x: 111.5, y: 56, width: 454.5, height: 35.5)))
        XCTAssertTrue(wide.nameBox(in: CGRect(origin: .zero, size: duo)).contains(CGRect(x: 111.5, y: 16, width: 454.5, height: 44)))
        let old = PlayLayout(size: duo, safe: EdgeInsets(), aspect: 4.0 / 3.0)
        XCTAssertTrue(old.nameBox(in: old.picture).contains(CGRect(x: 60, y: 16, width: 557, height: 44)))
    }

    /// Switched off in Buttons shown, or with the pad hidden for a controller: no Start.
    func testNotWhenHidden() {
        let size = CGSize(width: 874, height: 402)
        let l = PlayLayout(size: size, safe: EdgeInsets(), aspect: 16.0 / 9.0)
        XCTAssertTrue(l.startAlone(shown: all.subtracting([.start]), adjust: [:], above: 300).isEmpty)
        let c = PlayLayout(size: size, safe: EdgeInsets(), padHidden: true, aspect: 16.0 / 9.0)
        XCTAssertTrue(c.startAlone(shown: all, adjust: [:], above: 300).isEmpty)
    }

    /// The enemies an attack can't get to; older cores don't send them.
    func testOutOfReach() throws {
        func target(_ json: String) throws -> BattleMenuState.Target { try JSONDecoder().decode(BattleMenuState.Target.self, from: Data(json.utf8)) }
        let t = try target(#"{"cur":4,"mode":0,"mask":55,"flags":3,"far":32}"#)
        XCTAssertFalse(t.outOfReach(4))
        XCTAssertTrue(t.outOfReach(5))
        XCTAssertFalse(try target(#"{"cur":4,"mode":0,"mask":55,"flags":3}"#).outOfReach(5))
        let e = try JSONDecoder().decode(CompanionSnapshot.Enemy.self, from: Data(#"{"slot":2}"#.utf8))
        XCTAssertEqual(BattleMenuView.badge(e, 0, t)?.0, "Can't reach")
    }

    /// Auto battle's reason comes with its choices only, and older cores send none.
    func testReasons() throws {
        let bm = try JSONDecoder().decode(BattleMenuState.self, from: Data(#"{"st":-1,"who":-1,"pick":[{"who":0,"to":-4,"n":"Defend","why":"can't reach"},{"who":1,"to":4,"n":"Attack"}]}"#.utf8))
        XCTAssertEqual(bm.picks.map(\.why), ["can't reach", nil])
    }

    /// Items: bosses and mini-bosses, and the last three kept, until something else is chosen.
    func testItems() throws {
        XCTAssertEqual(AutoItems.allCases.map(\.command), [20, 21, 22])
        let d = try XCTUnwrap(UserDefaults(suiteName: "auto-items")); d.removePersistentDomain(forName: "auto-items")
        XCTAssertEqual(AutoItems.saved(in: d), .bosses)
        XCTAssertEqual(AutoItems.keep(in: d), 3)
        d.set(0, forKey: AutoItems.key); XCTAssertEqual(AutoItems.saved(in: d), .never)
        d.set(0, forKey: AutoItems.keepKey); XCTAssertEqual(AutoItems.keep(in: d), 0)
        d.set(500, forKey: AutoItems.keepKey); XCTAssertEqual(AutoItems.keep(in: d), 99)
        XCTAssertEqual([-1, 0, 3, 99, 100].map(AutoItems.keepCommand), [200, 200, 203, 299, 299])
        XCTAssertTrue(AutoItems.any.detail(keep: 0).contains("use up all"))
        XCTAssertTrue(AutoItems.bosses.detail(keep: 12).contains("last 12 of each"))
        XCTAssertTrue([AutoItems.bosses, .any].allSatisfy { $0.detail(keep: 3).contains("Attack only uses none") })
        XCTAssertEqual(try JSONDecoder().decode(CompanionSnapshot.self, from: Data(#"{"stance":2,"items":2}"#.utf8)).items, .any)
        XCTAssertNil(try JSONDecoder().decode(CompanionSnapshot.self, from: Data(#"{"stance":2}"#.utf8)).items)
    }

    /// A character's own stance goes before the party's.
    func testOwnStances() throws {
        let s = try JSONDecoder().decode(CompanionSnapshot.self, from: Data(#"{"stance":2,"party":[{"name":"Cloud","id":0,"own":1},{"name":"Aerith","id":3,"own":-1},{"name":"Tifa","id":2}]}"#.utf8))
        XCTAssertEqual(s.party.map { s.stance(of: $0) }, [.aggressive, .balanced, .balanced])
        XCTAssertNil(s.sharedStance)
        XCTAssertEqual(s.stanceTitle, "Mixed")
        XCTAssertEqual(AutoStance.command(.defensive, for: 3), 127)
        XCTAssertEqual(AutoStance.command(nil, for: 8), 171)
        let auto = try JSONDecoder().decode(CompanionSnapshot.self, from: Data(#"{"stance":4,"party":[{"name":"Cloud","id":0,"own":1},{"name":"Aerith","id":3,"now":2}]}"#.utf8))
        XCTAssertEqual(auto.autoNow, ["Aerith: Balanced"])
        let d = try XCTUnwrap(UserDefaults(suiteName: "own-stances")); d.removePersistentDomain(forName: "own-stances")
        XCTAssertNil(AutoStance.own(0, in: d))
        AutoStance.save(.attackOnly, for: 0, in: d); XCTAssertEqual(AutoStance.own(0, in: d), .attackOnly)
        AutoStance.save(nil, for: 0, in: d); XCTAssertNil(AutoStance.own(0, in: d))
    }
}

/// The side tray's round button.
final class TrayButtonTests: XCTestCase {
    private let screens: [(CGFloat, CGFloat, EdgeInsets)] = [
        (678, 466, EdgeInsets(top: 0, leading: 84, bottom: 0, trailing: 0)), (678, 466, EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 84)),
        (951, 669, EdgeInsets()), (874, 402, EdgeInsets(top: 0, leading: 62, bottom: 20, trailing: 62)), (667, 375, EdgeInsets()),
        (1180, 820, EdgeInsets(top: 24, leading: 0, bottom: 20, trailing: 0))]

    /// As it comes it is clear of the pad, and of the battle tray.
    func testAsItComes() {
        for (w, h, safe) in screens {
            for aspect in [16.0 / 9.0, 4.0 / 3.0] as [CGFloat] {
                let l = PlayLayout(size: CGSize(width: w, height: h), safe: safe, aspect: aspect)
                let pad = l.padItems(shown: Set(PadElement.allCases), adjust: [:]).map(\.frame)
                for right in [false, true] {
                    let b = l.trayButton(safe: safe, right: right, adjust: nil)
                    XCTAssertEqual(b, l.trayButtonBase(safe: safe, right: right), "\(w)x\(h)")
                    XCTAssertFalse(pad.contains { $0.intersects(b.frame) }, "\(w)x\(h) \(right)")
                    XCTAssertLessThan(b.frame.maxY, l.picture.minY + l.picture.height * 342 / 480, "\(w)x\(h)")
                }
            }
        }
    }

    /// Wherever the player puts it, it stays on the screen and above the battle tray, and never covers
    /// quit, the guide, Run, or in battle Start and the box with a move's name.
    func testAnywhere() {
        for (w, h, safe) in screens {
            let l = PlayLayout(size: CGSize(width: w, height: h), safe: safe, aspect: 16.0 / 9.0)
            let box = l.nameBox(in: l.picture), limit = l.picture.minY + l.picture.height * 342 / 480 - 4
            for battle in [false, true] {
                let top = l.topButtons(box: battle ? box : nil)
                let start = battle ? l.startAlone(shown: [.start], adjust: [:], above: limit, box: box).map(\.frame) + [box] : []
                let taken = [l.topFrame(CGPoint(x: l.quitX, y: l.quitY + l.topSide / 2)), l.topFrame(top.guide), l.topFrame(top.run)] + start
                for right in [false, true] {
                    for scale in [0.6, 1, 1.6] as [CGFloat] {
                        for x in stride(from: -w, through: w, by: 23) {
                            for y in stride(from: -h, through: h, by: 23) {
                                let b = l.trayButton(safe: safe, right: right, adjust: PadAdjust(dx: x, dy: y, scale: scale),
                                                     above: battle ? limit : nil, box: battle ? box : nil, buttons: start).frame
                                let what = "\(w)x\(h) \(battle) \(right) \(scale) \(x),\(y): \(b)"
                                if !CGRect(x: 0, y: 0, width: w, height: battle ? limit : h).insetBy(dx: -0.01, dy: -0.01).contains(b) { return XCTFail(what) }
                                if taken.contains(where: { $0.intersects(b) }) { return XCTFail(what) }
                            }
                        }
                    }
                }
            }
        }
    }

    /// The other side of the screen mirrors it; the pad's own parts and lists don't know it.
    func testMirroredAndApart() {
        let l = PlayLayout(size: CGSize(width: 951, height: 669), safe: EdgeInsets(), aspect: 4.0 / 3.0)
        let a = PadAdjust(dx: 120, dy: 30)
        let left = l.trayButton(safe: EdgeInsets(), right: false, adjust: a), right = l.trayButton(safe: EdgeInsets(), right: true, adjust: a)
        XCTAssertEqual(left.center.x, 951 - right.center.x, accuracy: 0.01)
        XCTAssertEqual(left.center.y, right.center.y)
        XCTAssertFalse(PadElement.allCases.contains(.tray))
        XCTAssertEqual(PadSettings.layouts(PadSettings.json(["951x669": [.tray: a]])), ["951x669": [.tray: a]])
    }
}
