import Foundation

/// Mod profiles: several mod lists (load order, which mods are on, their options) to switch
/// between, such as a full overhaul for one playthrough and the original look for another.
///
/// Each profile is a profile.xml of its own in `mods/Profiles/<name>.xml` (FF7Recomp › Mods ›
/// Profiles in the Files app). The active one is also `mods/profile.xml`, the file the engine
/// reads, so the engine is unchanged: switching copies the chosen profile over it, and every
/// save of the mod list copies it back (ModLibrary.save). Mods are stored once and shared.
/// `Profiles/.active` names the active profile.
struct ModProfiles {
    /// The folder's name in the mods folder; the library doesn't list it as a mod.
    static let folder = "Profiles"
    static let defaultName = "Default"
    static let maxNameLength = 40

    let paths: AppPaths
    private var fm: FileManager { .default }

    var dir: URL { paths.mods.appendingPathComponent(Self.folder, isDirectory: true) }
    private var activeFile: URL { dir.appendingPathComponent(".active") }

    func url(of name: String) -> URL { dir.appendingPathComponent(name + ".xml") }

    /// The profiles' names, sorted.
    func names() -> [String] {
        let files = (try? fm.contentsOfDirectory(atPath: dir.path)) ?? []
        return files.filter { !$0.hasPrefix(".") && $0.lowercased().hasSuffix(".xml") }
            .map { String($0.dropLast(4)) }
            .sorted { $0.localizedStandardCompare($1) == .orderedAscending }
    }

    /// The active profile: the one `.active` names, if it is still there; else the first.
    var active: String {
        let all = names()
        let saved = (try? String(contentsOf: activeFile, encoding: .utf8))?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if let saved, let found = all.first(where: { $0.caseInsensitiveCompare(saved) == .orderedSame }) {
            return found
        }
        return all.first ?? Self.defaultName
    }

    /// The first time (no profiles yet): the current mod list becomes the Default profile.
    func prepare() throws {
        guard names().isEmpty else { return }
        try fm.createDirectory(at: dir, withIntermediateDirectories: true)
        let current = (try? Data(contentsOf: paths.modProfile))
            ?? Data(ModProfileXML.serialize(ModProfile()).utf8)
        try current.write(to: url(of: Self.defaultName), options: .atomic)
        try setActive(Self.defaultName)
    }

    /// Copies the mod list (profile.xml) into the active profile.
    func keepActive() throws {
        try prepare()
        guard let data = try? Data(contentsOf: paths.modProfile) else { return }
        try data.write(to: url(of: active), options: .atomic)
    }

    /// Makes `name` the mod list: the current one is kept in its profile first.
    func switchTo(_ name: String) throws {
        try keepActive()
        let data = try Data(contentsOf: url(of: name))
        _ = try ModProfileXML.parse(data)      // a broken file must not replace the mod list
        try data.write(to: paths.modProfile, options: .atomic)
        try setActive(name)
    }

    /// Saves a new profile (it doesn't become active). The name must be valid (`check`).
    func create(_ name: String, profile: ModProfile) throws {
        try prepare()
        try ModProfileXML.write(profile, to: url(of: name))
    }

    func rename(_ old: String, to new: String) throws {
        let wasActive = active == old
        // Only the case changes: move through another name (the folder may ignore case).
        let step = url(of: ".renaming-" + UUID().uuidString)
        try fm.moveItem(at: url(of: old), to: step)
        try fm.moveItem(at: step, to: url(of: new))
        if wasActive { try setActive(new) }
        ModSetupPlans(profiles: self).rename(old, to: new)
    }

    /// Deletes a profile (not the last one). Deleting the active one switches to another.
    func delete(_ name: String) throws {
        let all = names()
        guard all.count > 1 else { return }
        if active == name, let next = all.first(where: { $0 != name }) {
            let data = try Data(contentsOf: url(of: next))
            try data.write(to: paths.modProfile, options: .atomic)
            try setActive(next)
        }
        try fm.removeItem(at: url(of: name))
        ModSetupPlans(profiles: self).set(nil, for: name)
    }

    /// Why a name can't be used, or nil. `except` is the profile being renamed.
    func check(_ name: String, except: String? = nil) -> String? {
        if name.isEmpty { return "Type a name." }
        if name.count > Self.maxNameLength { return "Use \(Self.maxNameLength) characters or fewer." }
        if name.hasPrefix(".") || name.contains("/") || name.contains(":") || name.contains("\\") {
            return "A name can't start with a dot or contain / \\ or :."
        }
        let taken = names().contains { $0.caseInsensitiveCompare(name) == .orderedSame && $0 != except }
        return taken ? "There's already a profile called \(name)." : nil
    }

    static func clean(_ name: String) -> String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func setActive(_ name: String) throws {
        try Data(name.utf8).write(to: activeFile, options: .atomic)
    }
}
