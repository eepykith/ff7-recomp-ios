import SwiftUI
import UniformTypeIdentifiers

@MainActor
final class ModsModel: ObservableObject {
    @Published private(set) var mods: [ModItem] = []
    @Published var errorMessage: String?
    @Published private(set) var importing = false
    /// The enabled mods as the game loads them: overlaps, Forbid/Require (full app only).
    @Published private(set) var report = ModConflicts.Report()
    /// How much room each mod takes, and what is free (ModStorage).
    @Published private(set) var storage = ModStorage()
    /// The saved mod lists and the one in use (ModProfiles).
    @Published private(set) var profiles: [String] = []
    @Published private(set) var activeProfile = ModProfiles.defaultName
    /// Mods the active profile's setup still waits for (names).
    @Published private(set) var waiting: [String] = []

    let library: ModLibrary
    /// The game's language, if known; falls back to the saved profile's.
    private let gameLanguage: String?
    private(set) var language = "en"

    init(library: ModLibrary, gameLanguage: String?) {
        self.library = library
        self.gameLanguage = gameLanguage
        reload()
    }

    var enabledCount: Int { mods.filter(\.enabled).count }

    func reload() {
        let loaded = library.load()
        language = gameLanguage ?? loaded.language ?? "en"
        mods = loaded.mods
        save()   // records newly found mods and the game language
        refreshProfiles()
        measure()
    }

    // MARK: Profiles

    private var store: ModProfiles { library.profiles }

    private func refreshProfiles() {
        profiles = store.names()
        activeProfile = store.active
        waiting = ModSetupPlans(profiles: store).plan(for: activeProfile)?.waiting.map(\.name) ?? []
    }

    /// Why a profile name can't be used, or nil.
    func checkProfileName(_ name: String, except: String? = nil) -> String? {
        store.check(ModProfiles.clean(name), except: except)
    }

    func switchProfile(to name: String) {
        guard name != activeProfile else { return }
        do {
            try store.switchTo(name)
            // a mod its setup waited for came while another profile was in use
            ModSetupPlans(profiles: store).place(library: library, fileOf: DownloadQueue.shared.installedFile)
        } catch {
            errorMessage = "Could not switch to \(name): \(error.localizedDescription)"
        }
        reload()
        keepTrimmedOptions()
    }

    /// A new profile, then switches to it: the same mods in the same order, all switched off
    /// (the original game), or a copy of the one in use.
    func newProfile(_ rawName: String, copy: Bool) {
        let name = ModProfiles.clean(rawName)
        if let why = store.check(name) { errorMessage = why; return }
        let entries: [ModProfile.Entry] = mods.map {
            .init(path: $0.fileName, enabled: copy && $0.enabled, options: $0.options)
        }
        do {
            try store.create(name, profile: ModProfile(language: language, mods: entries))
        } catch {
            errorMessage = "Could not make the profile: \(error.localizedDescription)"
            return
        }
        switchProfile(to: name)
    }

    func renameProfile(_ old: String, to rawName: String) {
        let name = ModProfiles.clean(rawName)
        guard name != old else { return }
        if let why = store.check(name, except: old) { errorMessage = why; return }
        do { try store.rename(old, to: name) } catch { errorMessage = error.localizedDescription }
        refreshProfiles()
    }

    func deleteProfile(_ name: String) {
        let wasActive = name == activeProfile
        do { try store.delete(name) } catch { errorMessage = error.localizedDescription }
        if wasActive { reload(); keepTrimmedOptions() } else { refreshProfiles() }
    }

    /// A trimmed mod only has the files for the options it was trimmed with (ModTrimmer): a
    /// profile that chose others gets the trimmed ones back, and is told so.
    private func keepTrimmedOptions() {
        var changed: [String] = []
        for i in mods.indices {
            guard let lock = trimLock(mods[i]), let defs = mods[i].info?.options, !defs.isEmpty else { continue }
            let wanted = chosenOptions(mods[i])
            guard defs.contains(where: { lock[$0.id] != nil && lock[$0.id] != wanted[$0.id] }) else { continue }
            mods[i].options = defs.compactMap { d in
                let v = lock[d.id] ?? mods[i].value(of: d)
                return v == d.defaultValue ? nil : ModProfile.Option(id: d.id, value: v)
            }
            changed.append(mods[i].displayName)
        }
        guard !changed.isEmpty else { return }
        save()
        errorMessage = "\(changed.joined(separator: ", ")) \(changed.count == 1 ? "was" : "were") trimmed, so \(changed.count == 1 ? "its" : "their") options stay as trimmed in this profile too."
    }

    func measure() {
        let items = mods.map { (id: $0.id, file: $0.fileName) }
        let dir = library.paths.mods
        Task {
            let s = await ModStorage.measure(mods: dir, items: items)
            self.storage = s
        }
    }

    func check() {
        let profile = library.paths.modProfile
        let catalog = DownloadQueue.shared.catalog
        Task.detached(priority: .utility) {
            let r = ModConflicts.report(profile: profile, catalog: catalog)
            await MainActor.run { self.report = r }
        }
    }

    func setEnabled(_ mod: ModItem, _ enabled: Bool) {
        guard let i = mods.firstIndex(where: { $0.id == mod.id }) else { return }
        mods[i].enabled = enabled
        save()
    }

    func move(from source: IndexSet, to destination: Int) {
        mods.move(fromOffsets: source, toOffset: destination)
        save()
    }

    /// Moves one mod by `by` places (negative: up, toward winning), or to the top.
    func move(_ mod: ModItem, by: Int) {
        guard let i = mods.firstIndex(where: { $0.id == mod.id }) else { return }
        let to = max(0, min(mods.count - 1, i + by))
        guard to != i else { return }
        let m = mods.remove(at: i)
        mods.insert(m, at: to)
        save()
    }

    /// A drag that ended (iOS 27's reorderable list): the dragged mods go before `before`, or last.
    func reorder(moving ids: [String], before: String?) {
        let moving = Set(ids)
        guard !moving.isEmpty else { return }
        var moved: [ModItem] = []
        mods.removeAll { m in
            guard moving.contains(m.id) else { return false }
            moved.append(m)
            return true
        }
        let at = before.flatMap { id in mods.firstIndex { $0.id == id } } ?? mods.endIndex
        mods.insert(contentsOf: moved, at: at)
        save()
    }

    func delete(at offsets: IndexSet) {
        // a mod whose file could not be removed keeps its place, options and load order
        var removed = IndexSet()
        for i in offsets {
            do { try library.remove(mods[i].fileName); removed.insert(i) } catch { errorMessage = error.localizedDescription }
        }
        mods.remove(atOffsets: removed)
        save()
        DownloadQueue.shared.libraryChanged()      // the catalog no longer counts it as installed
    }

    func delete(_ mod: ModItem) {
        guard let i = mods.firstIndex(where: { $0.id == mod.id }) else { return }
        delete(at: IndexSet(integer: i))
    }

    /// The options a trimmed mod is locked to (ModTrimmer), or nil.
    func trimLock(_ mod: ModItem) -> [String: Int]? {
        ModTrimmer.locked(mods: library.paths.mods, file: mod.fileName)
    }

    func url(of mod: ModItem) -> URL { library.paths.mods.appendingPathComponent(mod.fileName) }

    /// Every option of the mod with its chosen value (what a trim keeps).
    func chosenOptions(_ mod: ModItem) -> [String: Int] {
        var o: [String: Int] = [:]
        for def in mod.info?.options ?? [] { o[def.id] = mod.value(of: def) }
        return o
    }

    /// Set one of a mod's options (saved in the profile; the game reads it when it starts).
    func setOption(_ mod: ModItem, _ option: ModOptionDef, _ value: Int) {
        guard let i = mods.firstIndex(where: { $0.id == mod.id }) else { return }
        mods[i].options.removeAll { $0.id == option.id }
        if value != option.defaultValue { mods[i].options.append(.init(id: option.id, value: value)) }
        save()
    }

    func handleImport(_ result: Result<[URL], Error>) {
        switch result {
        case .failure(let error):
            errorMessage = error.localizedDescription
        case .success(let urls):
            importing = true
            let library = library
            Task.detached(priority: .userInitiated) {
                var failures: [String] = []
                for url in urls {
                    do { try library.importMod(from: url) } catch { failures.append(error.localizedDescription) }
                }
                await MainActor.run {
                    self.importing = false
                    self.reload()
                    if !failures.isEmpty { self.errorMessage = failures.joined(separator: "\n") }
                }
            }
        }
    }

    #if DEBUG
    func addSampleMods() {
        do { try SampleData.importSampleMods(into: library) } catch { errorMessage = error.localizedDescription }
        reload()
    }
    #endif

    private func save() {
        defer { check() }
        do {
            try library.save(mods, language: language)
        } catch {
            errorMessage = "Could not save the mod profile: \(error.localizedDescription)"
        }
    }
}

/// 7th Heaven mods: Get Mods (the catalogs), enable/disable and priority order, saved to
/// `mods/profile.xml`, which the game reads when it starts; the conflict report.
struct ModsView: View {
    @StateObject private var model: ModsModel
    @State private var showImporter = false

    init(library: ModLibrary, gameLanguage: String?) {
        _model = StateObject(wrappedValue: ModsModel(library: library, gameLanguage: gameLanguage))
    }

    @ObservedObject private var queue = DownloadQueue.shared
    @State private var optionsFor: ModItem?
    @State private var deleting: ModItem?
    @State private var profilePrompt: ProfilePrompt?
    @State private var profileName = ""
    @State private var deletingProfile: String?

    private enum ProfilePrompt: Identifiable {
        case new, duplicate, rename
        var id: Self { self }
        var title: String {
            switch self {
            case .new: return "New Profile"
            case .duplicate: return "Duplicate Profile"
            case .rename: return "Rename Profile"
            }
        }
        var message: String {
            switch self {
            case .new: return "The same mods in the same order, all switched off: the original game. Switch on the ones you want."
            case .duplicate: return "A copy of this profile: the same mods switched on, in the same order, with the same options."
            case .rename: return ""
            }
        }
    }

    var body: some View {
        List {
            Section {
                NavigationLink {
                    CatalogView(queue: queue)
                } label: {
                    HStack {
                        Label("Get Mods", systemImage: "arrow.down.circle")
                        Spacer()
                        if queue.isBusy {
                            ProgressView()
                        } else if !queue.catalog.updates.isEmpty {
                            Text("\(queue.catalog.updates.count) update\(queue.catalog.updates.count == 1 ? "" : "s")")
                                .font(.caption.bold()).foregroundStyle(.orange)
                        }
                    }
                }
                NavigationLink {
                    SetupsView(queue: queue)
                } label: {
                    Label("Ready-made Setups", systemImage: "wand.and.stars")
                }
            } footer: {
                Text("Browse 7th Heaven's catalogs and download mods into FF7Recomp › Mods, or pick a ready-made setup: a set of mods in the right order, as a profile of its own.")
            }
            if !model.mods.isEmpty || model.profiles.count > 1 {
                profileSection
            }
            if !model.report.lines.isEmpty {
                Section {
                    DisclosureGroup {
                        ForEach(model.report.lines) { w in
                            Label(w.text, systemImage: w.serious ? "exclamationmark.triangle.fill" : "info.circle")
                                .font(.caption)
                                .foregroundStyle(w.serious ? .orange : .secondary)
                        }
                    } label: {
                        Label(reportTitle, systemImage: model.report.problems > 0 ? "exclamationmark.triangle.fill" : "square.on.square")
                            .foregroundStyle(model.report.problems > 0 ? .orange : .primary)
                    }
                }
            }
            if !model.mods.isEmpty, model.storage.measured {
                Section {
                    ModStorageBar(storage: model.storage,
                                  names: Dictionary(model.mods.map { ($0.id, $0.displayName) }, uniquingKeysWith: { a, _ in a }))
                } header: {
                    Text("Storage")
                }
            }
            if model.mods.isEmpty {
                ContentUnavailableView {
                    Label("No mods", systemImage: "puzzlepiece.extension")
                } description: {
                    Text("Get mods from 7th Heaven's catalogs above, import .iro archives or mod folders, or put them in FF7Recomp › Mods in the Files app.")
                } actions: {
                    Button("Import Mods…") { showImporter = true }
                        .buttonStyle(.borderedProminent)
                }
            } else {
                Section {
                    if #available(iOS 27, *) {
                        // drag a mod to move it, no Edit mode (iOS 27)
                        ForEach(model.mods) { mod in row(mod) }
                            .reorderable()
                            .onDelete(perform: model.delete)
                    } else {
                        ForEach(model.mods) { mod in row(mod) }
                            .onMove(perform: model.move)
                            .onDelete(perform: model.delete)
                    }
                } header: {
                    Text("Load order · \(model.enabledCount) of \(model.mods.count) on")
                } footer: {
                    Text(reorderHelp + " Where two mods replace the same game file, the higher one wins (shown under each mod). Changes apply the next time the game starts.")
                }
            }
        }
        .modifier(ModReorder(model: model))
        .navigationTitle("Mods")
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                if model.importing { ProgressView() }
                if #unavailable(iOS 27), !model.mods.isEmpty { EditButton() }
                Menu {
                    Button {
                        showImporter = true
                    } label: {
                        Label("Import Mods…", systemImage: "square.and.arrow.down")
                    }
                    #if DEBUG
                    Button("Add sample mods (debug)") { model.addSampleMods() }
                    #endif
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("Add mods")
            }
        }
        .fileImporter(
            isPresented: $showImporter,
            allowedContentTypes: [.iroArchive, .folder],
            allowsMultipleSelection: true
        ) { result in
            model.handleImport(result)
        }
        .alert("Mods", isPresented: Binding(
            get: { model.errorMessage != nil },
            set: { if !$0 { model.errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(model.errorMessage ?? "")
        }
        .refreshable { model.reload() }
        .onReceive(NotificationCenter.default.publisher(for: .ff7ModsChanged)) { _ in model.reload() }
        .sheet(item: $optionsFor) { mod in
            NavigationStack { ModOptionsView(model: model, modID: mod.id) }
        }
        .alert(profilePrompt?.title ?? "", isPresented: Binding(
            get: { profilePrompt != nil }, set: { if !$0 { profilePrompt = nil } })) {
            TextField("Name", text: $profileName)
            Button(profilePrompt == .rename ? "Rename" : "Make") { finishProfilePrompt() }
                .disabled(model.checkProfileName(profileName, except: profilePrompt == .rename ? model.activeProfile : nil) != nil)
            Button("Cancel", role: .cancel) { profilePrompt = nil }
        } message: {
            Text(profilePrompt?.message ?? "")
        }
        .confirmationDialog("Delete the profile \(deletingProfile ?? "")?", isPresented: Binding(
            get: { deletingProfile != nil }, set: { if !$0 { deletingProfile = nil } }), titleVisibility: .visible) {
            Button("Delete Profile", role: .destructive) {
                if let p = deletingProfile { model.deleteProfile(p) }
                deletingProfile = nil
            }
            Button("Cancel", role: .cancel) { deletingProfile = nil }
        } message: {
            Text("Only its list of mods, their order and options are deleted. The mods stay, and so do your saves.")
        }
        .confirmationDialog("Delete \(deleting?.displayName ?? "")?", isPresented: Binding(
            get: { deleting != nil }, set: { if !$0 { deleting = nil } }), titleVisibility: .visible) {
            Button("Delete", role: .destructive) { if let m = deleting { model.delete(m) }; deleting = nil }
            Button("Cancel", role: .cancel) { deleting = nil }
        } message: {
            Text("It's removed from FF7Recomp › Mods. You can download it again from Get Mods.")
        }
    }

    private var profileSection: some View {
        Section {
            Picker(selection: Binding(get: { model.activeProfile }, set: { model.switchProfile(to: $0) })) {
                ForEach(model.profiles, id: \.self) { Text($0).tag($0) }
            } label: {
                Label("Profile", systemImage: "square.stack.3d.up")
            }
            .pickerStyle(.menu)
            Menu {
                Button { startProfilePrompt(.new) } label: { Label("New Profile…", systemImage: "plus") }
                Button { startProfilePrompt(.duplicate) } label: { Label("Duplicate…", systemImage: "plus.square.on.square") }
                Button { startProfilePrompt(.rename) } label: { Label("Rename…", systemImage: "pencil") }
                if model.profiles.count > 1 {
                    Button(role: .destructive) { deletingProfile = model.activeProfile } label: {
                        Label("Delete…", systemImage: "trash")
                    }
                }
            } label: {
                Label("Manage Profiles", systemImage: "ellipsis.circle")
            }
            if !model.waiting.isEmpty {
                Label {
                    Text("Waiting for \(model.waiting.count == 1 ? "1 download" : "\(model.waiting.count) downloads"): \(model.waiting.joined(separator: ", ")). Each one switches on in its place when it finishes.")
                        .font(.footnote).foregroundStyle(.secondary)
                } icon: {
                    Image(systemName: "arrow.down.circle.dotted").foregroundStyle(.secondary)
                }
            }
        } header: {
            Text("Profile")
        } footer: {
            Text("Each profile keeps its own load order, switches and options; mods are stored once, so a profile takes no extra room. All profiles share your saves: a save made with a gameplay mod such as Echo-S may play differently without it.")
        }
    }

    private func startProfilePrompt(_ kind: ProfilePrompt) {
        switch kind {
        case .new: profileName = ""
        case .duplicate: profileName = model.activeProfile + " copy"
        case .rename: profileName = model.activeProfile
        }
        profilePrompt = kind
    }

    private func finishProfilePrompt() {
        guard let kind = profilePrompt else { return }
        profilePrompt = nil
        switch kind {
        case .new: model.newProfile(profileName, copy: false)
        case .duplicate: model.newProfile(profileName, copy: true)
        case .rename: model.renameProfile(model.activeProfile, to: profileName)
        }
    }

    private var reorderHelp: String {
        if #available(iOS 27, *) { return "Touch and hold a mod, then drag it to change the order; or touch and hold for Move up and Move down." }
        return "Tap Edit to drag mods into order, or touch and hold a mod for Move up and Move down."
    }

    private func row(_ mod: ModItem) -> some View {
        let position = (model.mods.firstIndex { $0.id == mod.id } ?? 0) + 1
        return ModRow(mod: mod, position: position, count: model.mods.count,
                      size: model.storage.sizes[mod.id], sizeColour: model.storage.colour(of: mod.id),
                      onOptions: { optionsFor = mod }, onDelete: { deleting = mod },
                      onMove: { model.move(mod, by: $0) },
                      notes: model.report.perMod[mod.fileName.lowercased()] ?? [],
                      update: queue.catalog.installedByFile(mod.fileName).flatMap { queue.catalog.byID($0.id) }
                          .map(queue.catalog.updateAvailable) ?? false) { model.setEnabled(mod, $0) }
    }

    private var reportTitle: String {
        let r = model.report
        if r.problems > 0 { return "\(r.problems) problem\(r.problems == 1 ? "" : "s") with your mods" }
        return "\(r.overlaps) overlap\(r.overlaps == 1 ? "" : "s") between mods"
    }
}

private struct ModRow: View {
    let mod: ModItem
    var position = 0
    var count = 0
    var size: Int64? = nil
    var sizeColour: Color? = nil
    var onOptions: () -> Void = {}
    var onDelete: () -> Void = {}
    var onMove: (Int) -> Void = { _ in }
    var notes: [String] = []
    var update = false
    let onToggle: (Bool) -> Void

    var body: some View {
        Toggle(isOn: Binding(get: { mod.enabled }, set: onToggle)) {
            HStack(alignment: .top, spacing: 10) {
            Text("\(position)")
                .font(.caption.monospacedDigit().bold())
                .foregroundStyle(mod.enabled ? Color.accentColor : Color.secondary)
                .frame(minWidth: 18)
                .padding(.top, 2)
                .accessibilityLabel("Position \(position)")
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(mod.displayName)
                        .font(.body)
                        .lineLimit(1)
                    Spacer(minLength: 4)
                    ModSizeBadge(bytes: size, colour: sizeColour)
                }
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                if update {
                    Text("Update available in Get Mods").font(.caption2.bold()).foregroundStyle(.orange)
                }
                ForEach(notes.prefix(2), id: \.self) { n in
                    Text(n).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                }
                if let n = mod.info?.options.count, n > 0 {
                    Text("\(n) option\(n == 1 ? "" : "s") · touch and hold to change")
                        .font(.caption2).foregroundStyle(.tint).lineLimit(1)
                }
            }
            }
        }
        .contextMenu {
            Button(action: onOptions) {
                Label((mod.info?.options.isEmpty ?? true) ? "About this mod" : "Options…", systemImage: "slider.horizontal.3")
            }
            if position > 1 {
                Button { onMove(-count) } label: { Label("Move to top", systemImage: "arrow.up.to.line") }
                Button { onMove(-1) } label: { Label("Move up", systemImage: "arrow.up") }
            }
            if position < count {
                Button { onMove(1) } label: { Label("Move down", systemImage: "arrow.down") }
            }
            Button(role: .destructive, action: onDelete) { Label("Delete", systemImage: "trash") }
        }
    }

    private var subtitle: String {
        var parts: [String] = []
        if let category = mod.info?.category { parts.append(category) }
        if let author = mod.info?.author { parts.append(author) }
        if let version = mod.info?.version { parts.append("v\(version)") }
        parts.append(mod.kind == .iro ? mod.fileName : mod.kind.rawValue)
        return parts.joined(separator: " · ")
    }
}

/// A mod's settings (7th Heaven's configuration screen): switches and choices from its mod.xml,
/// saved in the profile; the game applies them when it starts.
private struct ModOptionsView: View {
    @ObservedObject var model: ModsModel
    let modID: String
    @Environment(\.dismiss) private var dismiss
    @State private var trimming = false

    private var mod: ModItem? { model.mods.first { $0.id == modID } }

    var body: some View {
        List {
            if let mod {
                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(mod.displayName).font(.headline)
                        let facts = [mod.info?.category, mod.info?.author, mod.info?.version.map { "v\($0)" }].compactMap { $0 }
                        if !facts.isEmpty { Text(facts.joined(separator: " · ")).font(.caption).foregroundStyle(.secondary) }
                        if let d = mod.info?.description, !d.isEmpty {
                            Text(d).font(.callout).padding(.top, 4)
                        }
                    }
                    .padding(.vertical, 4)
                    Toggle("Switched on", isOn: Binding(get: { mod.enabled }, set: { model.setEnabled(mod, $0) }))
                }
                let options = mod.info?.options ?? []
                let lock = model.trimLock(mod)
                if options.isEmpty {
                    Section { Text("This mod has no options.").foregroundStyle(.secondary) }
                } else {
                    Section {
                        ForEach(options) { option in
                            OptionRow(option: option, value: mod.value(of: option)) { model.setOption(mod, option, $0) }
                        }
                        .disabled(lock != nil)
                    } header: {
                        Text("Options")
                    } footer: {
                        Text(lock != nil
                             ? "This mod was trimmed with these options, so they can't change: the files for the others are gone. Install the mod again to choose other options."
                             : "Changes apply the next time the game starts.")
                    }
                    if ModTrimmer.available && lock == nil {
                        Section {
                            Button("Trim…") { trimming = true }
                        } footer: {
                            Text("Deletes the files these options never use, to save storage. The options are then locked until you install the mod again.")
                        }
                    }
                    if lock == nil, mod.options.contains(where: { o in options.contains { $0.id == o.id } }) {
                        Section {
                            Button("Reset to defaults") {
                                for o in options { model.setOption(mod, o, o.defaultValue) }
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Options")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        .sheet(isPresented: $trimming) {
            if let mod { NavigationStack { ModTrimView(model: model, mod: mod) } }
        }
    }
}

/// Mod Trimmer: what trimming would remove, then (on confirm) removing it.
private struct ModTrimView: View {
    @ObservedObject var model: ModsModel
    let mod: ModItem
    @Environment(\.dismiss) private var dismiss
    private enum Stage { case checking, preview(ModTrimmer.Result), trimming, done(ModTrimmer.Result) }
    @State private var stage = Stage.checking
    @State private var confirm = false
    @State private var progress = 0.0

    var body: some View {
        List {
            Section {
                Text(mod.displayName).font(.headline)
            }
            switch stage {
            case .checking:
                Section { HStack { ProgressView(); Text("Checking which files the options use…").foregroundStyle(.secondary) } }
            case .preview(let r):
                if let e = r.error {
                    Section { Text(e).foregroundStyle(.red) }
                } else if r.files == 0 {
                    Section { Text("Nothing to trim: these options use every file of the mod.") }
                } else {
                    Section {
                        LabeledContent("Remove", value: "\(r.files) files, \(ModTrimmer.size(r.bytes))")
                        if let kf = r.keptFiles, let kb = r.keptBytes {
                            LabeledContent("Keep", value: "\(kf) files, \(ModTrimmer.size(kb))")
                        }
                    } footer: {
                        Text("Files for options you didn't choose. Kept whatever the options: files the frame rate, language or other mods can switch on, and the mod's own pictures.")
                    }
                    if let d = r.dropped, !d.isEmpty {
                        Section("Folders removed") { ForEach(d, id: \.self) { Text($0).font(.caption.monospaced()) } }
                    }
                    Section {
                        Button("Trim \(ModTrimmer.size(r.bytes))", role: .destructive) { confirm = true }
                    } footer: {
                        Text("This can't be undone: the mod's options stay as they are until you install it again.")
                    }
                }
            case .trimming:
                Section {
                    ProgressView(value: progress)
                    Text("Trimming…").foregroundStyle(.secondary)
                }
            case .done(let r):
                Section {
                    if let e = r.error { Text(e).foregroundStyle(.red) }
                    if r.files > 0 { Text("Removed \(r.files) files, \(ModTrimmer.size(r.bytes)).") }
                }
            }
        }
        .navigationTitle("Trim")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                if case .trimming = stage {
                    Button("Stop") { ModTrimmer.cancel() }
                } else {
                    Button("Close") { dismiss() }
                }
            }
        }
        .confirmationDialog("Trim this mod for good?", isPresented: $confirm, titleVisibility: .visible) {
            Button("Trim", role: .destructive) { run() }
        } message: {
            Text("The files its options don't use are deleted, and its options are locked until you install it again.")
        }
        .interactiveDismissDisabled({ if case .trimming = stage { return true } else { return false } }())
        .task { await check() }
    }

    private func check() async {
        let url = model.url(of: mod), options = model.chosenOptions(mod)
        let r = await Task.detached { ModTrimmer.trim(mod: url, options: options, run: false) }.value
        stage = .preview(r)
    }

    private func run() {
        let url = model.url(of: mod), options = model.chosenOptions(mod), file = mod.fileName
        let mods = url.deletingLastPathComponent()
        stage = .trimming
        Task {
            let watcher = Task {
                while !Task.isCancelled {
                    let p = ModTrimmer.progress()
                    progress = p.total > 0 ? Double(p.done) / Double(p.total) : 0
                    try? await Task.sleep(for: .milliseconds(200))
                }
            }
            let r = await Task.detached { ModTrimmer.trim(mod: url, options: options, run: true) }.value
            watcher.cancel()
            if r.error == nil || r.files > 0 { ModTrimmer.mark(mods: mods, file: file, options: options, bytes: r.bytes) }
            model.reload()
            stage = .done(r)
        }
    }
}

private struct OptionRow: View {
    let option: ModOptionDef
    let value: Int
    let onChange: (Int) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if option.isBool {
                Toggle(option.name, isOn: Binding(get: { value != 0 }, set: { onChange($0 ? 1 : 0) }))
            } else {
                Picker(option.name, selection: Binding(get: { value }, set: onChange)) {
                    ForEach(option.values, id: \.value) { v in Text(v.name).tag(v.value) }
                    if !option.values.contains(where: { $0.value == value }) { Text("\(value)").tag(value) }
                }
            }
            if !option.description.isEmpty {
                Text(option.description).font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }
}

/// iOS 27: the list takes drags to reorder mods (with .reorderable() on its ForEach).
private struct ModReorder: ViewModifier {
    let model: ModsModel
    func body(content: Content) -> some View {
        if #available(iOS 27, *) {
            content.reorderContainer(for: ModItem.self) { difference in
                let before: String?
                switch difference.destination.position {
                case .before(let id): before = id
                case .end: before = nil
                }
                model.reorder(moving: difference.sources, before: before)
            }
        } else {
            content
        }
    }
}
