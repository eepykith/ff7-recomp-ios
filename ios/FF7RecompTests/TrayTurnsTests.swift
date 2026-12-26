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

    /// Switched off in Buttons shown, or with the pad hidden for a controller: no Start.
    func testNotWhenHidden() {
        let size = CGSize(width: 874, height: 402)
        let l = PlayLayout(size: size, safe: EdgeInsets(), aspect: 16.0 / 9.0)
        XCTAssertTrue(l.startAlone(shown: all.subtracting([.start]), adjust: [:], above: 300).isEmpty)
        let c = PlayLayout(size: size, safe: EdgeInsets(), padHidden: true, aspect: 16.0 / 9.0)
        XCTAssertTrue(c.startAlone(shown: all, adjust: [:], above: 300).isEmpty)
    }
}
