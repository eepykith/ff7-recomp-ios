import SwiftUI
import XCTest
@testable import FF7Recomp

final class ReelsTapTests: XCTestCase {
    private func menu(_ json: String) throws -> BattleMenuState {
        try JSONDecoder().decode(BattleMenuState.self, from: Data(json.utf8))
    }

    /// Tifa's reels and Cait Sith's slots only; other windows without a page keep the pad.
    func testOnlyTheReels() throws {
        for st in [0x1A, 0x1B] {
            let m = try menu("{\"st\":\(st),\"who\":1}")
            XCTAssertTrue(m.reels)
            XCTAssertTrue(m.needsPad)
        }
        for st in [-1, 0, 1, 2, 3, 0x15, 0x18] { XCTAssertFalse(try menu("{\"st\":\(st),\"who\":1}").reels) }
        XCTAssertFalse(try menu("{\"st\":27,\"who\":-1}").reels)
    }

    /// With auto battle on the taps work too. The hint is there for a Limit the player chose: reels that
    /// open within 3 s of a press, in which auto battle makes no move. It stops those of its own.
    func testTheReelsWithAutoBattle() {
        var w = ReelsWatch()
        func see(_ reels: Bool, auto: Bool, press: TimeInterval, now: TimeInterval) -> [Bool] {
            w.note(reels, auto: auto, lastPress: press, now: now)
            return [w.up, w.hint]
        }
        XCTAssertEqual(see(true, auto: false, press: 0, now: 10), [true, true])
        XCTAssertEqual(see(false, auto: false, press: 0, now: 11), [false, false])
        // the player's, and it stays while they look at the reels
        XCTAssertEqual(see(true, auto: true, press: 19, now: 20), [true, true])
        XCTAssertEqual(see(true, auto: true, press: 19, now: 28), [true, true])
        XCTAssertEqual(see(false, auto: true, press: 28, now: 29), [false, false])
        // auto battle's own, however long it takes (slow motion); a tap in between changes nothing
        XCTAssertEqual(see(true, auto: true, press: 28, now: 40), [true, false])
        XCTAssertEqual(see(true, auto: true, press: 41, now: 41.2), [true, false])
        XCTAssertEqual(see(true, auto: true, press: 41, now: 70), [true, false])
        // switched off while its reels run: the rest are the player's
        XCTAssertEqual(see(true, auto: false, press: 41, now: 71), [true, true])
    }

    /// Any press counts, and letting go of it too.
    func testLastPress() {
        let pad = PadInput()
        XCTAssertEqual(pad.lastPress, 0)
        let before = ProcessInfo.processInfo.systemUptime
        pad.notePress()
        XCTAssertGreaterThanOrEqual(pad.lastPress, before)
    }

    /// The pad editor's card clears Done of the buttons (an iPhone Duo, closed: X is on its corner).
    func testEditorCardKeepsDoneFree() {
        let card = CGRect(x: 159, y: 110, width: 360, height: 245)
        let x = CGRect(x: 469, y: 332, width: 42, height: 42), y = CGRect(x: 526, y: 323, width: 42, height: 42)
        let select = CGRect(x: 76, y: 72, width: 61, height: 34)
        XCTAssertEqual(PadLayoutEditor.lift(card: card, buttons: [select, x, y], top: 0), 19)
        XCTAssertEqual(PadLayoutEditor.lift(card: card, buttons: [select, y], top: 0), 0)
        // over the rest of the card only: it stays
        XCTAssertEqual(PadLayoutEditor.lift(card: card, buttons: [CGRect(x: 300, y: 200, width: 60, height: 60)], top: 0), 0)
        // a second button where the first would send it: past both
        XCTAssertEqual(PadLayoutEditor.lift(card: card, buttons: [x, CGRect(x: 460, y: 270, width: 42, height: 42)], top: 0), 81)
        // nowhere to go: as it was
        XCTAssertEqual(PadLayoutEditor.lift(card: card, buttons: [CGRect(x: 460, y: 150, width: 42, height: 200)], top: 0), 0)
    }

    /// The default pad in every layout: nothing over Cancel and Done. With larger text the card is taller
    /// (295); on an iPhone SE it then has nowhere to go.
    func testEditorCardWithTheRealPad() {
        let screens: [(CGSize, EdgeInsets)] = [
            (CGSize(width: 678, height: 466), EdgeInsets(top: 0, leading: 0, bottom: 20, trailing: 84)),     // iPhone Duo, closed
            (CGSize(width: 678, height: 466), EdgeInsets(top: 0, leading: 84, bottom: 20, trailing: 0)),
            (CGSize(width: 874, height: 402), EdgeInsets(top: 0, leading: 62, bottom: 20, trailing: 62)),
            (CGSize(width: 667, height: 375), EdgeInsets()),                                                // iPhone SE
        ]
        for (size, safe) in screens {
            for side in [nil, .right, .left] as [PlayLayout.PanelSide?] {
                for aspect in [16.0 / 9, 4.0 / 3] {
                    let layout = PlayLayout(size: size, safe: safe, aspect: aspect, sideBySide: side)
                    let width = min(360, layout.picture.width - 24)
                    guard layout.picture.width >= 284 else { continue }     // the card is elsewhere then
                    for height in size.height > 400 ? [245.0, 295] : [245] {
                        let card = CGRect(x: layout.picture.midX - width / 2, y: layout.picture.midY - height / 2, width: width, height: height)
                        let pad = layout.padItems(shown: Set(PadElement.allCases), adjust: [:]).map(\.frame)
                        let up = PadLayoutEditor.lift(card: card, buttons: pad, top: safe.top)
                        let done = PadLayoutEditor.lastRow(card).done.offsetBy(dx: 0, dy: -up)
                        XCTAssertFalse(pad.contains { $0.intersects(done) }, "\(size) \(safe.leading) \(String(describing: side)) \(aspect) \(height)")
                    }
                }
            }
        }
    }

    func testTheHintKeepsOffTheReels() {
        // black under the picture (an iPhone Duo), and none (other iPhones)
        XCTAssertEqual(ReelsHint.top(picture: CGRect(x: 0, y: 42, width: 678, height: 381), bottom: 456), 427)
        let top = ReelsHint.top(picture: CGRect(x: 0, y: 0, width: 700, height: 402), bottom: 392)
        XCTAssertLessThan(top + ReelsHint.height, 402 * 334 / 480)
    }

    @MainActor
    func testOKIsHeldWhileTheFingerIsAndLetGoOnce() {
        let v = ReelsTouchView()
        var sent: [UInt16] = []
        v.send = { sent.append($0) }
        v.press(); v.press()
        v.release(); v.release()
        v.press(); v.release()
        XCTAssertEqual(sent, [ReelsTouchView.ok, 0, ReelsTouchView.ok, 0])
    }
}
