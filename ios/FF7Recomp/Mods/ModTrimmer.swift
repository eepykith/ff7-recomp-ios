import Foundation

/// Mod Trimmer (FF7Recomp for Android 2.0.12, #106): deletes, for good, the files of a mod that
/// its chosen options never use, to save storage. The engine core decides which and rewrites an
/// .iro safely (src/mods/mod_trim.cpp). A trimmed mod's options are locked to the values it was
/// trimmed with: mods/trimmed.json keeps them with the mod's stamp, so a mod installed again
/// (updated, or replaced) is no longer trimmed and its options are free again.
enum ModTrimmer {
    struct Result: Decodable {
        var error: String?
        var kind: String?
        var files: Int64 = 0
        var bytes: Int64 = 0
        var keptFiles: Int64?
        var keptBytes: Int64?
        var dropped: [String]?
        var kept: [String]?
    }

    /// Only the full app (the game built in) can trim: the mod layer is the engine's.
    static var available: Bool { EngineBridge.hasGameCode }

    /// What trimming the mod with these options would remove (run false), or remove it. Slow:
    /// call off the main thread.
    static func trim(mod: URL, options: [String: Int], run: Bool) -> Result {
        let ids = options.keys.sorted()
        let values = ids.map { Int32(options[$0] ?? 0) }
        let cIDs = ids.map { strdup($0) }
        defer { cIDs.forEach { free($0) } }
        var ptrs: [UnsafePointer<CChar>?] = cIDs.map { UnsafePointer($0) }
        let raw: UnsafeMutablePointer<CChar>? = ptrs.withUnsafeMutableBufferPointer { idp in
            values.withUnsafeBufferPointer { vp in
                ff7_mod_trim(mod.path, idp.baseAddress, vp.baseAddress, Int32(ids.count),
                             mod.deletingLastPathComponent().path, run ? 1 : 0)
            }
        }
        guard let raw else { return Result(error: "Trimming needs the game built in.") }
        defer { free(raw) }
        return (try? JSONDecoder().decode(Result.self, from: Data(String(cString: raw).utf8)))
            ?? Result(error: "The trimmer's answer could not be read.")
    }

    /// The running trim: done and total (bytes for an archive, files for a folder).
    static func progress() -> (done: UInt64, total: UInt64) {
        var d: UInt64 = 0, t: UInt64 = 0
        ff7_mod_trim_progress(&d, &t)
        return (d, t)
    }

    static func cancel() { ff7_mod_trim_cancel() }

    // MARK: trimmed.json

    private struct Mark: Codable { var stamp: String; var options: [String: Int]; var bytes: Int64 }

    private static func store(_ mods: URL) -> URL { mods.appendingPathComponent("trimmed.json") }

    private static func read(_ mods: URL) -> [String: Mark] {
        guard let data = try? Data(contentsOf: store(mods)) else { return [:] }
        return (try? JSONDecoder().decode([String: Mark].self, from: data)) ?? [:]
    }

    private static func write(_ marks: [String: Mark], _ mods: URL) {
        guard let data = try? JSONEncoder().encode(marks) else { return }
        try? data.write(to: store(mods), options: .atomic)
    }

    /// The options the mod was trimmed with, or nil if it is not trimmed (or was installed again).
    static func locked(mods: URL, file: String) -> [String: Int]? {
        guard let m = read(mods)[file.lowercased()],
              m.stamp == ModCacheRefresh.stamp(mods.appendingPathComponent(file)) else { return nil }
        return m.options
    }

    /// Marks the mod trimmed with these options (every option's value).
    static func mark(mods: URL, file: String, options: [String: Int], bytes: Int64) {
        var all = read(mods)
        all[file.lowercased()] = Mark(stamp: ModCacheRefresh.stamp(mods.appendingPathComponent(file)),
                                      options: options, bytes: bytes)
        write(all, mods)
    }

    /// Drops the mod's mark (it was deleted).
    static func forget(mods: URL, file: String) {
        var all = read(mods)
        if all.removeValue(forKey: file.lowercased()) != nil { write(all, mods) }
    }

    static func size(_ b: Int64) -> String {
        ByteCountFormatter.string(fromByteCount: b, countStyle: .file)
    }

    #if DEBUG
    /// -FF7TrimDryRun (debug builds): what trimming each installed mod with its default options
    /// would remove, into the event log; nothing is deleted.
    static func dryRunAll(mods: URL) {
        guard ProcessInfo.processInfo.arguments.contains("-FF7TrimDryRun") else { return }
        DispatchQueue.global().async {
            let items = (try? FileManager.default.contentsOfDirectory(at: mods.resolvingSymlinksInPath(), includingPropertiesForKeys: nil)) ?? []
            for m in items where m.pathExtension.lowercased() == "iro" || (try? m.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true {
                let r = trim(mod: m, options: [:], run: false)
                EventLog.write("[trim] \(m.lastPathComponent): \(r.error ?? "ok") kind=\(r.kind ?? "?") remove \(r.files) files \(r.bytes) B, keep \(r.keptFiles ?? 0) files; dropped \(r.dropped ?? [])")
            }
        }
    }
    #endif
}
