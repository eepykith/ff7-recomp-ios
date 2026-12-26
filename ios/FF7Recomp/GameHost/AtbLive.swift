import SwiftUI

/// The party's ATBs as they fill. In battle they are new with every reading, twenty times a second;
/// in the views' own state each of them would have the whole screen gone through. So they are here,
/// only the gauges look (WithAtb), and the rest gets a new state when something else is new (`news`).
@MainActor @Observable final class AtbLive {
    static let shared = AtbLive()
    /// How full, 0 to 1, by character. Empty outside battle.
    private var parts: [Int: Double] = [:]

    func note(_ s: CompanionSnapshot) {
        var now: [Int: Double] = [:]
        if s.mode == "battle" { for m in s.party where m.id >= 0 { now[m.id] = Self.part(m) } }
        if now != parts { parts = now }
    }

    /// Without a reading (a preview, a picture for the guide), what the member's own state says.
    func fraction(_ m: CompanionSnapshot.Member) -> Double { parts[m.id] ?? Self.part(m) }

    /// 0 when the core sends none.
    private static func part(_ m: CompanionSnapshot.Member) -> Double { m.atb >= 0 ? min(1, Double(m.atb) / 65535) : 0 }

    /// A new reading: the gauges get it. Whether a view that shows `state` needs it too.
    static func news(_ next: CompanionSnapshot, to state: CompanionSnapshot) -> Bool {
        shared.note(next)
        return !next.sameButAtb(state)
    }
}

extension CompanionSnapshot {
    /// Whether two readings look the same but for ATBs on their way. Who is ready counts, and so does
    /// who is ahead: the next one up is marked.
    func sameButAtb(_ other: CompanionSnapshot) -> Bool { settled == other.settled }

    private var settled: CompanionSnapshot {
        var s = self
        for (i, m) in party.enumerated() where m.atb >= 0 {
            s.party[i].atb = m.atb >= Member.full ? Member.full : party.filter { $0.atb >= 0 && $0.atb < m.atb }.count
        }
        return s
    }
}

extension CompanionSnapshot.Member {
    /// An ATB this far is full.
    static let full = 0xFF00
}

/// Something that shows how full a member's ATB is, 0 to 1: made anew as it fills, by itself.
struct WithAtb<Content: View>: View {
    let member: CompanionSnapshot.Member
    var ready = false
    @ViewBuilder let content: (Double) -> Content
    var body: some View { content(ready ? 1 : AtbLive.shared.fraction(member)) }
}
