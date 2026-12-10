import Foundation

/// Ready-made setups (from FF7Recomp for Android 2.0): mod lists put together as a whole, each
/// a tap away. A setup names catalog mods (7th Heaven catalog IDs) in load order, top first,
/// with option choices; using one makes a profile and downloads what is missing. Only catalog
/// mods can be named: a setup never points at a download of its own.
///
/// The list is `setups/setups.json` in this repository. The app carries a copy (`bundled`)
/// and refreshes it from the repository, so a new setup does not need a new release.
struct ModSetup: Identifiable, Equatable {
    struct Item: Equatable {
        var catalogID: String          // lower case
        var name: String
        var options: [String: Int] = [:]   // option ID (lower case) → value
    }

    var id: String
    var name: String
    var summary = ""
    var description = ""
    var tested = ""
    var mods: [Item] = []
}

final class ModSetups: @unchecked Sendable {
    static let url = URL(string: "https://raw.githubusercontent.com/eepykith/ff7-recomp-ios/main/setups/setups.json")!
    static let format = 1

    private let cache: URL
    private let lock = NSLock()
    private var _list: [ModSetup] = []
    var list: [ModSetup] { lock.withLock { _list } }

    init(paths: AppPaths) {
        cache = paths.root.appendingPathComponent("catalogs", isDirectory: true).appendingPathComponent("setups.json")
        load()
    }

    /// The fetched copy if it reads, else the one in the app.
    func load() {
        if let data = try? Data(contentsOf: cache), let l = try? Self.parse(data), !l.isEmpty {
            lock.withLock { _list = l }
            return
        }
        let l = (try? Self.parse(Data(Self.bundled.utf8))) ?? []
        lock.withLock { _list = l }
    }

    /// Fetches the repository's list. Nil, or what went wrong (the list in use stays).
    func refresh() async -> String? {
        do {
            var req = URLRequest(url: Self.url)
            req.cachePolicy = .reloadIgnoringLocalCacheData
            req.timeoutInterval = 20
            let (data, resp) = try await URLSession.shared.data(for: req)
            if let h = resp as? HTTPURLResponse, h.statusCode != 200 { return "the setups list answered \(h.statusCode)" }
            let l = try Self.parse(data)            // only a list that reads replaces the cache
            if l.isEmpty { return "the setups list is empty" }
            try FileManager.default.createDirectory(at: cache.deletingLastPathComponent(), withIntermediateDirectories: true)
            try data.write(to: cache, options: .atomic)
            lock.withLock { _list = l }
            return nil
        } catch {
            return error.localizedDescription
        }
    }

    enum ParseError: Error, LocalizedError {
        case newer
        var errorDescription: String? { "a newer setups format: update FF7Recomp" }
    }

    static func parse(_ data: Data) throws -> [ModSetup] {
        struct J: Decodable {
            struct M: Decodable { var id: String; var name: String?; var options: [String: Int]? }
            struct S: Decodable {
                var id: String; var name: String
                var summary: String?; var description: String?; var tested: String?
                var mods: [M]?
            }
            var format: Int?
            var setups: [S]
        }
        let j = try JSONDecoder().decode(J.self, from: data)
        if (j.format ?? 0) > format { throw ParseError.newer }
        return j.setups.map { s in
            ModSetup(id: s.id, name: s.name, summary: s.summary ?? "", description: s.description ?? "",
                     tested: s.tested ?? "",
                     mods: (s.mods ?? []).map { m in
                         var opts: [String: Int] = [:]
                         for (k, v) in m.options ?? [:] { opts[k.lowercased()] = v }
                         return .init(catalogID: m.id.lowercased(), name: m.name ?? m.id, options: opts)
                     })
        }
    }
}

// MARK: Setup plans

/// What a profile made from a setup still waits for: the setup's order (catalog IDs) and the
/// mods not downloaded yet, with their option choices. `Profiles/.setups.json`, by profile name.
/// When one finishes downloading it takes its place in that profile (`ModSetupPlans.place`).
struct ModSetupPlan: Codable, Equatable {
    struct Waiting: Codable, Equatable {
        var id: String
        var name: String
        var options: [String: Int]
    }
    var order: [String]
    var waiting: [Waiting]
}

struct ModSetupPlans {
    let profiles: ModProfiles
    private var file: URL { profiles.dir.appendingPathComponent(".setups.json") }

    func all() -> [String: ModSetupPlan] {
        (try? Data(contentsOf: file)).flatMap { try? JSONDecoder().decode([String: ModSetupPlan].self, from: $0) } ?? [:]
    }

    private func write(_ plans: [String: ModSetupPlan]) {
        try? FileManager.default.createDirectory(at: profiles.dir, withIntermediateDirectories: true)
        if plans.isEmpty { try? FileManager.default.removeItem(at: file); return }
        if let data = try? JSONEncoder().encode(plans) { try? data.write(to: file, options: .atomic) }
    }

    func plan(for profile: String) -> ModSetupPlan? { all()[profile.lowercased()] }

    func set(_ plan: ModSetupPlan?, for profile: String) {
        var p = all()
        p[profile.lowercased()] = plan?.waiting.isEmpty == false ? plan : nil
        write(p)
    }

    func rename(_ old: String, to new: String) {
        var p = all()
        guard let plan = p.removeValue(forKey: old.lowercased()) else { return }
        p[new.lowercased()] = plan
        write(p)
    }

    /// True if a profile other than `except` waits for the mod.
    func otherWaits(for id: String, except: String) -> Bool {
        all().contains { $0.key != except.lowercased() && $0.value.waiting.contains { $0.id == id.lowercased() } }
    }

    /// The active profile's waiting mods that are installed now take their places: switched on
    /// with the setup's options, after the setup's mod before them. `fileOf` maps a catalog ID
    /// to its library file. True if the mod list changed (saved).
    @discardableResult
    func place(library: ModLibrary, fileOf: (String) -> String?) -> Bool {
        let active = profiles.active
        guard var plan = plan(for: active) else { return false }
        var loaded = library.load()
        var changed = false
        for w in plan.waiting {
            guard let file = fileOf(w.id),
                  let from = loaded.mods.firstIndex(where: { $0.fileName.caseInsensitiveCompare(file) == .orderedSame })
            else { continue }
            var item = loaded.mods.remove(at: from)
            item.enabled = true
            for (k, v) in w.options {
                if let i = item.options.firstIndex(where: { $0.id == k }) { item.options[i].value = v }
                else { item.options.append(.init(id: k, value: v)) }
            }
            loaded.mods.insert(item, at: Self.position(of: w.id, order: plan.order, in: loaded.mods, fileOf: fileOf))
            plan.waiting.removeAll { $0.id == w.id }
            changed = true
        }
        guard changed else { return false }
        try? library.save(loaded.mods, language: loaded.language ?? "en")
        set(plan, for: active)
        return true
    }

    /// Where a setup mod goes: after the nearest setup mod before it that is in the list, else
    /// before the nearest one after it, else first.
    static func position(of id: String, order: [String], in mods: [ModItem], fileOf: (String) -> String?) -> Int {
        func index(_ other: String) -> Int? {
            guard let f = fileOf(other) else { return nil }
            return mods.firstIndex { $0.fileName.caseInsensitiveCompare(f) == .orderedSame }
        }
        guard let k = order.firstIndex(of: id) else { return 0 }
        for other in order[..<k].reversed() { if let i = index(other) { return i + 1 } }
        for other in order[(k + 1)...] { if let i = index(other) { return i } }
        return 0
    }
}

extension ModSetups {
    /// The app's copy of setups/setups.json (keep the two the same).
    static let bundled = #"""
    {
      "format": 1,
      "setups": [
        {
          "id": "remastered",
          "name": "Remastered",
          "summary": "The full modern look: voice acting, remastered music, new models, field textures and AI-upscaled movies.",
          "description": "Finishing Touch and Enhanced Stock UI for the menus, Echo-S voice acting, Cosmo Memory and the Arranged Soundtrack, ChaOS character models, Cosmos Limit Break field textures and the SYW Unified movies. A large download: keep about 14 GB free, and expect long downloads on a phone.",
          "mods": [
            { "id": "c706f3c9-b6e2-41c6-a603-b8c2b03cbb4b", "name": "[Tsunamods] Finishing Touch" },
            { "id": "2b49d831-6556-41df-9ddb-d1a6e937f548", "name": "[Tsunamods] Enhanced Stock UI" },
            { "id": "ed5a8c57-56bf-4cf1-acfa-8e5347f27463", "name": "[Tsunamods] Arranged Soundtrack" },
            { "id": "2e4c6623-97b9-4d5c-b2f3-b4f24f06a911", "name": "[Tsunamods] Cosmo Memory" },
            { "id": "09e81530-3f09-46b9-831b-df431b8f319c", "name": "[Tsunamods] Echo-S" },
            { "id": "7c6a0289-ae89-411d-836a-531e78938401", "name": "Cosmos Limit Break" },
            { "id": "7d42b459-ce44-40cc-b4b2-4ba6301538d4", "name": "ChaOS" },
            { "id": "50000000-5555-ff75-5775-734000000005", "name": "[Tsunamods] SYW Unified FMV" }
          ]
        },
        {
          "id": "lite",
          "name": "Remastered Lite",
          "summary": "Sharper battles, spells and world map with the remastered menus and music, in about 1 GB.",
          "description": "Enhanced Stock UI, the Arranged Soundtrack and the SYW Unified battle, spell, world map and minigame textures. For phones with less space; the field keeps its original look.",
          "mods": [
            { "id": "2b49d831-6556-41df-9ddb-d1a6e937f548", "name": "[Tsunamods] Enhanced Stock UI" },
            { "id": "ed5a8c57-56bf-4cf1-acfa-8e5347f27463", "name": "[Tsunamods] Arranged Soundtrack" },
            { "id": "50000000-5555-ff75-5775-700000000001", "name": "[Tsunamods] SYW Unified Battle Textures" },
            { "id": "50000000-5555-ff75-5775-700000000003", "name": "[Tsunamods] SYW Unified Spells Textures" },
            { "id": "50000000-5555-ff75-5775-700000000006", "name": "[Tsunamods] SYW Unified WorldMap Textures" },
            { "id": "50000000-5555-ff75-5775-720000000004", "name": "[Tsunamods] SYW Unified Minigame Textures" }
          ]
        },
        {
          "id": "chibi",
          "name": "Chibi",
          "summary": "The original's charm, redrawn: NinoStyle chibi characters on the field and in battle.",
          "description": "NinoStyle Chibi Field Models and NinoStyle Battle Models, with Enhanced Stock UI and the Arranged Soundtrack.",
          "mods": [
            { "id": "2b49d831-6556-41df-9ddb-d1a6e937f548", "name": "[Tsunamods] Enhanced Stock UI" },
            { "id": "ed5a8c57-56bf-4cf1-acfa-8e5347f27463", "name": "[Tsunamods] Arranged Soundtrack" },
            { "id": "2b25060c-c60e-426e-ac46-f85439e903e2", "name": "NinoStyle Chibi Field Models" },
            { "id": "2b25060c-c60e-426e-ac46-f85439e903e3", "name": "NinoStyle Battle Models" }
          ]
        },
        {
          "id": "original",
          "name": "Original game",
          "summary": "FINAL FANTASY VII as it shipped: every mod off.",
          "description": "Your mods stay installed; this profile just has them all off. Switch back to another profile at any time.",
          "mods": []
        }
      ]
    }
    """#
}
