import SwiftUI
import UIKit

/// The home screen's art: Midgar at night behind the FINAL FANTASY VII logo, from the player's own
/// opening movie (game/data/movies/opening.avi), decoded once on the device with the engine's FFmpeg
/// (ff7_ios_movie_still) and kept next to the game files. Nothing from the game ships with FF7Recomp; without the movie
/// (the launcher alone, or before the game files are here) the home screen has its own colours.
@MainActor
final class HomeArt: ObservableObject {
    @Published private(set) var image: UIImage?
    private let paths: AppPaths
    private var making = false

    /// The opening movie's view of Midgar with the logo over it (on screen from about 88 s to 91 s).
    private static let movie = "data/movies/opening.avi"
    private static let seconds = 89.5
    /// A new name for a new frame, so a phone that kept the old one makes this one.
    private var file: URL { paths.root.appendingPathComponent("home-art-2.jpg") }
    private var oldFile: URL { paths.root.appendingPathComponent("home-art-1.jpg") }

    init(paths: AppPaths) { self.paths = paths }

    func load() {
        guard image == nil, !making else { return }
        try? FileManager.default.removeItem(at: oldFile)
        if let data = try? Data(contentsOf: file), let img = UIImage(data: data) {
            image = img
            return
        }
        let movie = paths.game.appendingPathComponent(Self.movie)
        guard FileManager.default.fileExists(atPath: movie.path) else { return }
        making = true
        let file = self.file
        Task.detached(priority: .utility) {
            let img = Self.still(movie.path, at: Self.seconds)
            if let img, let jpeg = img.jpegData(compressionQuality: 0.85) {
                try? jpeg.write(to: file, options: .atomic)
            }
            await MainActor.run {
                self.making = false
                if let img { self.image = img }
            }
        }
    }

    nonisolated private static func still(_ path: String, at seconds: Double) -> UIImage? {
        var px: UnsafeMutablePointer<UInt8>?
        var w: Int32 = 0, h: Int32 = 0
        guard ff7_ios_movie_still(path, seconds, 1280, &px, &w, &h) != 0, let px else { return nil }
        defer { ff7_ios_movie_still_free(px) }
        let width = Int(w), height = Int(h)
        guard let ctx = CGContext(data: px, width: width, height: height, bitsPerComponent: 8,
                                  bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                  bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue),
              let cg = ctx.makeImage() else { return nil }
        return UIImage(cgImage: cg)
    }
}

/// The art as the home and welcome screens have it: no frame, its edges gone into the page, and mako
/// light rising from the reactors. Without the art, the names of the game and the app in its place.
struct HomeArtView: View {
    @ObservedObject var art: HomeArt
    /// How wide it is drawn; it is `aspect` times less high.
    let width: CGFloat
    /// The sides that fade as well, where the page goes on beside it.
    var fades: Edge.Set = []
    static let aspect: CGFloat = 1280 / 896
    /// Where the logo starts and ends, down the art, and how much of its width it takes (in the middle).
    static let logoTop: CGFloat = 0.17, logoEnd: CGFloat = 0.71, logoWidth: CGFloat = 0.79

    var body: some View {
        let size = CGSize(width: width, height: width / Self.aspect)
        ZStack {
            if let image = art.image {
                ZStack {
                    Image(uiImage: image).resizable().interpolation(.high)
                    MakoLight()
                }
                .mask {
                    LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.14), .init(color: .black, location: 0.6), .init(color: .clear, location: 0.98)],
                                   startPoint: .top, endPoint: .bottom)
                }
                .mask {
                    LinearGradient(stops: [.init(color: fades.contains(.leading) ? .clear : .black, location: 0), .init(color: .black, location: 0.11),
                                           .init(color: .black, location: 0.89), .init(color: fades.contains(.trailing) ? .clear : .black, location: 1)],
                                   startPoint: .leading, endPoint: .trailing)
                }
                .accessibilityHidden(true)
                .transition(.opacity)
            } else {
                VStack(spacing: 4) {
                    Text("FF7Recomp").font(.largeTitle.bold()).foregroundStyle(.white)
                    Text("FINAL FANTASY VII").font(.subheadline.weight(.semibold)).tracking(2).foregroundStyle(Remaster.soft)
                }
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isHeader)
            }
        }
        .frame(width: size.width, height: size.height)
        .animation(.easeIn(duration: 0.4), value: art.image != nil)
        .onAppear { art.load() }
    }
}

/// What is under the art and the windows: night above, and below it the game's window colours, dark.
struct HomeGround: View {
    let colors: [UInt32]
    var body: some View {
        ZStack {
            Color.black
            Image(uiImage: WindowPaint.image(colors, level: 26)).resizable().interpolation(.medium)
                .mask { LinearGradient(stops: [.init(color: .clear, location: 0.12), .init(color: .black, location: 0.75)], startPoint: .top, endPoint: .bottom) }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

/// The light over the art's mako reactors: a slow glow at each, and sparks going up. Core Animation
/// draws it by itself; still with Reduce Motion, in Low Power Mode, or with Moving light off.
private struct MakoLight: UIViewRepresentable {
    @PanelMotion private var moves

    func makeUIView(context: Context) -> Reactors { Reactors() }
    func updateUIView(_ v: Reactors, context: Context) { if v.moves != moves { v.moves = moves } }

    final class Reactors: UIView {
        var moves = false { didSet { setNeedsLayout() } }
        /// The chimneys' mouths in the art (0...1), and how large each is there.
        private static let mouths: [(x: CGFloat, y: CGFloat, size: CGFloat)] = [
            (0.035, 0.55, 1), (0.935, 0.545, 1), (0.262, 0.725, 0.7), (0.135, 0.36, 0.45), (0.835, 0.35, 0.45)]
        private var made: (size: CGSize, moves: Bool)?

        override init(frame: CGRect) {
            super.init(frame: frame)
            isUserInteractionEnabled = false
            clipsToBounds = true
        }
        required init?(coder: NSCoder) { fatalError() }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            made = nil                      // off screen the animations end
            setNeedsLayout()
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            guard window != nil, bounds.width > 0, made?.size != bounds.size || made?.moves != moves else { return }
            made = (bounds.size, moves)
            layer.sublayers?.forEach { $0.removeFromSuperlayer() }
            guard moves else { return }     // the art has its own light
            for (i, m) in Self.mouths.enumerated() {
                let at = CGPoint(x: bounds.width * m.x, y: bounds.height * m.y), unit = bounds.width * 0.1 * m.size
                layer.addSublayer(glow(at: at, unit: unit, turn: Double(i)))
                layer.addSublayer(sparks(at: at, unit: unit, big: m.size))
            }
        }

        private func glow(at: CGPoint, unit: CGFloat, turn: Double) -> CALayer {
            let g = CAGradientLayer()
            g.type = .radial
            g.colors = [0.55, 0.2, 0].map { UIColor(red: 0.6, green: 1, blue: 0.78, alpha: $0).cgColor }
            g.locations = [0, 0.4, 1]
            g.startPoint = CGPoint(x: 0.5, y: 0.5); g.endPoint = CGPoint(x: 1, y: 1)
            g.frame = CGRect(x: at.x - unit * 1.1, y: at.y - unit * 1.5, width: unit * 2.2, height: unit * 2.2)
            g.opacity = 0.1
            let a = CABasicAnimation(keyPath: "opacity")
            a.fromValue = 0.1; a.toValue = 0.75; a.duration = 2.6 + turn * 0.45; a.autoreverses = true; a.repeatCount = .infinity
            a.timeOffset = turn * 1.3
            a.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            a.preferredFrameRateRange = .panel
            a.isRemovedOnCompletion = false     // or it is gone after a while in the background
            g.add(a, forKey: "glow")
            return g
        }

        private func sparks(at: CGPoint, unit: CGFloat, big: CGFloat) -> CALayer {
            let e = CAEmitterLayer()
            e.frame = bounds
            e.emitterPosition = CGPoint(x: at.x, y: at.y - unit * 0.1)
            e.emitterSize = CGSize(width: unit * 0.7, height: 1)
            e.emitterShape = .line
            e.renderMode = .additive
            e.beginTime = CACurrentMediaTime() - 6      // already going when it is first seen
            let c = CAEmitterCell()
            c.contents = Self.spark
            c.birthRate = Float(2.2 * big + 0.6)
            c.lifetime = 5; c.lifetimeRange = 2
            c.velocity = unit * 0.5; c.velocityRange = unit * 0.25
            c.emissionLongitude = -.pi / 2; c.emissionRange = .pi / 7
            c.xAcceleration = unit * 0.015
            c.scale = 0.1 + 0.12 * big; c.scaleRange = 0.1; c.scaleSpeed = -0.02
            c.color = UIColor(red: 0.62, green: 1, blue: 0.8, alpha: 0.9).cgColor
            c.alphaRange = 0.3; c.alphaSpeed = -0.19
            e.emitterCells = [c]
            return e
        }

        private static let spark: CGImage? = {
            let n: CGFloat = 48
            return UIGraphicsImageRenderer(size: CGSize(width: n, height: n)).image { r in
                let colors = [UIColor.white, UIColor(white: 1, alpha: 0.35), UIColor(white: 1, alpha: 0)].map(\.cgColor) as CFArray
                guard let g = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 0.22, 1]) else { return }
                r.cgContext.drawRadialGradient(g, startCenter: CGPoint(x: n / 2, y: n / 2), startRadius: 0, endCenter: CGPoint(x: n / 2, y: n / 2), endRadius: n / 2, options: [])
            }.cgImage
        }()
    }
}
