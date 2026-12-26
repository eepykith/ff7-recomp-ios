import SwiftUI

/// Root: game setup until the game files are here and the game is built in, then the launcher home.
struct LauncherRootView: View {
    @StateObject private var model = AppModel()
    @AppStorage(LauncherAppearance.key) private var appearance = LauncherAppearance.system
    /// The page open over the home screen, if any.
    @State private var path: [HomePage] = []

    /// The home and welcome screens are night, as their art is, whatever Appearance says.
    private var night: Bool { model.route == .home ? path.isEmpty : model.showsWelcome }

    var body: some View {
        Group {
            switch model.route {
            case .setup:
                if model.showsWelcome {
                    WelcomeView(model: model)
                        .transition(.opacity)
                } else {
                    GameSetupView(model: model)
                        .transition(.opacity)
                }
            case .home:
                LauncherHomeView(model: model, path: $path)
                    .transition(.opacity)
            }
        }
        .animation(.default, value: model.route)
        .preferredColorScheme(night ? .dark : appearance.colorScheme)
        // at every start, whichever screen it opens on: a player stuck in Game setup never gets
        // to the main menu, and needs the logs most
        .onAppear { LogBundle.refreshFolder() }
    }
}

/// Settings › Display › Appearance: the launcher's pages light, dark, or as the system is (the home
/// screen, as the game, is dark either way).
enum LauncherAppearance: String, CaseIterable, Identifiable {
    case system, light, dark
    static let key = "ff7.appearance"
    var id: String { rawValue }
    var label: String {
        switch self {
        case .system: return "System"
        case .light: return "Light"
        case .dark: return "Dark"
        }
    }
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

struct LauncherHomeView: View {
    @ObservedObject var model: AppModel
    @Binding var path: [HomePage]
    @State private var info = HomeInfo()
    @ObservedObject private var cloud: SteamCloudSaves
    /// The last session ended in a crash and we haven't offered its logs yet.
    @State private var crashOffer = false
    #if FF7_ONDEVICE_BUILDER
    @State private var updateSheet = false
    #endif
    @State private var crashZip: URL?
    @State private var crashReport = false
    /// After an update: what this version brings, once (WhatsNew.swift).
    @State private var whatsNew: WhatsNewItem?
    @AppStorage("ff7.crashOffered") private var crashOffered = ""
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @ObservedObject private var update = BuilderUpdate.shared

    init(model: AppModel, path: Binding<[HomePage]>) {
        self.model = model
        _path = path
        cloud = model.cloud
    }

    /// A newer FF7Recomp is out. The app that builds the game on the device: SideStore installs it
    /// over this one; with any other store (FlareStore, …), the choices. Else the Builder's release.
    private func installUpdate() {
        #if FF7_ONDEVICE_BUILDER
        openURL(update.installLink) { accepted in
            if !accepted { updateSheet = true }
        }
        #else
        openURL(update.page)
        #endif
    }

    var body: some View {
        NavigationStack(path: $path) {
            HomeScreen(model: model, info: info, update: update, installUpdate: installUpdate)
            .navigationTitle("FF7Recomp")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: HomePage.self) { page in
                switch page {
                case .mods: ModsView(library: model.modLibrary, gameLanguage: nil)
                case .achievements: AchievementsSettingsView(model: model)
                case .saves: SavesSettingsView(model: model)
                case .guide: UserGuideView()
                case .settings: SettingsView(model: model)
                case .game: GameHostView(gameDir: model.paths.game.path)
                }
            }
            // the game is a page of the path as well: a path and an isPresented destination side by
            // side can lose the one or the other
            .onChange(of: model.playing, initial: true) {
                if model.playing { if path.last != .game { path = [.game] } } else { path.removeAll { $0 == .game } }
            }
            .onChange(of: path) { if model.playing, !path.contains(.game) { model.playing = false } }
            .task { await update.check() }
            // again when a page closes (mods, saves), a sync has brought saves, or the app comes back
            .task(id: [path.isEmpty, cloud.busy, scenePhase == .active, model.playing]) {
                if path.isEmpty, !model.playing { await info.refresh(model.paths) }
            }
            #if FF7_ONDEVICE_BUILDER
            .sheet(isPresented: $updateSheet) { AppUpdateSheet(update: update) }
            #endif
            .onAppear {
                LogBundle.refreshFolder()
                if LogBundle.lastSessionCrashed(), let id = LogBundle.crashID(), id != crashOffered {
                    crashOffered = id
                    crashOffer = true
                } else if !model.playing, let next = WhatsNew.pending {
                    whatsNew = WhatsNewItem(version: next.version, points: next.points)
                }
            }
            .sheet(item: $whatsNew, onDismiss: WhatsNew.markSeen) { item in
                WhatsNewView(version: item.version, points: item.points)
            }
            .alert("Continue where you left off?", isPresented: Binding(get: { model.resumeOffer != nil },
                                                                         set: { if !$0 { model.resumeOffer = nil } }),
                   presenting: model.resumeOffer) { _ in
                Button("Continue") { model.answerResume(true) }
                Button("Start Normally", role: .destructive) { model.answerResume(false) }
            } message: { info in
                Text("\(info.location.isEmpty ? "Your game" : info.location) · \(info.playTime) played · \(info.savedAt.formatted(.relative(presentation: .named))). FF7Recomp kept your place when it last left the screen. Start Normally deletes it.")
            }
            .alert("FF7Recomp closed unexpectedly", isPresented: $crashOffer) {
                Button("Share logs") { crashZip = try? LogBundle.makeZip() }
                Button("Report a Problem") { crashReport = true }
                Button("Not now", role: .cancel) {}
            } message: {
                Text("The game crashed last time. Its logs say where: send a report and they go with it, to help fix it.")
            }
            .alert("Steam Cloud saves", isPresented: Binding(get: { cloud.changed != nil },
                                                             set: { if !$0 { cloud.changed = nil } })) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(cloud.changed ?? "")
            }
            .sheet(isPresented: $crashReport) { ReportView(afterCrash: true) }
            .sheet(item: $crashZip) { url in
                ShareSheet(items: [url]).ignoresSafeArea()
            }
        }
    }
}

#Preview {
    LauncherRootView()
}

/// What's New, as the sheet's item.
private struct WhatsNewItem: Identifiable {
    let version: String
    let points: [WhatsNew.Point]
    var id: String { version }
}
