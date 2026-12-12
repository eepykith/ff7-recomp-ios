import AppKit
import SwiftUI

/// One window: your game, Build. The IPA it writes holds the game built from your copy
/// and your game's files: for your own devices only.
struct BuilderView: View {
    @StateObject private var builder = Builder()
    @StateObject private var steam = SteamDownloader()
    @StateObject private var selfUpdate = SelfUpdate()
    @State private var pickFolder = false
    @State private var showSteam = false
    @State private var showCode = false
    @State private var confirmRemove = false
    @State private var showLog = false

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text("FF7Recomp Builder").font(.largeTitle.bold())
                    Text("v\(selfUpdate.current)").font(.title2).foregroundStyle(.secondary)
                }
                Text("Builds FF7Recomp for your iPhone or iPad from your own copy of the 2026 Steam re-release of FINAL FANTASY VII (not the 2013 Steam version): the game translated for iOS/iPadOS, with your game files in it, ready to sign and install.")
                    .foregroundStyle(.secondary)
            }

            if selfUpdate.state != .idle {
                updateBanner
            }

            GroupBox {
                VStack(alignment: .leading, spacing: 10) {
                    row(title: "Your game", status: gameStatus) {
                        Button("Download from Steam…") { showSteam = true }
                            .disabled(builder.phase == .building)
                        Button("Choose…") { pickFolder = true }
                            .disabled(builder.phase == .building)
                    }
                    if let folder = builder.gameFolder {
                        Text((folder.path as NSString).abbreviatingWithTildeInPath).font(.caption.monospaced()).foregroundStyle(.secondary).lineLimit(2)
                    }
                    if builder.kit == nil || builder.toolchain == nil || builder.python == nil {
                        Divider()
                        row(title: "Builder", status: (.red, "Parts of this app are missing (engine kit, compiler or Python): download FF7Recomp Builder again.")) { EmptyView() }
                    }
                }
                .padding(6)
            }

            GroupBox {
                VStack(alignment: .leading, spacing: 10) {
                    switch builder.phase {
                    case .idle:
                        Text("The first build takes a while (lifting and compiling the game). The IPA is about 3 GB.")
                            .font(.callout).foregroundStyle(.secondary)
                    case .building:
                        ProgressView(value: builder.progress) { Text(builder.step) } currentValueLabel: {
                            Text("\(Int((builder.progress * 100).rounded())) %")
                        }
                    case .done(let url):
                        Label("FF7Recomp.ipa is ready", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.green).font(.headline)
                        Text((url.path as NSString).abbreviatingWithTildeInPath).font(.caption.monospaced()).foregroundStyle(.secondary)
                        Text("Sign it and install it on your iPhone or iPad (a development profile, AltStore, SideStore…). Open FF7Recomp: it confirms your game files and Play starts the game. Mods unlock once the files are confirmed.")
                            .font(.callout).foregroundStyle(.secondary)
                        Button("Show in Finder") { NSWorkspace.shared.activateFileViewerSelecting([url]) }
                        if SteamDownloader.isDownload(builder.gameFolder), steam.downloadedBytes > 0 {
                            Divider()
                            HStack {
                                Text("The game files downloaded from Steam stay for your next build (\(SteamDownloader.gb(steam.downloadedBytes))).")
                                    .font(.callout).foregroundStyle(.secondary)
                                Spacer()
                                Button("Remove them…") { confirmRemove = true }
                            }
                        }
                    case .failed(let message):
                        Label("The build did not finish", systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(.orange).font(.headline)
                        Text(message).font(.callout).textSelection(.enabled)
                    }
                    HStack {
                        if builder.phase == .building {
                            Button("Stop", role: .destructive) { builder.stop() }
                        } else {
                            Button {
                                saveAs()
                            } label: {
                                Label("Build FF7Recomp.ipa…", systemImage: "hammer.fill")
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.large)
                            .disabled(!builder.canBuild)
                        }
                        Spacer()
                        Toggle("Show log", isOn: $showLog).toggleStyle(.switch).controlSize(.small)
                    }
                }
                .padding(6)
            }

            if showLog {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 1) {
                            ForEach(Array(builder.log.enumerated()), id: \.offset) { i, line in
                                Text(line).font(.caption.monospaced()).textSelection(.enabled).id(i)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .frame(minHeight: 120)
                    .padding(6)
                    .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 6))
                    .onChange(of: builder.log.count) { proxy.scrollTo(builder.log.count - 1) }
                }
            }

            Spacer(minLength: 0)
            GroupBox {
                row(title: "Steam", status: (.secondary, "Sync your saves with Steam Cloud and unlock your FF7 achievements on Steam from your iPhone: FF7Recomp scans a code from here to sign in.")) {
                    Button("Steam Cloud Sync and Achievements Login…") { showCode = true }
                        .disabled(steam.running)
                }
                .padding(6)
            }
            Text("The IPA holds the game built from your copy and your game's files: for your own devices only, never share it. You need your own copy of the 2026 Steam re-release of FINAL FANTASY VII; the 2013 Steam version doesn't work. Not affiliated with Square Enix.")
                .font(.footnote).foregroundStyle(.secondary)
        }
        .padding(24)
        .task { await selfUpdate.check() }
        .sheet(isPresented: $showSteam) {
            SteamDownloadView(steam: steam, onDone: { folder in builder.choose(folder) }, onRemoved: forgetDownload)
        }
        .sheet(isPresented: $showCode) {
            SteamCodeView(steam: steam)
        }
        .removeDownloadDialog(isPresented: $confirmRemove, steam: steam, onRemoved: forgetDownload)
        .fileImporter(isPresented: $pickFolder, allowedContentTypes: [.folder]) { result in
            if case .success(let url) = result { builder.choose(url) }
        }
    }

    /// A newer Builder on GitHub: it downloads and puts itself in place, then opens again.
    private var updateBanner: some View {
        GroupBox {
            HStack(alignment: .center, spacing: 12) {
                Image(systemName: "arrow.down.circle.fill").font(.title2).foregroundStyle(.green)
                VStack(alignment: .leading, spacing: 3) {
                    switch selfUpdate.state {
                    case .available(let version, let size):
                        Text("Builder Update Available - v\(version)").font(.headline)
                        Text("You have \(selfUpdate.current). The update downloads\(size > 0 ? " (" + ByteCountFormatter.string(fromByteCount: size, countStyle: .file) + ")" : ""), replaces this app and opens it again. Your game and builds stay.")
                            .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                    case .downloading(let f):
                        Text("Downloading the new Builder… \(Int((f * 100).rounded())) %").font(.headline)
                        ProgressView(value: f)
                    case .installing:
                        Text("Putting the new Builder in place…").font(.headline)
                        ProgressView()
                    case .failed(let message):
                        Text("The Builder couldn't update itself").font(.headline)
                        Text(message).font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                    case .idle:
                        EmptyView()
                    }
                }
                Spacer(minLength: 8)
                switch selfUpdate.state {
                case .available:
                    Button("Update and Restart") { selfUpdate.update() }
                        .buttonStyle(.borderedProminent)
                        .disabled(builder.phase == .building)
                case .downloading:
                    Button("Cancel") { selfUpdate.cancel() }
                case .failed:
                    Button("Open Release Page") { selfUpdate.openReleasePage() }
                default:
                    EmptyView()
                }
            }
            .padding(6)
        }
    }

    /// The downloaded files are gone: the Builder no longer has them as its game.
    private func forgetDownload() {
        if SteamDownloader.isDownload(builder.gameFolder) { builder.forgetGame() }
    }

    private var gameStatus: (Color, String) {
        switch builder.game {
        case .none: return builder.gameFolder == nil ? (.secondary, "Download it from Steam, or choose your FINAL FANTASY VII Steam Edition folder") : (.secondary, "Checking…")
        case .ok: return (.green, "FINAL FANTASY VII, the 2026 Steam re-release: game program checked")
        case .problem(let text): return (.orange, text)
        }
    }

    private func row<Trailing: View>(title: String, status: (Color, String), @ViewBuilder trailing: () -> Trailing) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title).font(.headline).frame(width: 100, alignment: .leading)
            Text(status.1).foregroundStyle(status.0).fixedSize(horizontal: false, vertical: true)
            Spacer()
            trailing()
        }
    }

    private func saveAs() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "FF7Recomp.ipa"
        panel.allowedContentTypes = [.init(filenameExtension: "ipa") ?? .data]
        panel.directoryURL = FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask).first
        if panel.runModal() == .OK, let url = panel.url { builder.build(to: url) }
    }
}
