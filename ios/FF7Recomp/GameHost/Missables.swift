import Foundation

/// Missable warnings (from FF7Recomp for Android 2.0, Missables.java): while the story is in a
/// stretch with things that can't be had later, the status panel shows a gold strip with the
/// list. Spoiler-free: only the place the player is already in, never why, never a place they
/// haven't reached.
///
/// Keyed on the Game Moment, the story progress the field scripts test (savemap +0xBA4, the
/// core's companion.cpp "gm"). Values from FF7 Ultima's Game Moment list
/// (github.com/maciej-trebacz/ff7-ultima src/ff7GameMoments.ts); the items from the well-known
/// missable lists, checked against ff7tk's field item conditions. A stretch runs from `from`
/// (inclusive) to `to` (exclusive): where the place closes for good. Left out on purpose:
/// Aeris's gear and manual (naming the deadline would spoil the story), the piano tune (needs
/// the reason), and shop stock (no place to tie it to).
enum Missables {
    struct Stretch: Equatable {
        let from: Int, to: Int
        let heading: String
        let things: [String]
    }

    /// Settings › Status panel: on by default.
    static let enabledKey = "ff7.missables"
    /// The stretches whose list has opened by itself once (their `from`, comma-separated).
    static let seenKey = "ff7.missablesSeen"

    static let all: [Stretch] = [
        Stretch(from: 260, to: 332, heading: "Before you leave the Shinra Building:", things: [
            "Elemental materia, 62nd floor (after the password puzzle)",
            "Coupons A, B and C on the 63rd floor: trade them in on the same floor",
            "Enemy Skill materia, in the lab upstairs"]),
        Stretch(from: 403, to: 409, heading: "Before you leave Junon:", things: [
            "The prizes for the parade and for the send-off drill (one try each)"]),
        Stretch(from: 409, to: 422, heading: "Before you leave the ship:", things: [
            "Ifrit materia: pick it up on the deck right after the fight there"]),
        Stretch(from: 463, to: 469, heading: "Before the race at the Gold Saucer:", things: [
            "Ramuh materia, in the jockeys' waiting room at Chocobo Square"]),
        Stretch(from: 502, to: 523, heading: "Before you leave Cosmo Canyon:", things: [
            "Added Effect materia, in the cave below the canyon"]),
        Stretch(from: 604, to: 630, heading: "Before you leave the Temple of the Ancients:", things: [
            "Morph materia, Luck Plus and the Princess Guard inside the temple",
            "Bahamut materia, guarded deep inside"]),
        Stretch(from: 677, to: 770, heading: "On your way north:", things: [
            "In the crater ahead: MP Turbo and Neo Bahamut materia and the Poison Ring",
            "The Earth Mallet, dropped by an enemy in the crater"]),
        Stretch(from: 1102, to: 1118, heading: "Before you leave Mideel:", things: [
            "Ultima materia, from the event at North Corel",
            "The Huge Materia at North Corel and at Fort Condor",
            "Curse Ring: an errand in Mideel"]),
        Stretch(from: 1250, to: 1299, heading: "Before you leave Junon:", things: [
            "In the underwater reactor: Battle Trumpet, Scimitar and Leviathan Scales",
            "The Huge Materia aboard the submarine"]),
        Stretch(from: 1308, to: 1318, heading: "Before you leave the rocket:", things: [
            "The Huge Materia aboard the rocket"]),
        Stretch(from: 1598, to: 1610, heading: "Before you leave Midgar:", things: [
            "In the Shinra Building: HP Shout, Grow Lance, a Mind Source and a Speed Source",
            "Along the way: Aegis Armlet, Starlight Phone and Max Ray",
            "Missing Score, on the stairs (with Barret in the party)",
            "The last Turtle's Paradise flyer"]),
        Stretch(from: 1620, to: 1997, heading: "Before the bottom of the Northern Crater:", things: [
            "Anything else in the world you still want to do or find"]),
    ]

    /// The stretch the story is in, or nil (also before a game is loaded: gm -1).
    static func at(_ gameMoment: Int) -> Stretch? {
        guard gameMoment >= 0 else { return nil }
        return all.first { gameMoment >= $0.from && gameMoment < $0.to }
    }

    /// Marks a stretch seen; true the first time (its list then opens by itself once).
    static func firstSeen(_ s: Stretch) -> Bool {
        let d = UserDefaults.standard
        var seen = Set((d.string(forKey: seenKey) ?? "").split(separator: ",").map(String.init))
        guard seen.insert(String(s.from)).inserted else { return false }
        d.set(seen.sorted().joined(separator: ","), forKey: seenKey)
        return true
    }
}
