import SwiftUI

/// The first launch of an IPA the Builder made, or the first Continue after building the game on
/// this device: instead of the game files' status this says what is ready and where things are,
/// with Play.
struct WelcomeView: View {
    @ObservedObject var model: AppModel
    @Environment(\.dynamicTypeSize) private var type

    var body: some View {
        GeometryReader { geo in
            let safe = geo.safeAreaInsets
            let form = HomeForm(size: CGSize(width: geo.size.width + safe.leading + safe.trailing, height: geo.size.height + safe.top + safe.bottom), safe: safe)
            if form.wide, !type.isAccessibilitySize { twoColumns(form) } else { oneColumn(form) }
        }
        .background { HomeGround(colors: Remaster.gameColors) }
        .environment(\.colorScheme, .dark)
    }

    /// The points scroll; Play stays in sight under them.
    private func oneColumn(_ form: HomeForm) -> some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    WelcomeTitle()
                    WelcomePoints()
                    WelcomeNote()
                }
                .frame(width: form.columnWidth)
                .padding(.top, form.contentTop)
                .padding(.bottom, 22)
                .frame(maxWidth: .infinity)
                .background(alignment: .top) {
                    HomeArtView(art: model.homeArt, width: form.artWidth, fades: form.artWidth < form.size.width ? .horizontal : []).padding(.top, form.artTop)
                }
            }
            .scrollIndicators(.hidden)
            .mask { WelcomeFade(top: 0) }
            .ignoresSafeArea(edges: .top)
            .overlay(alignment: .top) {
                LinearGradient(colors: [.black.opacity(0.85), .clear], startPoint: .top, endPoint: .bottom)
                    .frame(height: form.safe.top).ignoresSafeArea(edges: .top).allowsHitTesting(false)
            }
            WelcomeKeys(model: model)
                .frame(width: form.columnWidth)
                .padding(.top, 4).padding(.bottom, form.safe.bottom > 0 ? 0 : 8)
        }
    }

    private func twoColumns(_ form: HomeForm) -> some View {
        HStack(alignment: .bottom, spacing: form.margin) {
            VStack(spacing: form.low ? 6 : 14) {
                HomeLogoSpace(art: model.homeArt)
                WelcomeTitle().multilineTextAlignment(.center).lineLimit(1).minimumScaleFactor(0.75)
                WelcomeKeys(model: model)
            }
            .padding(.bottom, form.low ? 0 : 12)
            GeometryReader { g in
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        WelcomePoints()
                        WelcomeNote()
                    }
                    .padding(.vertical, 14)
                    .frame(minHeight: g.size.height)
                }
                .scrollIndicators(.hidden)
                .scrollBounceBehavior(.basedOnSize)
                .mask { WelcomeFade(top: 14) }
            }
        }
        .padding(.horizontal, form.margin)
        .frame(maxWidth: 1120)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// What scrolls goes out softly at its ends.
private struct WelcomeFade: View {
    let top: CGFloat
    var body: some View {
        VStack(spacing: 0) {
            LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom).frame(height: top)
            Color.black
            LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom).frame(height: 18)
        }
    }
}

private struct WelcomeTitle: View {
    var body: some View {
        Text("Your FINAL FANTASY VII is ready")
            .font(.title2.bold()).foregroundStyle(.white)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

private struct WelcomeKeys: View {
    @ObservedObject var model: AppModel
    var body: some View {
        VStack(spacing: 2) {
            HomePlayKey(title: "Play") { model.play() }
                .disabled(!model.canPlay)
            Button { model.continueToLauncher() } label: {
                Text("Go to the Home Screen")
                    .font(.headline).foregroundStyle(Remaster.soft)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(HomePress())
        }
    }
}

private struct WelcomeNote: View {
    var body: some View {
        Text("You need your own Steam copy of FINAL FANTASY VII. This app ships no game files and is not affiliated with Square Enix.")
            .font(.footnote).foregroundStyle(Remaster.soft)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// What is ready, and where things are.
private struct WelcomePoints: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            FeatureRow(symbol: "checkmark.seal.fill", tint: Remaster.turn, title: "Built from your own Steam copy",
                       detail: "The game program and its data in English, French, German and Spanish are checked and in this app.", soft: Remaster.soft)
            FeatureRow(symbol: "gamecontroller.fill", tint: Remaster.label, title: "Play with touch or a controller",
                       detail: "The on-screen pad and a connected controller work together. Move and resize the pad in Settings › Controls › Size and layout.", soft: Remaster.soft)
            FeatureRow(symbol: "puzzlepiece.extension.fill", tint: Remaster.rgb(0xC3A8FF), title: "Mods are unlocked",
                       detail: "Mods › Get Mods downloads 7th Heaven mods; your own .iro files go in the Files app › FF7Recomp › Mods.", soft: Remaster.soft)
            FeatureRow(symbol: "trophy.fill", tint: Remaster.gold, title: "Steam achievements, if you like",
                       detail: "Settings › Achievements › Sign In to Steam…; your achievements then unlock on Steam.", soft: Remaster.soft)
            FeatureRow(symbol: "folder.fill", tint: Remaster.rgb(0xFFB070), title: "Your saves are yours",
                       detail: "Saves, save states and mods are in the Files app › On My \(Device.name) › FF7Recomp, ready to back up.", soft: Remaster.soft)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background { RemasterGround(corner: 18).shadow(color: .black.opacity(0.5), radius: 14, y: 6) }
    }
}
