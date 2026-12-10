import SwiftUI

/// Ready-made setups: each one a card with its mods, what is left to download and Use This
/// Setup, which makes a profile of its own (DownloadQueue.use).
struct SetupsView: View {
    @ObservedObject var queue: DownloadQueue
    @Environment(\.dismiss) private var dismiss
    @State private var setups: [ModSetup] = []
    @State private var loading = false
    @State private var asking: ModSetup?
    @State private var done: String?
    @State private var problem: String?
    @State private var tick = 0        // redraws after a download finishes

    var body: some View {
        List {
            Section {
            } footer: {
                Text("Mod lists put together as a whole. Using one makes a new profile with its mods in the right order and downloads what's missing; your other profiles stay as they are.")
            }
            if queue.catalog.mods.isEmpty && setups.contains(where: { !$0.mods.isEmpty }) {
                Section {
                    if loading {
                        HStack { ProgressView(); Text("Getting the catalogs…").foregroundStyle(.secondary) }
                    } else {
                        Text("The mod catalogs aren't loaded yet. Pull down to get them (needs the internet).")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            let _ = tick
            ForEach(setups) { s in
                Section { card(s) }
            }
        }
        .navigationTitle("Ready-made Setups")
        .refreshable { await refresh() }
        .task { await refresh() }
        .onReceive(NotificationCenter.default.publisher(for: .ff7ModsChanged)) { _ in tick += 1 }
        .alert(asking?.name ?? "", isPresented: Binding(get: { asking != nil }, set: { if !$0 { asking = nil } }),
               presenting: asking) { s in
            Button("Use It") { use(s) }
            Button("Cancel", role: .cancel) {}
        } message: { s in
            Text(message(for: s))
        }
        .alert("Setup ready", isPresented: Binding(get: { done != nil }, set: { if !$0 { done = nil } })) {
            Button("OK") { done = nil; DispatchQueue.main.async { dismiss() } }
        } message: {
            Text(done ?? "")
        }
        .alert("Could not use the setup", isPresented: Binding(get: { problem != nil }, set: { if !$0 { problem = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(problem ?? "")
        }
    }

    private struct Status {
        var lines: [(have: Bool, name: String, size: String)] = []
        var toGet: [CatalogMod] = []
        var listed = 0
        var bytes: Int64 { toGet.filter { !$0.needsBrowser }.reduce(0) { $0 + $1.sizeKB * 1024 } }
        var browserOnly: [CatalogMod] { toGet.filter(\.needsBrowser) }
    }

    private func status(_ s: ModSetup) -> Status {
        var st = Status()
        let missing = Set(queue.missing(for: s).map(\.key))
        for it in s.mods {
            guard let cm = queue.catalog.byID(it.catalogID) else { continue }   // not in this player's catalogs
            st.listed += 1
            let have = !missing.contains(cm.key)
            if !have { st.toGet.append(cm) }
            st.lines.append((have, cm.name, have ? "" : cm.sizeText))
        }
        return st
    }

    @ViewBuilder
    private func card(_ s: ModSetup) -> some View {
        let st = status(s)
        VStack(alignment: .leading, spacing: 6) {
            Text(s.name).font(.headline)
            Text(s.summary).font(.subheadline)
            if !st.lines.isEmpty {
                VStack(alignment: .leading, spacing: 2) {
                    ForEach(st.lines.indices, id: \.self) { i in
                        let l = st.lines[i]
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Image(systemName: l.have ? "checkmark.circle.fill" : "arrow.down.circle")
                                .foregroundStyle(l.have ? .green : .secondary)
                                .imageScale(.small)
                            Text(l.name)
                            Spacer()
                            if !l.size.isEmpty { Text(l.size).foregroundStyle(.secondary) }
                        }
                        .font(.caption)
                    }
                }
                .padding(.vertical, 2)
            }
            Text(summaryLine(s, st)).font(.caption).foregroundStyle(.tint)
            if !s.tested.isEmpty { Text(s.tested).font(.caption2).foregroundStyle(.secondary) }
        }
        .padding(.vertical, 4)
        Button {
            asking = s
        } label: {
            Label(s.id == "original" ? "Use This Profile" : "Use This Setup", systemImage: "wand.and.stars")
        }
        .disabled(!s.mods.isEmpty && st.listed == 0)
    }

    private func summaryLine(_ s: ModSetup, _ st: Status) -> String {
        if s.mods.isEmpty { return "Every mod off" }
        if st.listed == 0 { return queue.catalog.mods.isEmpty ? "Needs the mod catalogs" : "Not in your mod catalogs" }
        if st.toGet.isEmpty { return "Everything is installed already" }
        let n = st.toGet.count
        return "To download: \(ByteFormat.human(st.bytes)) (\(n) of \(st.listed) mod\(st.listed == 1 ? "" : "s"))"
    }

    private func message(for s: ModSetup) -> String {
        let st = status(s)
        var m = s.description + "\n\n"
        if !s.mods.isEmpty {
            if st.toGet.isEmpty {
                m += "Everything it needs is installed already.\n\n"
            } else {
                let n = st.toGet.count - st.browserOnly.count
                if n > 0 { m += "It downloads \(n) mod\(n == 1 ? "" : "s") (\(ByteFormat.human(st.bytes))). Each one switches on in its place when it finishes; you can play meanwhile.\n\n" }
                let free = ModDownloader.freeSpace(at: queue.library.paths.mods)
                if free > 0 && st.bytes > free {
                    m += "Your iPhone has \(ByteFormat.human(free)) free, less than these downloads need: free up space first, or some downloads will fail.\n\n"
                }
                if !st.browserOnly.isEmpty {
                    m += "\(st.browserOnly.map(\.name).joined(separator: ", ")) can't be downloaded in the app, so the profile leaves \(st.browserOnly.count == 1 ? "it" : "them") out.\n\n"
                }
            }
        }
        m += "It becomes a new profile, “\(queue.profileName(for: s))”. Your other profiles stay as they are; switch back on the Mods page."
        return m
    }

    private func use(_ s: ModSetup) {
        do {
            let name = try queue.use(s)
            NotificationCenter.default.post(name: .ff7ModsChanged, object: nil)
            let n = queue.missing(for: s).count
            done = "The profile “\(name)” is in use." + (n == 0 ? "" : " \(n == 1 ? "Its download is" : "Its \(n) downloads are") on the way: see Get Mods for progress.")
        } catch {
            problem = error.localizedDescription
        }
    }

    private func refresh() async {
        setups = queue.setups.list
        loading = true
        async let a = queue.setups.refresh()
        async let b = queue.catalog.refresh(force: false)
        _ = await (a, b)
        loading = false
        setups = queue.setups.list
        tick += 1
    }
}
