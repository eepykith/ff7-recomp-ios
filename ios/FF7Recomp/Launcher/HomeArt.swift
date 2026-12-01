import SwiftUI
import UIKit

/// The home screen's art: Midgar at night from the player's own opening movie (game/data/movies/
/// opening.avi), decoded once on the device with the engine's FFmpeg (ff7_ios_movie_still) and
/// kept next to the game files. Nothing from the game ships with FF7Recomp; without the movie
/// (the launcher alone, or before the game files are here) the home screen has its own colours.
@MainActor
final class HomeArt: ObservableObject {
    @Published private(set) var image: UIImage?
    private let paths: AppPaths
    private var making = false

    /// The opening movie's view of Midgar, after the title has faded out.
    private static let movie = "data/movies/opening.avi"
    private static let seconds = 95.0
    private var file: URL { paths.root.appendingPathComponent("home-art-1.jpg") }

    init(paths: AppPaths) { self.paths = paths }

    func load() {
        guard image == nil, !making else { return }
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

/// The top of the home screen: the art, the name and Play.
struct HomeHero: View {
    @ObservedObject var art: HomeArt
    let canPlay: Bool
    /// nil: no Play here (the welcome screen has its own, below)
    var play: (() -> Void)?

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Group {
                if let image = art.image {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .transition(.opacity)
                } else {
                    // Mako green over the night, until (or without) the art
                    LinearGradient(colors: [Color(red: 0.02, green: 0.05, blue: 0.06),
                                            Color(red: 0.05, green: 0.24, blue: 0.2)],
                                   startPoint: .top, endPoint: .bottom)
                }
            }
            .frame(height: 230)
            .frame(maxWidth: .infinity)
            .clipped()
            .overlay {
                LinearGradient(colors: [.clear, .black.opacity(0.75)], startPoint: .center, endPoint: .bottom)
            }
            .accessibilityHidden(true)

            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("FF7Recomp")
                        .font(.largeTitle.bold())
                    Text("FINAL FANTASY VII")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.75))
                }
                .foregroundStyle(.white)
                Spacer()
                if let play {
                Button(action: play) {
                    Label("Play", systemImage: "play.fill")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                }
                .buttonStyle(.borderedProminent)
                .tint(Color(red: 0.2, green: 0.62, blue: 0.45))
                .controlSize(.large)
                .disabled(!canPlay)
                }
            }
            .padding(16)
        }
        .animation(.easeIn(duration: 0.4), value: art.image != nil)
        .onAppear { art.load() }
    }
}
