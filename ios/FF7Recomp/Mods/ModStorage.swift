import SwiftUI

/// How much room each installed mod takes, for the Mods screen: a bar of the biggest mods and the
/// free space, and a size beside every mod. A mod's size is its .iro file, or everything in its
/// folder, as allocated on disk.
struct ModStorage: Equatable {
    var sizes: [String: Int64] = [:]   // ModItem.id -> bytes
    var free: Int64 = 0                // what iOS will give (Settings' figure)
    var measured = false

    var total: Int64 { sizes.values.reduce(0, +) }

    /// The mods shown in colour in the bar and the list: the biggest, largest first.
    func top(_ n: Int = 5) -> [(id: String, bytes: Int64)] {
        sizes.filter { $0.value > 0 }.sorted { $0.value > $1.value }.prefix(n).map { ($0.key, $0.value) }
    }

    func colour(of id: String) -> Color? {
        top().firstIndex { $0.id == id }.map { Self.palette[$0] }
    }

    static let palette: [Color] = [.blue, .purple, .orange, .teal, .pink]

    /// Measured off the main thread.
    static func measure(mods: URL, items: [(id: String, file: String)]) async -> ModStorage {
        await Task.detached(priority: .utility) {
            var s = ModStorage()
            let root = mods.resolvingSymlinksInPath()
            for item in items { s.sizes[item.id] = size(of: root.appendingPathComponent(item.file)) }
            s.free = ModDownloader.freeSpace(at: root)
            s.measured = true
            return s
        }.value
    }

    static func size(of url: URL) -> Int64 {
        let keys: Set<URLResourceKey> = [.isDirectoryKey, .totalFileAllocatedSizeKey, .fileAllocatedSizeKey, .fileSizeKey]
        guard let v = try? url.resourceValues(forKeys: keys) else { return 0 }
        func bytes(_ v: URLResourceValues) -> Int64 {
            Int64(v.totalFileAllocatedSize ?? v.fileAllocatedSize ?? v.fileSize ?? 0)
        }
        guard v.isDirectory == true else { return bytes(v) }
        var total: Int64 = 0
        let e = FileManager.default.enumerator(at: url, includingPropertiesForKeys: Array(keys))
        while let f = e?.nextObject() as? URL {
            if let fv = try? f.resourceValues(forKeys: keys), fv.isDirectory != true { total += bytes(fv) }
        }
        return total
    }
}

/// The Mods screen's storage bar: the biggest mods in colour, the rest together, then free space.
struct ModStorageBar: View {
    let storage: ModStorage
    let names: [String: String]   // ModItem.id -> display name

    var body: some View {
        let top = storage.top()
        let rest = max(storage.total - top.reduce(0) { $0 + $1.bytes }, 0)
        let whole = Double(max(storage.total + max(storage.free, 0), 1))
        VStack(alignment: .leading, spacing: 8) {
            GeometryReader { geo in
                HStack(spacing: 1) {
                    ForEach(Array(top.enumerated()), id: \.offset) { i, m in
                        ModStorage.palette[i].frame(width: segment(m.bytes, whole, geo.size.width))
                    }
                    if rest > 0 { Color.gray.frame(width: segment(rest, whole, geo.size.width)) }
                    Color.secondary.opacity(0.2)
                }
                .clipShape(RoundedRectangle(cornerRadius: 5))
            }
            .frame(height: 14)
            .accessibilityHidden(true)
            Text("Mods use \(ByteFormat.human(storage.total)) · \(ByteFormat.human(storage.free)) free")
                .font(.subheadline.weight(.semibold))
            ForEach(Array(top.enumerated()), id: \.offset) { i, m in
                HStack(spacing: 6) {
                    Circle().fill(ModStorage.palette[i]).frame(width: 9, height: 9)
                    Text(names[m.id] ?? m.id).font(.caption).lineLimit(1)
                    Spacer()
                    Text(ByteFormat.human(m.bytes)).font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                }
            }
            if rest > 0 {
                HStack(spacing: 6) {
                    Circle().fill(Color.gray).frame(width: 9, height: 9)
                    Text("Other mods").font(.caption)
                    Spacer()
                    Text(ByteFormat.human(rest)).font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }

    /// A segment's width; any mod at all gets at least a sliver.
    private func segment(_ bytes: Int64, _ whole: Double, _ width: CGFloat) -> CGFloat {
        max(2, width * CGFloat(Double(bytes) / whole))
    }
}

/// A mod's size in its row: a capsule, coloured for the biggest mods (as in the bar).
struct ModSizeBadge: View {
    let bytes: Int64?
    let colour: Color?

    var body: some View {
        if let bytes, bytes > 0 {
            Text(ByteFormat.human(bytes))
                .font(.caption.monospacedDigit().weight(.semibold))
                .foregroundStyle(colour == nil ? Color.secondary : Color.white)
                .padding(.horizontal, 7)
                .padding(.vertical, 2)
                .background(Capsule().fill(colour ?? Color.secondary.opacity(0.15)))
                .accessibilityLabel("\(ByteFormat.human(bytes)) on this \(Device.name)")
        }
    }
}
