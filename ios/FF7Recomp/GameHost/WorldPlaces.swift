import SwiftUI
import UIKit

/// The towns and other places on the world map (as FF7Recomp for Android's bottom screen). Where
/// each is entered: the world map's script (world_us.lgp, wm0.ev) and the floor triangles of
/// wm0.map that run it, so the marks fall on the game's own map picture. Every place has a mark;
/// its name shows only once this game has been there.
struct WorldPlace {
    /// town: named first; hidden: caves and huts off the road; sea: under water; story: no mark of
    /// its own, only the story's marker goes there.
    enum Kind { case town, place, hidden, sea, story }

    let name: String          // "": a second way into a place, or no name of its own
    let key: String           // as the core's "been" has it
    let x: Int, z: Int        // world units, as WorldMap
    let kind: Kind
    let from: Int?            // the story's progress (gm) by which every game has been there
    let fields: [String]      // the fields that are the place: a name's start, or all of it with "$"

    init(_ name: String, _ key: String, _ x: Int, _ z: Int, _ kind: Kind, from: Int? = nil, _ fields: String = "") {
        self.name = name; self.key = key; self.x = x; self.z = z; self.kind = kind; self.from = from
        self.fields = fields.split(separator: " ").map(String.init)
    }

    func contains(field: String) -> Bool {
        fields.contains { $0.hasSuffix("$") ? field == $0.dropLast() : field.hasPrefix($0) }
    }
}

enum WorldPlaces {
    /// Settings > Status panel > Story markers: the maps' yellow markers (here, and the area map's).
    static let storyKey = "ff7.storyMarkers"

    /// By importance: the first have the first choice of where their name goes.
    static let all: [WorldPlace] = [
        .init("Costa del Sol", "costa", 140866, 124836, .town, from: 415, "del1 del2 del3"),
        .init("North Corel", "ncorel", 109336, 125402, .town, from: 427, "ncorel"),
        .init("Nibelheim", "nibel", 92529, 136291, .town, from: 535, "niv_ nivl_3"),
        .init("Midgar", "midgar", 185586, 120033, .town, from: 0),
        .init("Kalm", "kalm", 201654, 112270, .town, from: 344, "elm"),
        .init("Junon", "junon", 169850, 146365, .town, from: 388, "ujunon jun"),
        .init("Gold Saucer", "saucer", 120632, 153561, .town, from: 436, "gldst gldgate"),
        .init("Gongaga", "gongaga", 112913, 182638, .town, "gonjun gongaga"),
        .init("Cosmo Canyon", "cosmo", 87246, 170237, .town, from: 493, "cos_btm cosin"),
        .init("Rocket Town", "rocket", 83785, 120734, .town, from: 535, "rckt"),
        .init("Wutai", "wutai", 37926, 88475, .town, "uutai"),
        .init("Icicle Inn", "icicle", 129008, 72361, .town, from: 770, "snow$ snmin"),
        .init("Bone Village", "bone", 156388, 89287, .town, from: 652, "bonevil"),
        .init("Mideel", "mideel", 220157, 201688, .town, from: 1100, "itown"),
        .init("Chocobo Farm", "farm", 239232, 137552, .town, "farm frcyo"),
        .init("Fort Condor", "condor", 203335, 169535, .town, from: 1116, "condor convil"),
        .init("Temple of the Ancients", "temple", 169980, 182279, .place, from: 609, "jtempl$ jtmpin kuro_"),
        .init("Forgotten Capital", "capital", 162051, 81136, .place, from: 664, "lost losin loslake"),
        .init("Mythril Mine", "mythril", 209488, 157305, .place, from: 387, "psdun"),
        .init("Northern Crater", "crater", 131073, 36767, .place, from: 770, "trnad"),
        .init("Mt. Nibel", "mtnibel", 94085, 125896, .place, from: 535, "mtnvl"),
        .init("Mt. Corel", "mtcorel", 112984, 121747, .place, from: 422, "mtcrl"),
        .init("Great Glacier", "glacier", 136857, 53522, .place, from: 770, "hyou move_"),
        .init("Ancient Forest", "forest", 92960, 179731, .place, "anfrst"),
        .init("Chocobo Sage", "sage", 146134, 70381, .hidden, "zz3$"),
        .init("Corel Valley Cave", "corelv", 158238, 71426, .hidden, from: 770, "sandun"),
        .init("Weapon Seller", "weapon", 129280, 173309, .hidden, "zz2$"),
        .init("Old Man's House", "oldman", 198725, 133446, .hidden, "zz1$"),
        .init("Waterfall Cave", "water", 102194, 141174, .hidden, "zz4$"),
        .init("Materia Cave", "c8", 263725, 13193, .hidden, "zz8$"),
        .init("Materia Cave", "c6", 116259, 109022, .hidden, "zz6$"),
        .init("Materia Cave", "c5", 53675, 128295, .hidden, "zz5$"),
        .init("Materia Cave", "c7", 274268, 140114, .hidden, "zz7$"),
        .init("", "mythril", 214150, 153661, .place, from: 387),        // the Mythril Mine's other end
        .init("", "mtnibel", 88079, 132445, .place, from: 535),         // Mt. Nibel's
        .init("Sunken Gelnika", "gelnika", 132894, 154192, .sea, "qa$ qb$ qc$ qd$"),
        .init("", "key", 143996, 94815, .story),                        // the Key to the Ancients, under water
    ]

    /// The place of a key: its first entry.
    static func of(_ key: String) -> WorldPlace? { all.first { $0.key == key } }

    /// Whether a place's mark shows: on the sea floor only what is down there, and on the surface
    /// the Gelnika too once there is a submarine to reach it with.
    static func shown(_ p: WorldPlace, sea: Bool, gm: Int) -> Bool {
        switch p.kind {
        case .story: return false
        case .sea: return sea || gm >= 1299
        default: return !sea
        }
    }

    // ---- where the story goes next ---------------------------------------------------------------

    /// The places the story leads to from the world map now, by key: from the Game Moments the
    /// field scripts set, the place of the next one.
    static func next(gm: Int, been: Set<String>, hasAncientsKey: Bool) -> [String] {
        switch gm {
        case ..<341: return []
        case ..<344: return ["kalm"]
        case ..<385: return []
        case ..<387: return [been.contains("farm") ? "mythril" : "farm"]
        case ..<409: return ["junon"]
        case ..<415: return []
        case ..<422: return ["mtcorel"]
        case ..<469: return ["ncorel"]
        case ..<523: return ["cosmo"]
        case ..<535: return [been.contains("nibel") ? "rocket" : "nibel"]
        case ..<557: return ["rocket"]
        case ..<604: return ["ncorel"]                    // the ropeway to the Gold Saucer
        case ..<641: return ["temple"]
        case ..<652: return ["bone"]
        case ..<677: return ["capital"]
        case ..<770: return ["icicle"]
        case ..<1022: return []
        case ..<1106: return ["mideel"]
        case ..<1116: return ["mtcorel", "condor"]
        case ..<1197: return ["mideel"]
        case ..<1299: return ["junon"]
        case ..<1318: return ["rocket"]
        case ..<1391: return ["cosmo"]
        case ..<1400: return [(1392..<1396).contains(gm) && !hasAncientsKey ? "key" : "capital"]
        case ..<1612: return ["midgar"]
        default: return ["crater"]
        }
    }

    static func next(_ s: CompanionSnapshot, been: Set<String>) -> [String] {
        // an engine that doesn't say (akey) is taken to have it: better the next stop than a stuck marker
        next(gm: s.gm, been: been, hasAncientsKey: s.akey != 0)
    }

    /// The story's marker on the map: over its place, or at the edge as an arrow the way there.
    struct StoryMark: Equatable {
        let here: Bool
        let at: CGPoint         // here: the marker's tip; else the arrow's middle
        let angle: CGFloat      // the way it points (radians, x right, y down)
        /// What it covers, for the names to keep out of.
        var box: CGRect {
            here ? CGRect(x: at.x - 9, y: at.y - 18, width: 18, height: 18) : CGRect(x: at.x - 11, y: at.y - 11, width: 22, height: 22)
        }
    }

    /// `p`: where its place is on the screen. A place in view but under one of `covered` (the hint,
    /// the legend) counts as out of view.
    static func storyMark(_ p: CGPoint, in size: CGSize, covered: [CGRect] = []) -> StoryMark {
        if CGRect(origin: .zero, size: size).contains(p), !covered.contains(where: { $0.contains(p) }) {
            return StoryMark(here: true, at: CGPoint(x: p.x, y: p.y - 5), angle: .pi / 2)
        }
        // clear of the hint above and the legend below
        let c = CGPoint(x: max(min(14, size.width / 2), min(size.width - 14, p.x)),
                        y: max(min(42, size.height / 2), min(max(size.height / 2, size.height - 42), p.y)))
        return StoryMark(here: false, at: c, angle: atan2(p.y - c.y, p.x - c.x))
    }

    // ---- names ---------------------------------------------------------------------------------

    /// Where each name goes: beside its mark (right, left, above, below, then the corners, and slid
    /// along), nil for no mark in view, no name or no room. `at`: the marks on the screen; `sizes`:
    /// the names'; `shown`: the marks there are; `named`: those that may have their name; `r`: a
    /// mark's radius; `box`: what may be drawn in; `busy`: what must stay free.
    static func names(at: [CGPoint], sizes: [CGSize], r: CGFloat, box: CGRect, busy: [CGRect],
                      shown: [Bool], named: [Bool]) -> [CGRect?] {
        var out = [CGRect?](repeating: nil, count: at.count)
        var taken = busy
        for i in at.indices where shown[i] && box.contains(at[i]) {
            taken.append(CGRect(x: at[i].x - r, y: at[i].y - r, width: 2 * r, height: 2 * r))
        }
        for i in at.indices where shown[i] && named[i] && sizes[i].width > 0 && box.contains(at[i]) {
            let p = at[i], w = sizes[i].width, h = sizes[i].height
            let right = p.x + r * 1.6, left = p.x - r * 1.6 - w, above = p.y - r * 1.4 - h, below = p.y + r * 1.4
            let spots: [CGPoint] = [
                CGPoint(x: right, y: p.y - h / 2), CGPoint(x: left, y: p.y - h / 2),
                CGPoint(x: p.x - w / 2, y: above), CGPoint(x: p.x - w / 2, y: below),
                CGPoint(x: p.x + r * 1.1, y: p.y + r * 0.3), CGPoint(x: p.x + r * 1.1, y: p.y - r * 0.3 - h),
                CGPoint(x: p.x - r * 1.1 - w, y: p.y + r * 0.3), CGPoint(x: p.x - r * 1.1 - w, y: p.y - r * 0.3 - h),
                CGPoint(x: p.x - r * 2, y: below), CGPoint(x: p.x - r * 2, y: above),
                CGPoint(x: p.x + r * 2 - w, y: below), CGPoint(x: p.x + r * 2 - w, y: above),
            ]
            for s in spots {
                let q = CGRect(origin: s, size: sizes[i])
                guard box.contains(q), !taken.contains(where: { $0.intersects(q) }) else { continue }
                out[i] = q
                taken.append(q.insetBy(dx: -r / 2, dy: 0))
                break
            }
        }
        return out
    }

    @MainActor private static var widths: [String: CGFloat] = [:]
    /// A text's width in the panel's font, measured once.
    @MainActor static func width(_ text: String, _ size: CGFloat) -> CGFloat {
        guard !text.isEmpty else { return 0 }
        let key = "\(size) \(text)"
        if let w = widths[key] { return w }
        let w = (text as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: size, weight: .semibold)]).width.rounded(.up)
        widths[key] = w
        return w
    }
}

/// Which places this game has been to. Three signs: the story's progress, the save's own flags (the
/// core's "been"), and the places entered while the app was looking, kept with the play time then:
/// a game with less time on its clock (a new one, an older save) hasn't been there.
final class WorldVisits {
    static let shared = WorldVisits()
    static let key = "ff7.worldVisits"

    private let defaults: UserDefaults
    private var seen: [String: Int]
    private var lastField = "", lastTime = 0

    init(_ defaults: UserDefaults = .standard) {
        self.defaults = defaults
        seen = defaults.dictionary(forKey: Self.key) as? [String: Int] ?? [:]
    }

    /// Every snapshot: remembers a place when one of its fields is entered.
    func visit(_ s: CompanionSnapshot) {
        guard let field = s.map?.id, !field.isEmpty else { return }
        // the same field again, unless an older save was loaded in it
        guard field != lastField || s.time < lastTime else { lastTime = s.time; return }
        lastField = field; lastTime = s.time
        guard s.gm >= 341, !(353..<385).contains(s.gm) else { return }     // Midgar; Cloud's story of Nibelheim
        var new = false
        for p in WorldPlaces.all where p.contains(field: field) && seen[p.key] ?? .max > s.time {
            seen[p.key] = s.time
            new = true
        }
        if new { defaults.set(seen, forKey: Self.key) }
    }

    /// The keys of the places this game has been to.
    func been(_ s: CompanionSnapshot) -> Set<String> {
        var keys = Set(s.been)
        for p in WorldPlaces.all {
            if let from = p.from, s.gm >= from { keys.insert(p.key) }
            if let t = seen[p.key], t <= s.time { keys.insert(p.key) }
        }
        return keys
    }
}

/// The places' marks, and their names wherever one fits. Drawn again only when what it shows
/// changes, not with every snapshot.
struct WorldPlacesLayer: View, Equatable {
    /// The world units in view, and the picture's size.
    let view: CGRect
    let size: CGSize
    let close: Bool, sea: Bool, gelnika: Bool
    let been: Set<String>
    let busy: [CGRect]

    private static let ink = Color(red: 0.06, green: 0.09, blue: 0.19)

    var body: some View {
        let all = WorldPlaces.all
        let font: CGFloat = close ? 12 : 10, r: CGFloat = close ? 4.5 : 3.2
        let at = all.map { CGPoint(x: (CGFloat($0.x) - view.minX) * size.width / view.width,
                                   y: (CGFloat($0.z) - view.minY) * size.height / view.height) }
        let shown = all.map { WorldPlaces.shown($0, sea: sea, gm: gelnika ? 1299 : 0) }
        let names = WorldPlaces.names(
            at: at, sizes: all.map { $0.name.isEmpty ? .zero : CGSize(width: WorldPlaces.width($0.name, font) + 6, height: font + 4) },
            r: r, box: CGRect(origin: .zero, size: size).insetBy(dx: 2, dy: 2), busy: busy,
            shown: shown, named: all.map { been.contains($0.key) })
        ZStack(alignment: .topLeading) {
            Color.clear
            ForEach(all.indices.filter { shown[$0] && at[$0].x > -r && at[$0].y > -r && at[$0].x < size.width + r && at[$0].y < size.height + r }, id: \.self) { i in
                let q = all[i].kind == .town ? r : r * 0.78
                Circle().fill(Self.color(all[i].kind))
                    .frame(width: 2 * q, height: 2 * q)
                    .padding(1.25)
                    .background(Circle().fill(Self.ink))
                    .position(at[i])
                    .accessibilityHidden(true)
            }
            ForEach(all.indices.filter { names[$0] != nil }, id: \.self) { i in
                Text(all[i].name)
                    .font(.system(size: font, weight: .semibold))
                    .foregroundStyle(all[i].kind == .town ? .white : Color(red: 0.85, green: 0.86, blue: 0.91))
                    .fixedSize()
                    .frame(width: names[i]!.width, height: names[i]!.height)
                    .background(RoundedRectangle(cornerRadius: 4).fill(Self.ink.opacity(0.6)))
                    .position(x: names[i]!.midX, y: names[i]!.midY)
            }
        }
        .frame(width: size.width, height: size.height)
        .clipped()
        .allowsHitTesting(false)
    }

    private static func color(_ kind: WorldPlace.Kind) -> Color {
        switch kind {
        case .town: return Color(red: 1, green: 0.54, blue: 0.24)
        case .place, .story: return Color(red: 0.94, green: 0.9, blue: 0.78)
        case .hidden: return Color(red: 0.61, green: 0.85, blue: 1)
        case .sea: return Color(red: 0.31, green: 0.9, blue: 0.82)
        }
    }
}

/// The yellow marker the game puts over whoever acts in battle, here over where the story goes on:
/// a triangle pointing down (as an arrow, notched).
struct StoryMarkerShape: Shape {
    var arrow = false
    static let yellow = Color(red: 1, green: 232 / 255, blue: 90 / 255)
    static let edge = Color(red: 20 / 255, green: 20 / 255, blue: 40 / 255)

    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: r.midX, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX, y: r.minY))
        if arrow { p.addLine(to: CGPoint(x: r.midX, y: r.minY + r.height * 0.25)) }
        p.addLine(to: CGPoint(x: r.maxX, y: r.minY))
        p.closeSubpath()
        return p
    }
}

/// A story marker on the world map: it bobs over its place; at the edge it points the way.
struct WorldStoryMarker: View {
    let mark: WorldPlaces.StoryMark
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var up = false

    var body: some View {
        let size = mark.here ? CGSize(width: 15, height: 11) : CGSize(width: 14, height: 17)
        let shape = StoryMarkerShape(arrow: !mark.here)
        shape.fill(StoryMarkerShape.yellow)
            .overlay(shape.stroke(StoryMarkerShape.edge, style: StrokeStyle(lineWidth: 1.5, lineJoin: .round)))
            .frame(width: size.width, height: size.height)
            .rotationEffect(.radians(mark.here ? 0 : mark.angle - .pi / 2))
            .offset(y: mark.here && up ? -4 : 0)
            .position(x: mark.at.x, y: mark.here ? mark.at.y - size.height / 2 : mark.at.y)
            .allowsHitTesting(false)
            .accessibilityElement()
            .accessibilityLabel(mark.here ? "The story goes on here" : "The story goes on this way")
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) { up = true }
            }
    }
}
