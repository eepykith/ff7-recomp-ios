import Foundation

/// Caches made by an older app or from an older copy of a mod are not reused (FF7Recomp for
/// Android 2.0.11, #106). Run at Play, before the game opens the cache:
///   - after an app update (a new build number) the whole mod cache is emptied;
///   - a mod whose file changed since the last Play (replaced, updated, its mod.xml edited)
///     loses its own cache folder, the engine's lower-case file name (the core's mods.cpp).
/// modcache.stamps beside the cache remembers each mod's size and date.
enum ModCacheRefresh {
    static let enabledKey = "ff7.modCacheRefresh"
    private static let versionKey = "ff7.modCacheAppBuild"

    static func run(paths: AppPaths) {
        UserDefaults.standard.register(defaults: [enabledKey: true])
        guard UserDefaults.standard.bool(forKey: enabledKey) else { return }
        let fm = FileManager.default
        let cache = paths.modCache
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "?"
        if UserDefaults.standard.string(forKey: versionKey) != build {
            if fm.fileExists(atPath: cache.path) {
                try? fm.removeItem(at: cache)
                EventLog.write("app updated: mod cache cleared")
            }
            UserDefaults.standard.set(build, forKey: versionKey)
        }
        let stampsFile = paths.root.appendingPathComponent("modcache.stamps")
        var old: [String: String] = [:]
        let hadStamps = fm.fileExists(atPath: stampsFile.path)
        if let text = try? String(contentsOf: stampsFile, encoding: .utf8) {
            for line in text.split(separator: "\n") {
                let parts = line.split(separator: "\t", maxSplits: 1)
                if parts.count == 2 { old[String(parts[0])] = String(parts[1]) }
            }
        }
        var now: [String: String] = [:]
        let mods = (try? fm.contentsOfDirectory(at: paths.mods.resolvingSymlinksInPath(), includingPropertiesForKeys: nil)) ?? []
        for mod in mods where !mod.lastPathComponent.hasPrefix(".") &&
            (mod.pathExtension.lowercased() == "iro" || (try? mod.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true) {
            let key = mod.lastPathComponent.lowercased()
            let st = stamp(mod)
            now[key] = st
            let was = old[key]
            if (was != nil && was != st) || (was == nil && hadStamps) {
                let dir = cache.appendingPathComponent(key)
                if fm.fileExists(atPath: dir.path) {
                    try? fm.removeItem(at: dir)
                    EventLog.write("mod changed: \(mod.lastPathComponent), its cached files cleared")
                }
            }
        }
        let out = now.sorted { $0.key < $1.key }.map { "\($0.key)\t\($0.value)" }.joined(separator: "\n") + "\n"
        try? out.write(to: stampsFile, atomically: true, encoding: .utf8)
    }

    /// A mod file's size and date, or a folder's date with its mod.xml's.
    static func stamp(_ url: URL) -> String {
        let fm = FileManager.default
        func attrs(_ u: URL) -> (Int64, Int64) {
            let a = try? fm.attributesOfItem(atPath: u.path)
            let size = (a?[.size] as? NSNumber)?.int64Value ?? 0
            let date = Int64(((a?[.modificationDate] as? Date)?.timeIntervalSince1970 ?? 0) * 1000)
            return (size, date)
        }
        var isDir: ObjCBool = false
        _ = fm.fileExists(atPath: url.path, isDirectory: &isDir)
        if isDir.boolValue {
            var xml = url.appendingPathComponent("mod.xml")
            if !fm.fileExists(atPath: xml.path) { xml = url.appendingPathComponent("Mod.xml") }
            let d = attrs(url), x = attrs(xml)
            return "d\(d.1)/\(x.0)/\(x.1)"
        }
        let f = attrs(url)
        return "f\(f.0)/\(f.1)"
    }
}
