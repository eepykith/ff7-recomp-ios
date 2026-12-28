import SwiftUI

/// The party's menu portraits, cut from the player's own data/menu/menu_us.lgp (as Android's
/// Portraits.java): nothing from the game ships with the app. Each face fills the top-left
/// 84 x 96 of its 128 x 128 .tex.
@MainActor
final class Portraits: ObservableObject {
    static let shared = Portraits()
    /// By party id: Cloud, Barret, Tifa, Aerith, Red XIII, Yuffie, Cait Sith, Vincent, Cid, then the guests of the
    /// Kalm flashback, Young Cloud (9) and Sephiroth (10).
    nonisolated static let files = ["cloud", "barre", "tifa", "earith", "red", "yufi", "ketc", "bins", "cido", "pcloud", "pcefi"]
    @Published private(set) var faces: [UIImage?] = []
    private var asked = false

    func load() {
        guard !asked else { return }
        asked = true
        let game = AppPaths.standard.game
        Task.detached(priority: .utility) {
            var out = [UIImage?](repeating: nil, count: Self.files.count)
            for lang in ["us", "fr", "gm", "sp"] {
                let lgp = game.appendingPathComponent("data/menu/menu_\(lang).lgp")
                guard FileManager.default.fileExists(atPath: lgp.path) else { continue }
                for (i, f) in Self.files.enumerated() {
                    out[i] = WorldMap.tex(lgp, name: f + ".tex", w: 84, h: 96)
                }
                break
            }
            await MainActor.run { self.faces = out }
        }
    }

    func face(_ id: Int) -> UIImage? { id >= 0 && id < faces.count ? faces[id] : nil }
}

/// A party member's portrait in a frame (a letter tile when the files have none); the frame
/// flashes when their Limit is ready.
struct PortraitView: View {
    let member: CompanionSnapshot.Member
    var limitReady = false
    @ObservedObject private var portraits = Portraits.shared
    @Environment(\.refined) private var refined
    private static let tiles: [Color] = [0x7A6430, 0x5A4636, 0x7A3446, 0x8A3A6A, 0x8A4020, 0x6A5A30, 0x4A5A7A, 0x5A2A3A, 0x6A6A40, 0x7A6430, 0x5A6070].map {
        Color(red: Double(($0 >> 16) & 0xFF) / 255, green: Double(($0 >> 8) & 0xFF) / 255, blue: Double($0 & 0xFF) / 255)
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: refined ? 8 : 5)
        ZStack {
            if let img = portraits.face(member.id) {
                Color(red: 0.06, green: 0.09, blue: 0.19)
                Image(uiImage: img).resizable().interpolation(.medium).scaledToFill()
            } else {
                Self.tiles[max(0, min(Self.tiles.count - 1, member.id))]
                Text(member.name.prefix(1)).font(.system(size: 16, weight: .bold)).foregroundStyle(.white)
                    .minimumScaleFactor(0.5)
            }
        }
        .aspectRatio(0.875, contentMode: .fit)
        .clipShape(shape)
        .overlay {
            if limitReady {
                TimelineView(.animation) { ctx in
                    let t = ctx.date.timeIntervalSinceReferenceDate
                    shape.strokeBorder(Color(hue: (t * 0.8).truncatingRemainder(dividingBy: 1), saturation: 0.6, brightness: 1), lineWidth: 2.5)
                }
            } else if !refined {
                shape.strokeBorder(Color(red: 0.86, green: 0.86, blue: 0.94), lineWidth: 1.5)
            }
        }
        .onAppear { portraits.load() }
    }
}
