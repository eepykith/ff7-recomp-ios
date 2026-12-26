import SwiftUI

/// What opens over the home screen: the tiles' pages, and the game.
enum HomePage: Hashable { case mods, achievements, saves, guide, settings, game }

/// How the home screen is laid out in a window of this size: one column, or two where it is wider
/// than high (the art and the game on the left, the tiles on the right).
struct HomeForm: Equatable {
    /// The whole window, and how much of each edge is taken by the system or the camera.
    let size: CGSize, safe: EdgeInsets

    var wide: Bool { size.width > size.height * 1.12 && size.width >= 560 }
    /// An iPhone on its side, a closed iPhone Duo: everything closer together.
    var low: Bool { size.height < 520 }
    var margin: CGFloat { size.width < 700 || low ? 16 : 24 }

    /// One column: the art is as wide as the window, unless that would leave no room below.
    var artWidth: CGFloat { min(size.width, size.height * 0.56 * HomeArtView.aspect) }
    var artHeight: CGFloat { artWidth / HomeArtView.aspect }
    /// Down from the window's top, so that the logo is clear of the clock and the camera.
    var artTop: CGFloat { max(0, safe.top + 4 - artHeight * HomeArtView.logoTop) }
    /// Where the windows begin under the logo.
    var contentTop: CGFloat { artTop + artHeight * HomeArtView.logoEnd + 14 }

    /// One column: the windows stay readable on an iPad.
    var columnWidth: CGFloat { min(660, size.width - safe.leading - safe.trailing - 2 * margin) }
    /// Two: what is right of the camera is shared, more for the game.
    var gameWidth: CGFloat { min(560, (size.width - safe.leading - safe.trailing - 3 * margin) * 0.58) }
    var tilesWidth: CGFloat { min(460, size.width - safe.leading - safe.trailing - 3 * margin - gameWidth) }
    var tileColumns: Int { wide ? 1 : columnWidth >= 560 ? 3 : 2 }
    var tileHeight: CGFloat { low ? 50 : wide ? 68 : 64 }
}

/// The home screen: the title art over the page, where the player is in the game with Play or
/// Continue, and the way to everything else. Always dark, as the art is; the pages it opens are as
/// Appearance says.
struct HomeScreen: View {
    @ObservedObject var model: AppModel
    let info: HomeInfo
    @ObservedObject var update: BuilderUpdate
    let installUpdate: () -> Void
    /// It comes in once, when the app opens and the saves have been read.
    @State private var here = false
    /// "Start at the title screen" was pressed: that gives up the place that was kept.
    @State private var asksTitle = false
    @Environment(\.dynamicTypeSize) private var type

    var body: some View {
        GeometryReader { geo in
            let safe = geo.safeAreaInsets
            let form = HomeForm(size: CGSize(width: geo.size.width + safe.leading + safe.trailing, height: geo.size.height + safe.top + safe.bottom), safe: safe)
            // the largest texts need the whole width, and to scroll
            if form.wide, !type.isAccessibilitySize { twoColumns(form) } else { oneColumn(form) }
        }
        .background { HomeGround(colors: colors) }
        .environment(\.windowColors, colors)
        .environment(\.colorScheme, .dark)
        .onChange(of: info.known, initial: true) { if info.known { here = true } }
        .alert("Start at the title screen?", isPresented: $asksTitle, presenting: info.game) { _ in
            Button("Start at Title Screen", role: .destructive) { model.answerResume(false) }
            Button("Cancel", role: .cancel) {}
        } message: { game in
            Text("The place kept from when you left the game (\(game.place.isEmpty ? "" : game.place + ", ")\(CompanionPanel.clock(game.seconds)) played) is deleted. Your saves stay.")
        }
    }

    private var colors: [UInt32] { info.game?.colors.count == 4 ? info.game?.colors ?? Remaster.gameColors : Remaster.gameColors }

    private func oneColumn(_ form: HomeForm) -> some View {
        ScrollView {
            VStack(spacing: 14) {
                game(form).modifier(Rises(here: here, turn: 0))
                tiles(form)
                HomeFootnote().modifier(Rises(here: here, turn: 7))
            }
            .frame(width: form.columnWidth)
            .padding(.top, form.contentTop)
            .padding(.bottom, form.safe.bottom + 12)
            .frame(maxWidth: .infinity)
            .background(alignment: .top) {
                HomeArtView(art: model.homeArt, width: form.artWidth, fades: form.artWidth < form.size.width ? .horizontal : []).padding(.top, form.artTop)
            }
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .ignoresSafeArea(edges: .vertical)
        .overlay(alignment: .top) {
            // what scrolls up goes dark under the clock
            LinearGradient(colors: [.black.opacity(0.85), .clear], startPoint: .top, endPoint: .bottom)
                .frame(height: form.safe.top).ignoresSafeArea(edges: .top).allowsHitTesting(false)
        }
    }

    private func twoColumns(_ form: HomeForm) -> some View {
        HStack(alignment: .bottom, spacing: form.margin) {
            VStack(spacing: form.low ? 8 : 14) {
                HomeLogoSpace(art: model.homeArt)
                game(form).modifier(Rises(here: here, turn: 0))
            }
            .frame(width: form.gameWidth)
            .padding(.bottom, form.low ? 4 : 12)
            GeometryReader { g in
                ScrollView {
                    VStack(spacing: form.low ? 7 : 10) {
                        tiles(form)
                        HomeFootnote().modifier(Rises(here: here, turn: 7))
                    }
                    .padding(.vertical, form.low ? 4 : 12)
                    .frame(minHeight: g.size.height)
                }
                .scrollIndicators(.hidden)
                .scrollBounceBehavior(.basedOnSize)
            }
            .frame(width: form.tilesWidth)
        }
        .padding(.horizontal, form.margin)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    @ViewBuilder private func game(_ form: HomeForm) -> some View {
        if info.known {
            HomeGameWindow(game: info.game, low: form.low && form.wide && !type.isAccessibilitySize,
                           waiting: model.syncingSaves ? (model.cloud.active ? "Syncing your saves…" : "Getting your RetroAchievements…") : nil,
                           play: { if info.game?.resumes == true { model.continueWhereLeft() } else { model.play() } },
                           title: { asksTitle = true })
        }
    }

    @ViewBuilder private func tiles(_ form: HomeForm) -> some View {
        let gap: CGFloat = form.low ? 7 : 10
        let fits = form.columnWidth / CGFloat(form.tileColumns) >= 190 || type < .xxLarge
        let columns = type.isAccessibilitySize ? 1 : fits ? form.tileColumns : max(1, form.tileColumns - 1)
        if let version = update.available {
            Button(action: installUpdate) {
                #if FF7_ONDEVICE_BUILDER
                HomeNotice(title: "Update Available - v\(version)",
                           detail: update.ipa == nil ? "Tap to see what's new on GitHub." : "Tap to install it. Your game files, saves and mods stay.")
                #else
                HomeNotice(title: "Builder Update Available - v\(version)", detail: "Build FF7Recomp again with the new Builder to get it.")
                #endif
            }
            .buttonStyle(HomePress())
            .modifier(Rises(here: here, turn: 1))
        }
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: gap), count: columns), spacing: gap) {
            NavigationLink(value: HomePage.mods) {
                HomeTile(title: "Mods", status: !model.modsUnlocked ? "Needs the game files" : info.modsOn == 0 ? "None on" : "\(info.modsOn) on · \(info.profile)",
                         symbol: model.modsUnlocked ? "puzzlepiece.extension.fill" : "lock.fill", accent: 0xA47CFF, least: form.tileHeight)
            }
            .disabled(!model.modsUnlocked).modifier(Rises(here: here, turn: 1))
            NavigationLink(value: HomePage.achievements) { AchievementsTile(steam: model.steam, ra: model.ra, least: form.tileHeight) }
                .modifier(Rises(here: here, turn: 2))
            NavigationLink(value: HomePage.saves) { SavesTile(cloud: model.cloud, least: form.tileHeight) }
                .modifier(Rises(here: here, turn: 3))
            NavigationLink(value: HomePage.guide) {
                HomeTile(title: "User guide", status: "Every feature", symbol: "book.fill", accent: 0x42C5D4, least: form.tileHeight)
            }
            .modifier(Rises(here: here, turn: 4))
            NavigationLink(value: HomePage.settings) {
                HomeTile(title: "Settings", status: "\(model.aspect == .original ? "4:3" : "16:9") · \(model.frameRate.short)", symbol: "gearshape.fill", accent: 0x93A6DE, least: form.tileHeight)
            }
            .modifier(Rises(here: here, turn: 5))
            Button { model.showSetup() } label: {
                HomeTile(title: "Game files", status: model.canPlay ? "Ready" : "Need a look", symbol: "externaldrive.fill", accent: 0x34CF86, least: form.tileHeight)
            }
            .modifier(Rises(here: here, turn: 6))
        }
        .buttonStyle(HomePress())
    }
}

/// Two columns: what is free above the game's window, with the logo in its middle and as wide as
/// that window. The rest of the art goes on around it, under the clock and the tiles.
struct HomeLogoSpace: View {
    let art: HomeArt
    var body: some View {
        GeometryReader { g in
            let width = min(g.size.width / HomeArtView.logoWidth, g.size.height / (HomeArtView.logoEnd - HomeArtView.logoTop) * HomeArtView.aspect)
            let height = width / HomeArtView.aspect
            HomeArtView(art: art, width: width, fades: .horizontal)
                .position(x: g.size.width / 2, y: g.size.height / 2 + height * (0.5 - (HomeArtView.logoTop + HomeArtView.logoEnd) / 2))
        }
        .frame(minHeight: 60)
        .allowsHitTesting(false)
    }
}

/// The pieces come up one after the other as the app opens; at once with Reduce Motion.
private struct Rises: ViewModifier {
    let here: Bool, turn: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    func body(content: Content) -> some View {
        content
            .opacity(here ? 1 : 0)
            .offset(y: here || reduceMotion ? 0 : 18)
            .animation(reduceMotion ? nil : .spring(duration: 0.45, bounce: 0.15).delay(0.05 + Double(turn) * 0.035), value: here)
    }
}

private struct AchievementsTile: View {
    @ObservedObject var steam: SteamAchievements
    @ObservedObject var ra: RetroAchievements
    let least: CGFloat
    var body: some View {
        HomeTile(title: "Achievements", status: status, symbol: "trophy.fill", accent: 0xF2A63A, least: least)
    }
    private var status: String {
        if steam.signedIn { return steam.total > 0 ? "\(steam.unlocked) of \(steam.total) on Steam" : "Signed in to Steam" }
        return ra.signedIn ? "RetroAchievements" : "Not signed in"
    }
}

private struct SavesTile: View {
    @ObservedObject var cloud: SteamCloudSaves
    let least: CGFloat
    var body: some View {
        HomeTile(title: "Saves", status: cloud.busy ? "Syncing…" : cloud.active ? "On Steam Cloud" : "On this \(Device.name)", symbol: "tray.full.fill", accent: 0x5B86FF, least: least)
    }
}

/// The app's name and version, at the end.
private struct HomeFootnote: View {
    var body: some View {
        Text("FF7Recomp \(BuilderUpdate.shared.current)")
            .font(.caption2.weight(.medium)).foregroundStyle(Remaster.soft.opacity(0.75))
            .frame(maxWidth: .infinity)
            .padding(.top, 2)
    }
}
