import AppKit
import Foundation

/// The Builder keeps itself up to date from GitHub: at launch it asks for the latest release, and
/// when it is newer than this one, "Update and restart" downloads its Mac zip, unpacks it beside
/// this app, swaps the two and opens the new one. The player's builds, Steam download and work
/// folder live outside the app, so they stay. A Builder macOS runs from a read-only copy (opened
/// straight from Downloads) can't replace itself: it says to move it to Applications, or opens
/// the release to download by hand.
@MainActor
final class SelfUpdate: ObservableObject {
    enum State: Equatable {
        case idle
        case available(version: String, size: Int64)
        case downloading(Double)
        case installing
        case failed(String)
    }

    static let latestURL = URL(string: "https://api.github.com/repos/eepykith/ff7-recomp-ios/releases/latest")!
    static let releasesPage = URL(string: "https://github.com/eepykith/ff7-recomp-ios/releases/latest")!
    /// Unpacked updates wait in folders named so beside the app; a new Builder clears them.
    static let workPrefix = ".FF7Recomp Builder update"

    @Published private(set) var state: State = .idle
    private var asset: URL?
    private var page = SelfUpdate.releasesPage
    private var download: URLSessionDownloadTask?
    private var observation: NSKeyValueObservation?

    /// This Builder's release: written by tools/package_builder.sh (keeps a letter: "0.7a"),
    /// else the app's version.
    let current: String = {
        if let url = Bundle.main.url(forResource: "release-version", withExtension: nil),
           let s = try? String(contentsOf: url, encoding: .utf8) {
            return s.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0"
    }()

    private var appURL: URL { Bundle.main.bundleURL }
    /// macOS runs a downloaded app it hasn't been moved from a read-only, random place.
    var translocated: Bool { appURL.path.contains("/AppTranslocation/") }

    func check() async {
        clearLeftovers()
        var request = URLRequest(url: Self.latestURL, timeoutInterval: 15)
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.setValue("FF7Recomp-Builder", forHTTPHeaderField: "User-Agent")
        guard let (data, response) = try? await URLSession.shared.data(for: request),
              (response as? HTTPURLResponse)?.statusCode == 200,
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let tag = json["tag_name"] as? String,
              Self.newer(tag, than: current) else { return }
        if let html = json["html_url"] as? String, let url = URL(string: html) { page = url }
        let assets = json["assets"] as? [[String: Any]] ?? []
        guard let zip = assets.first(where: {
            let name = $0["name"] as? String ?? ""
            return name.hasPrefix("FF7Recomp-Builder-Mac-") && name.hasSuffix(".zip")
        }), let link = zip["browser_download_url"] as? String, let url = URL(string: link) else { return }
        asset = url
        let version = tag.hasPrefix("v") ? String(tag.dropFirst()) : tag
        state = .available(version: version, size: (zip["size"] as? NSNumber)?.int64Value ?? 0)
    }

    func openReleasePage() { NSWorkspace.shared.open(page) }

    func update() {
        guard let asset else { return }
        if translocated {
            state = .failed("macOS is running this Builder from a read-only copy. Move FF7Recomp Builder to your Applications folder, open it from there and update again.")
            return
        }
        let parent = appURL.deletingLastPathComponent()
        guard FileManager.default.isWritableFile(atPath: parent.path) else {
            state = .failed("The Builder can't write to \((parent.path as NSString).abbreviatingWithTildeInPath). Move it to a folder of yours (Applications) and update again, or download the new Builder by hand.")
            return
        }
        state = .downloading(0)
        let task = URLSession.shared.downloadTask(with: asset) { [weak self] file, response, error in
            // the file is gone once this returns: move it first
            var kept: URL?
            if let file, (response as? HTTPURLResponse)?.statusCode == 200 {
                let dest = FileManager.default.temporaryDirectory.appendingPathComponent("FF7Recomp-Builder-update.zip")
                try? FileManager.default.removeItem(at: dest)
                if (try? FileManager.default.moveItem(at: file, to: dest)) != nil { kept = dest }
            }
            if (error as? URLError)?.code == .cancelled { return }
            let message = error?.localizedDescription
            Task { @MainActor in
                guard let self else { return }
                if let kept { self.install(kept) } else { self.state = .failed("The download didn't finish\(message.map { ": \($0)" } ?? ""). Try again later.") }
            }
        }
        observation = task.progress.observe(\.fractionCompleted) { [weak self] p, _ in
            let f = p.fractionCompleted
            Task { @MainActor in
                if case .downloading = self?.state { self?.state = .downloading(f) }
            }
        }
        download = task
        task.resume()
    }

    func cancel() {
        download?.cancel()
        download = nil
        state = .idle
        Task { await check() }
    }

    /// Unpacks beside the app (the same disk, so the swap is a rename), swaps, opens the new one.
    private func install(_ zip: URL) {
        state = .installing
        let app = appURL
        let parent = app.deletingLastPathComponent()
        Task.detached(priority: .userInitiated) {
            let fm = FileManager.default
            let work = parent.appendingPathComponent("\(Self.workPrefix) \(UUID().uuidString.prefix(8))")
            do {
                try fm.createDirectory(at: work, withIntermediateDirectories: true)
                try Self.run("/usr/bin/ditto", ["-x", "-k", zip.path, work.path])
                try? fm.removeItem(at: zip)
                guard let fresh = try fm.contentsOfDirectory(at: work, includingPropertiesForKeys: nil)
                    .first(where: { $0.pathExtension == "app" }) else {
                    throw NSError(domain: "SelfUpdate", code: 1, userInfo: [NSLocalizedDescriptionKey: "the download holds no app"])
                }
                try? Self.run("/usr/bin/xattr", ["-dr", "com.apple.quarantine", fresh.path])
                try Self.run("/usr/bin/codesign", ["--verify", "--deep", "--strict", fresh.path])
                // the running app moves aside (it keeps running), the new one takes its name
                try fm.moveItem(at: app, to: work.appendingPathComponent("old.app"))
                do {
                    try fm.moveItem(at: fresh, to: app)
                } catch {
                    try? fm.moveItem(at: work.appendingPathComponent("old.app"), to: app)
                    throw error
                }
                try Self.run("/usr/bin/open", ["-n", app.path])
                await MainActor.run { NSApp.terminate(nil) }
            } catch {
                try? fm.removeItem(at: work)
                let message = error.localizedDescription
                await MainActor.run { self.state = .failed("The update couldn't be put in place (\(message)). Download the new Builder by hand.") }
            }
        }
    }

    /// Folders an earlier update left beside the app (the old Builder among them).
    private func clearLeftovers() {
        let parent = appURL.deletingLastPathComponent()
        guard let items = try? FileManager.default.contentsOfDirectory(at: parent, includingPropertiesForKeys: nil, options: []) else { return }
        for item in items where item.lastPathComponent.hasPrefix(Self.workPrefix) {
            try? FileManager.default.removeItem(at: item)
        }
    }

    nonisolated private static func run(_ tool: String, _ args: [String]) throws {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: tool)
        p.arguments = args
        p.standardOutput = FileHandle.nullDevice
        p.standardError = FileHandle.nullDevice
        try p.run()
        p.waitUntilExit()
        guard p.terminationStatus == 0 else {
            throw NSError(domain: "SelfUpdate", code: Int(p.terminationStatus),
                          userInfo: [NSLocalizedDescriptionKey: "\((tool as NSString).lastPathComponent) failed"])
        }
    }

    /// `a` is a later release than `b` ("v0.12" > "0.11.1", "0.7a" > "0.7").
    nonisolated static func newer(_ a: String, than b: String) -> Bool {
        func parts(_ s: String) -> ([Int], String) {
            var t = s.trimmingCharacters(in: .whitespacesAndNewlines)
            if t.hasPrefix("v") { t.removeFirst() }
            let digits = t.prefix { $0.isNumber || $0 == "." }
            return (digits.split(separator: ".").compactMap { Int($0) }, String(t.dropFirst(digits.count)).lowercased())
        }
        let (na, la) = parts(a), (nb, lb) = parts(b)
        for i in 0..<max(na.count, nb.count) {
            let x = i < na.count ? na[i] : 0, y = i < nb.count ? nb[i] : 0
            if x != y { return x > y }
        }
        return la > lb
    }
}
