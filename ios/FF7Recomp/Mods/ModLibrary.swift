import Foundation

/// Display metadata from a mod's `mod.xml` (`<ModInfo>`: ID, Name, Author, Version,
/// Category, Description). Read for folder mods only; IRO archives are read by the C++ mod
/// layer once it is bridged (P4).
struct ModInfo: Equatable {
    var id: String?
    var name: String?
    var author: String?
    var version: String?
    var category: String?
    var description: String?
    /// The mod's settings (7th Heaven's configuration screen), from <ConfigOption>.
    var options: [ModOptionDef] = []

    /// Read with the game's own mod layer (folder or .iro, src/ios_mods/ff7_ios_modinfo.cpp);
    /// nil in the launcher alone or when the mod has no readable mod.xml.
    static func native(path: String) -> ModInfo? {
        guard let c = path.withCString({ ff7_ios_mod_info_json($0) }) else { return nil }
        defer { free(c) }
        struct J: Decodable {
            struct V: Decodable { var value: Int; var name: String? }
            struct O: Decodable { var id: String; var name: String?; var type: String?; var `default`: Int?; var description: String?; var values: [V]? }
            var error: String?; var hasModXml: Bool?
            var id: String?; var name: String?; var author: String?; var version: String?; var category: String?; var description: String?
            var options: [O]?
        }
        guard let j = try? JSONDecoder().decode(J.self, from: Data(String(cString: c).utf8)),
              j.error == nil, j.hasModXml == true else { return nil }
        func v(_ s: String?) -> String? { (s?.isEmpty ?? true) ? nil : s }
        return ModInfo(id: v(j.id), name: v(j.name), author: v(j.author), version: v(j.version),
                       category: v(j.category), description: v(j.description),
                       options: (j.options ?? []).map { o in
                           ModOptionDef(id: o.id.lowercased(), name: v(o.name) ?? o.id, type: o.type ?? "",
                                        description: o.description ?? "", defaultValue: o.default ?? 0,
                                        values: (o.values ?? []).map { ($0.value, v($0.name) ?? "\($0.value)") })
                       })
    }

    static func parse(_ data: Data) -> ModInfo? {
        var bytes = data
        if bytes.starts(with: [0xEF, 0xBB, 0xBF]) { bytes = bytes.dropFirst(3) }
        let delegate = Delegate()
        let parser = XMLParser(data: Data(bytes))
        parser.delegate = delegate
        guard parser.parse(), delegate.sawRoot else { return nil }
        return delegate.info
    }

    private final class Delegate: NSObject, XMLParserDelegate {
        var info = ModInfo()
        var sawRoot = false
        private var depth = 0
        private var text = ""

        func parser(_ parser: XMLParser, didStartElement name: String, namespaceURI: String?,
                    qualifiedName: String?, attributes: [String: String] = [:]) {
            depth += 1
            if depth == 1, name == "ModInfo" { sawRoot = true }
            text = ""
        }

        func parser(_ parser: XMLParser, foundCharacters string: String) { text += string }

        func parser(_ parser: XMLParser, didEndElement name: String, namespaceURI: String?, qualifiedName: String?) {
            if depth == 2 {
                let value = text.trimmingCharacters(in: .whitespacesAndNewlines)
                let v = value.isEmpty ? nil : value
                switch name {
                case "ID": info.id = v
                case "Name": info.name = v
                case "Author": info.author = v
                case "Version": info.version = v
                case "Category": info.category = v
                case "Description": info.description = v
                default: break
                }
            }
            text = ""
            depth -= 1
        }
    }
}

/// One of a mod's settings: a switch (Bool) or a choice of values (List).
struct ModOptionDef: Equatable, Identifiable {
    var id: String
    var name: String
    var type: String
    var description: String
    var defaultValue: Int
    var values: [(value: Int, name: String)]
    var isBool: Bool { type.caseInsensitiveCompare("Bool") == .orderedSame || values.isEmpty }

    static func == (a: ModOptionDef, b: ModOptionDef) -> Bool {
        a.id == b.id && a.name == b.name && a.defaultValue == b.defaultValue && a.values.map(\.value) == b.values.map(\.value)
    }
}

/// One mod in the library: a `.iro` archive or a folder in `AppPaths.mods`.
struct ModItem: Identifiable, Equatable {
    enum Kind: String { case iro = "IRO archive", folder = "Folder" }

    /// File or folder name inside the mods folder; also the profile's `Path`.
    var fileName: String
    var kind: Kind
    var enabled: Bool
    var options: [ModProfile.Option]
    var info: ModInfo?

    var id: String { fileName.lowercased() }

    /// The chosen value of an option, or its default.
    func value(of option: ModOptionDef) -> Int {
        options.first { $0.id == option.id }?.value ?? option.defaultValue
    }
    var displayName: String {
        if let name = info?.name { return name }
        return kind == .iro ? String(fileName.dropLast(4)) : fileName
    }
}

enum ModLibraryError: Error, LocalizedError, Equatable {
    case notAMod(String)
    var errorDescription: String? {
        switch self {
        case .notAMod(let name):
            return "\(name) is not a mod. Import a 7th Heaven .iro archive or a mod folder."
        }
    }
}

/// The mods folder and its profile: scanning, importing, removing and saving the order.
final class ModLibrary {
    let paths: AppPaths
    private let fm = FileManager.default

    init(paths: AppPaths = .standard) {
        self.paths = paths
    }

    static func isIRO(_ name: String) -> Bool { name.lowercased().hasSuffix(".iro") }

    /// The saved mod lists (ModProfiles); the active one is profile.xml.
    var profiles: ModProfiles { ModProfiles(paths: paths) }

    /// The Profiles folder sits in the mods folder but isn't a mod.
    static func isProfilesFolder(_ name: String) -> Bool {
        name.caseInsensitiveCompare(ModProfiles.folder) == .orderedSame
    }

    /// The saved profile's mods that are still present, in saved order, then any new ones
    /// found in the folder (disabled, sorted by name). Returns the profile language too.
    func load() -> (language: String?, mods: [ModItem]) {
        let profile = (try? Data(contentsOf: paths.modProfile)).flatMap { try? ModProfileXML.parse($0) }
        let present = presentEntries()
        var byKey: [String: (name: String, kind: ModItem.Kind)] = [:]
        for p in present { byKey[p.name.lowercased()] = p }

        var items: [ModItem] = []
        var used = Set<String>()
        for entry in profile?.mods ?? [] {
            let key = entry.path.lowercased()
            guard let found = byKey[key], !used.contains(key) else { continue }
            used.insert(key)
            items.append(ModItem(fileName: found.name, kind: found.kind, enabled: entry.enabled,
                                 options: entry.options, info: info(for: found.name, kind: found.kind)))
        }
        for p in present where !used.contains(p.name.lowercased()) {
            items.append(ModItem(fileName: p.name, kind: p.kind, enabled: false, options: [],
                                 info: info(for: p.name, kind: p.kind)))
        }
        return (profile?.language, items)
    }

    func save(_ mods: [ModItem], language: String) throws {
        let profile = ModProfile(
            language: language,
            mods: mods.map { .init(path: $0.fileName, enabled: $0.enabled, options: $0.options) }
        )
        try ModProfileXML.write(profile, to: paths.modProfile)
        try profiles.keepActive()
    }

    /// Copies a `.iro` file or a mod folder into the mods folder, replacing one of the same
    /// name (an update keeps its place in the profile). One picked in that folder itself, which is
    /// FF7Recomp › Mods in Files, is in place already. Returns the stored name.
    @discardableResult
    func importMod(from url: URL) throws -> String {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }

        var isDir: ObjCBool = false
        _ = fm.fileExists(atPath: url.path, isDirectory: &isDir)
        let name = url.lastPathComponent
        guard isDir.boolValue || Self.isIRO(name), name != "profile.xml", !name.hasPrefix("."),
              !Self.isProfilesFolder(name) else {
            throw ModLibraryError.notAMod(name)
        }
        try fm.createDirectory(at: paths.mods, withIntermediateDirectories: true)
        // the mods folder itself, or one it is in
        if isDir.boolValue, isInside(paths.mods, url) { throw ModLibraryError.notAMod(name) }
        // Same mod under different case: replace it.
        let existing = ((try? fm.contentsOfDirectory(atPath: paths.mods.path)) ?? [])
            .filter { $0.lowercased() == name.lowercased() }
            .map { paths.mods.appendingPathComponent($0) }
        if let same = existing.first(where: { isSame($0, url) }) { return same.lastPathComponent }
        // The whole copy first, and only then the old one goes: it may hold what was picked (a mod's
        // folder inside a folder of the same name), or the copy may fail.
        let scratch = fm.temporaryDirectory.appendingPathComponent(Self.scratchPrefix + UUID().uuidString, isDirectory: true)
        try fm.createDirectory(at: scratch, withIntermediateDirectories: true)
        defer { Self.discard(scratch) }
        let copy = scratch.appendingPathComponent(name)
        try fm.copyItem(at: url, to: copy)
        Self.makeMovable(copy)
        // the old one steps aside, and comes back should the new one not get in
        var aside: [(from: URL, to: URL)] = []
        do {
            for old in existing {
                let to = scratch.appendingPathComponent("old-\(aside.count)")
                Self.makeMovable(old)
                try fm.moveItem(at: old, to: to)
                aside.append((old, to))
            }
            try fm.moveItem(at: copy, to: paths.mods.appendingPathComponent(name))
        } catch {
            for a in aside { try? fm.moveItem(at: a.to, to: a.from) }
            throw error
        }
        return name
    }

    private static let scratchPrefix = "import-"

    /// At start-up: copies left by an import that was cut short, which nothing else shows.
    static func sweepImports(in tmp: URL = FileManager.default.temporaryDirectory) {
        let fm = FileManager.default
        for name in (try? fm.contentsOfDirectory(atPath: tmp.path)) ?? [] where name.hasPrefix(scratchPrefix) {
            discard(tmp.appendingPathComponent(name))
        }
    }

    /// Removes it, with any locked file or folder in it.
    private static func discard(_ url: URL) {
        let fm = FileManager.default
        guard (try? fm.removeItem(at: url)) == nil else { return }
        for case let u as URL in fm.enumerator(at: url, includingPropertiesForKeys: nil) ?? .init() { makeMovable(u) }
        try? fm.removeItem(at: url)
    }

    /// A copy keeps the lock of a file (a USB drive's read-only mark) and a folder's permissions, and
    /// with those it can't be moved, or removed later.
    private static func makeMovable(_ url: URL) {
        let fm = FileManager.default
        try? fm.setAttributes([.immutable: false], ofItemAtPath: url.path)
        var isDir: ObjCBool = false
        if fm.fileExists(atPath: url.path, isDirectory: &isDir), isDir.boolValue,
           let mode = (try? fm.attributesOfItem(atPath: url.path))?[.posixPermissions] as? Int, mode & 0o200 == 0 {
            try? fm.setAttributes([.posixPermissions: mode | 0o700], ofItemAtPath: url.path)
        }
    }

    /// The same file or folder, whatever way its path is written (the mods folder is a link).
    private func isSame(_ a: URL, _ b: URL) -> Bool {
        func id(_ u: URL) -> NSObjectProtocol? {
            (try? u.resolvingSymlinksInPath().resourceValues(forKeys: [.fileResourceIdentifierKey]))?.fileResourceIdentifier
        }
        guard let a = id(a), let b = id(b) else { return false }
        return a.isEqual(b)
    }

    /// `url` is `folder` or somewhere in it.
    private func isInside(_ url: URL, _ folder: URL) -> Bool {
        var up = url.resolvingSymlinksInPath()
        while true {
            if isSame(up, folder) { return true }
            let next = up.deletingLastPathComponent()
            if next.path == up.path || up.path == "/" { return false }
            up = next
        }
    }

    func remove(_ fileName: String) throws {
        let url = paths.mods.appendingPathComponent(fileName)
        if fm.fileExists(atPath: url.path) { try fm.removeItem(at: url) }
        ModTrimmer.forget(mods: paths.mods, file: fileName)
    }

    private func presentEntries() -> [(name: String, kind: ModItem.Kind)] {
        let names = (try? fm.contentsOfDirectory(atPath: paths.mods.path)) ?? []
        return names.sorted { $0.localizedStandardCompare($1) == .orderedAscending }.compactMap { name in
            if name.hasPrefix(".") || Self.isProfilesFolder(name) { return nil }
            var isDir: ObjCBool = false
            guard fm.fileExists(atPath: paths.mods.appendingPathComponent(name).path, isDirectory: &isDir) else { return nil }
            if isDir.boolValue { return (name, .folder) }
            return Self.isIRO(name) ? (name, .iro) : nil
        }
    }

    private func info(for name: String, kind: ModItem.Kind) -> ModInfo? {
        if let native = ModInfo.native(path: paths.mods.appendingPathComponent(name).path) { return native }
        guard kind == .folder else { return nil }
        let dir = paths.mods.appendingPathComponent(name)
        // mod.xml's name is case-insensitive in the core (resolve_ci).
        let file = ((try? fm.contentsOfDirectory(atPath: dir.path)) ?? []).first { $0.lowercased() == "mod.xml" }
        guard let file, let data = fm.contents(atPath: dir.appendingPathComponent(file).path) else { return nil }
        return ModInfo.parse(data)
    }
}
