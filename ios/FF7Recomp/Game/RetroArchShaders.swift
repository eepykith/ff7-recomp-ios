import Foundation

/// RetroArch shader presets (.slangp) on the game's picture: the engine runs them through
/// librashader's Metal runtime (the core's src/apple/slang_metal.mm), as FF7Recomp for Android
/// does on Vulkan and OpenGL ES (2.0.18, GitHub #114). The engine reads `slang/settings.txt`
/// beside the game folder when the game starts:
///   preset=<absolute path>
///   param <name>=<value>
/// and writes `slang/status.txt` ("on", or why it is off). Presets live under `shaders/`:
/// libretro's own pack, downloaded here into `shaders/slang`.
@MainActor
final class RetroArchShaders: ObservableObject {
    static let shared = RetroArchShaders()

    /// libretro's slang shader pack, the one RetroArch's online updater downloads.
    static let packURL = URL(string: "https://buildbot.libretro.com/assets/frontend/shaders_slang.zip")!
    nonisolated static let presetKey = "ff7.slang.preset"
    /// A preset is chosen (Screen filter then stays off: the preset replaces it).
    nonisolated static var presetChosen: Bool { !(UserDefaults.standard.string(forKey: presetKey) ?? "").isEmpty }
    static func paramsKey(_ preset: String) -> String { "ff7.slang.params." + preset }

    enum Download: Equatable {
        case idle
        case downloading(done: Int64, total: Int64)
        case unpacking(done: UInt64, total: UInt64)
        case failed(String)
    }

    @Published private(set) var download = Download.idle
    @Published private(set) var presets: [String] = []
    /// The chosen preset, relative to `shaders/` ("" = off).
    @Published var preset: String {
        didSet { UserDefaults.standard.set(preset, forKey: Self.presetKey); writeSettings() }
    }

    private let paths: AppPaths
    private var task: Task<Void, Never>?

    init(paths: AppPaths = .standard) {
        self.paths = paths
        preset = UserDefaults.standard.string(forKey: Self.presetKey) ?? ""
        presets = Self.scan(root: paths.shaders)
    }

    var havePack: Bool {
        var dir: ObjCBool = false
        return FileManager.default.fileExists(atPath: paths.shaderPack.appendingPathComponent("crt").path,
                                              isDirectory: &dir) && dir.boolValue
    }

    /// "crt / crt-royale" for "slang/crt/crt-royale.slangp".
    static func label(_ rel: String) -> String {
        var s = rel
        if s.hasPrefix("slang/") { s.removeFirst(6) }
        if s.lowercased().hasSuffix(".slangp") { s.removeLast(7) }
        return s.replacingOccurrences(of: "/", with: " / ")
    }

    // MARK: presets

    func rescan() { presets = Self.scan(root: paths.shaders) }

    /// Every .slangp under `root`, relative to it, sorted.
    nonisolated static func scan(root: URL) -> [String] {
        guard let e = FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil) else { return [] }
        let base = root.standardizedFileURL.path + "/"
        var out: [String] = []
        for case let url as URL in e where url.pathExtension.lowercased() == "slangp" {
            let p = url.standardizedFileURL.path
            if p.hasPrefix(base) { out.append(String(p.dropFirst(base.count))) }
        }
        return out.sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
    }

    // MARK: parameters

    /// One parameter a preset's shaders declare (`#pragma parameter`).
    struct Param: Identifiable, Equatable {
        let name, desc: String
        let initial, min, max, step: Float
        var id: String { name }
    }

    /// The parameters the player changed for this preset.
    func changed(_ preset: String) -> [String: Float] {
        (UserDefaults.standard.dictionary(forKey: Self.paramsKey(preset)) as? [String: Float])
            ?? (UserDefaults.standard.dictionary(forKey: Self.paramsKey(preset)) as? [String: Double])?
                .mapValues { Float($0) } ?? [:]
    }

    func setChanged(_ values: [String: Float], for preset: String) {
        if values.isEmpty { UserDefaults.standard.removeObject(forKey: Self.paramsKey(preset)) }
        else { UserDefaults.standard.set(values.mapValues { Double($0) }, forKey: Self.paramsKey(preset)) }
        if preset == self.preset { writeSettings() }
    }

    /// The preset's parameters, in its shaders' order, with the preset's own values as initial.
    nonisolated static func params(of preset: URL) -> [Param] {
        var keys: [String: String] = [:], from: [String: URL] = [:]
        readPreset(preset, &keys, &from, depth: 0)
        var found: [Param] = [], names = Set<String>(), seen = Set<String>()
        let n = Int(keys["shaders"]?.trimmingCharacters(in: .whitespaces) ?? "") ?? 0
        for i in 0..<n {
            guard let s = keys["shader\(i)"], let base = from["shader\(i)"] else { continue }
            scanShader(resolve(base.deletingLastPathComponent(), s), &found, &names, &seen, depth: 0)
        }
        return found.map { p in
            let v = keys[p.name].flatMap { Float($0.trimmingCharacters(in: .whitespaces)) } ?? p.initial
            return Param(name: p.name, desc: p.desc, initial: v, min: p.min, max: p.max, step: p.step)
        }
    }

    private nonisolated static let pragma = try! NSRegularExpression(
        pattern: #"^\s*#pragma\s+parameter\s+(\w+)\s+"([^"]*)"\s+([-+0-9.eE]+)\s+([-+0-9.eE]+)\s+([-+0-9.eE]+)(?:\s+([-+0-9.eE]+))?"#)
    private nonisolated static let include = try! NSRegularExpression(pattern: #"^\s*#include\s+"([^"]+)""#)
    private nonisolated static let reference = try! NSRegularExpression(pattern: #"^\s*#reference\s+"([^"]+)""#)
    private nonisolated static let keyval = try! NSRegularExpression(pattern: ##"^\s*(\w+)\s*=\s*"?([^"#;]*)"?"##)

    private nonisolated static func groups(_ re: NSRegularExpression, _ line: String) -> [String?]? {
        let ns = line as NSString
        guard let m = re.firstMatch(in: line, range: NSRange(location: 0, length: ns.length)) else { return nil }
        return (0..<m.numberOfRanges).map { m.range(at: $0).location == NSNotFound ? nil : ns.substring(with: m.range(at: $0)) }
    }

    // a preset's keys and the presets it #references (theirs first, its own override them), and
    // the file each key came from (shader paths are relative to it)
    private nonisolated static func readPreset(_ f: URL, _ keys: inout [String: String], _ from: inout [String: URL], depth: Int) {
        guard depth <= 8 else { return }
        let ls = lines(f)
        for l in ls { if let g = groups(reference, l), let r = g[1] { readPreset(resolve(f.deletingLastPathComponent(), r), &keys, &from, depth: depth + 1) } }
        for l in ls where !l.trimmingCharacters(in: .whitespaces).hasPrefix("#") {
            if let g = groups(keyval, l), let k = g[1], let v = g[2] {
                keys[k] = v.trimmingCharacters(in: .whitespaces)
                from[k] = f
            }
        }
    }

    private nonisolated static func scanShader(_ f: URL, _ found: inout [Param], _ names: inout Set<String>,
                                               _ seen: inout Set<String>, depth: Int) {
        guard depth <= 16, seen.insert(f.standardizedFileURL.path).inserted else { return }
        for l in lines(f) {
            if let g = groups(pragma, l), let name = g[1] {
                guard !names.contains(name), let a = g[3].flatMap({ Float($0) }), let lo = g[4].flatMap({ Float($0) }),
                      let hi = g[5].flatMap({ Float($0) }) else { continue }
                names.insert(name)
                found.append(Param(name: name, desc: (g[2] ?? name).trimmingCharacters(in: .whitespaces),
                                   initial: a, min: lo, max: hi, step: g[6].flatMap { Float($0) } ?? 0))
            } else if let g = groups(include, l), let inc = g[1] {
                scanShader(resolve(f.deletingLastPathComponent(), inc), &found, &names, &seen, depth: depth + 1)
            }
        }
    }

    private nonisolated static func resolve(_ dir: URL, _ rel: String) -> URL {
        rel.hasPrefix("/") ? URL(fileURLWithPath: rel) : dir.appendingPathComponent(rel)
    }

    private nonisolated static func lines(_ f: URL) -> [String] {
        guard let d = try? Data(contentsOf: f) else { return [] }
        let s = String(decoding: d, as: UTF8.self)
        return s.components(separatedBy: .newlines)
    }

    func url(of preset: String) -> URL { paths.shaders.appendingPathComponent(preset) }

    // MARK: what the engine reads

    /// Writes slang/settings.txt for the next start: the preset and its changed parameters, or
    /// nothing (off). Called when the choice changes and at Play (the app's container path can
    /// change with an update, and the file holds an absolute path).
    func writeSettings() {
        let dir = paths.slang
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let settings = dir.appendingPathComponent("settings.txt")
        try? FileManager.default.removeItem(at: dir.appendingPathComponent("status.txt"))
        let file = url(of: preset)
        guard !preset.isEmpty, FileManager.default.fileExists(atPath: file.path) else {
            try? FileManager.default.removeItem(at: settings)
            return
        }
        var text = "preset=\(file.path)\n"
        for (k, v) in changed(preset).sorted(by: { $0.key < $1.key }) { text += "param \(k)=\(v)\n" }
        try? text.write(to: settings, atomically: true, encoding: .utf8)
    }

    /// What the engine said about the preset last time: ("on" or why it is off, the preset, detail).
    func lastStatus() -> (what: String, preset: String, detail: String)? {
        let l = Self.lines(paths.slang.appendingPathComponent("status.txt"))
        guard let first = l.first, !first.isEmpty else { return nil }
        return (first, l.count > 1 ? l[1] : "", l.count > 2 ? l[2] : "")
    }

    // MARK: download

    func startDownload() {
        guard task == nil else { return }
        download = .downloading(done: 0, total: 0)
        task = Task { [weak self] in
            let error = await self?.fetchPack()
            guard let self else { return }
            self.task = nil
            self.download = error.map { .failed($0) } ?? .idle
            self.rescan()
            if !self.preset.isEmpty, !self.presets.contains(self.preset) { self.preset = "" }
        }
    }

    func cancelDownload() {
        task?.cancel()
        ff7_unzip_cancel()
    }

    /// Downloads and unpacks libretro's pack into shaders/slang. nil, or what went wrong.
    private func fetchPack() async -> String? {
        let fm = FileManager.default
        let tmp = paths.shaders.appendingPathComponent("slang.part", isDirectory: true)
        try? fm.removeItem(at: tmp)
        do { try fm.createDirectory(at: tmp, withIntermediateDirectories: true) } catch { return error.localizedDescription }
        defer { try? fm.removeItem(at: tmp) }

        let zip = tmp.appendingPathComponent("shaders_slang.zip")
        do {
            var req = URLRequest(url: Self.packURL)
            req.setValue("FF7Recomp", forHTTPHeaderField: "User-Agent")
            let progress = DownloadProgress { [weak self] done, total in
                Task { @MainActor in
                    if case .downloading = self?.download { self?.download = .downloading(done: done, total: total) }
                }
            }
            let (file, response) = try await URLSession.shared.download(for: req, delegate: progress)
            guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
                try? fm.removeItem(at: file)
                return "The server answered \((response as? HTTPURLResponse)?.statusCode ?? 0)."
            }
            try fm.moveItem(at: file, to: zip)
        } catch {
            return Task.isCancelled ? "Cancelled." : error.localizedDescription
        }

        let unpacked = tmp.appendingPathComponent("pack", isDirectory: true)
        download = .unpacking(done: 0, total: 0)
        let poll = Task { [weak self] in
            while !Task.isCancelled {
                var d: UInt64 = 0, t: UInt64 = 0
                ff7_unzip_progress(&d, &t)
                await MainActor.run { self?.download = .unpacking(done: d, total: t) }
                try? await Task.sleep(for: .milliseconds(250))
            }
        }
        let err: String? = await Task.detached {
            var e = [CChar](repeating: 0, count: 512)
            let r = ff7_unzip(zip.path, unpacked.path, &e, e.count)
            return r == 0 ? nil : String(cString: e)
        }.value
        poll.cancel()
        if let err { return err.isEmpty ? "The download didn't unpack." : err }

        // the zip may hold the pack at its top or in one folder
        var top = unpacked
        let inside = (try? fm.contentsOfDirectory(at: unpacked, includingPropertiesForKeys: nil)) ?? []
        if !fm.fileExists(atPath: unpacked.appendingPathComponent("crt").path), inside.count == 1 { top = inside[0] }
        guard fm.fileExists(atPath: top.appendingPathComponent("crt").path) else { return "The download had no shaders." }
        try? fm.removeItem(at: paths.shaderPack)
        do { try fm.moveItem(at: top, to: paths.shaderPack) } catch { return error.localizedDescription }
        return nil
    }
}

/// Reports a download's bytes as they arrive.
private final class DownloadProgress: NSObject, URLSessionTaskDelegate, @unchecked Sendable {
    let report: @Sendable (Int64, Int64) -> Void
    private var watch: NSKeyValueObservation?
    init(_ report: @escaping @Sendable (Int64, Int64) -> Void) { self.report = report }
    func urlSession(_ session: URLSession, didCreateTask task: URLSessionTask) {
        watch = task.progress.observe(\.completedUnitCount) { [report] _, _ in
            report(task.countOfBytesReceived, task.countOfBytesExpectedToReceive)
        }
    }
}

extension AppPaths {
    /// RetroArch shader presets: libretro's pack in shaders/slang (RetroArchShaders).
    var shaders: URL { root.appendingPathComponent("shaders", isDirectory: true) }
    var shaderPack: URL { shaders.appendingPathComponent("slang", isDirectory: true) }
    /// What the engine reads (settings.txt) and writes (status.txt) for the preset: "../slang"
    /// from the game folder, as on Android.
    var slang: URL { root.appendingPathComponent("slang", isDirectory: true) }
}
