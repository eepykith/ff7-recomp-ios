import CryptoKit
import Foundation
import UIKit

/// Steam Cloud saves (opt-in, Settings › Saves › Steam Cloud saves): the game's save files
/// (Saves/save00.ff7 … save09.ff7) and FINAL FANTASY VII's Steam Cloud. The re-release (app
/// 3837340) has Auto-Cloud: every *.ff7 under %LOCALAPPDATA%\FINAL FANTASY VII Steam
/// Edition\<SteamID>, up to 10 MB. Ported from the Android app's SteamFiles.syncSaves, so both
/// share one cloud:
///   With the PC game: the account's folder itself, where the PC game keeps the same save files
///     (the re-release writes the 1.02 files: 15 slots of 4340 bytes, 65 109 bytes in all).
///   FF7Recomp devices only: the FF7Recomp folder there, shared with FF7Recomp on Android.
/// A file changed on one side only goes to the other; changed on both, the newer wins. A save
/// about to be replaced is first copied to Saves/Steam Cloud backups. While the game runs only
/// uploads happen (the game has the saves open).
///
/// A save deleted from Steam Cloud elsewhere and unchanged here since the last sync is not sent
/// back (it stays on this device). Once the game has started, a sync that was already running
/// (the one at open, or Play's after its 20 seconds) no longer replaces saves either.
///
/// It syncs when FF7Recomp opens, before Play, when the app goes to the background, and at Quit.
@MainActor
final class SteamCloudSaves: ObservableObject {
    /// The one the app made (the play view's Quit reaches it here).
    static weak var current: SteamCloudSaves?

    private enum Keys {
        static let on = "ff7.cloud.on", withPC = "ff7.cloud.withPC", last = "ff7.cloud.last", client = "ff7.cloud.client"
    }

    @Published var enabled: Bool {
        didSet {
            guard enabled != oldValue else { return }
            UserDefaults.standard.set(enabled, forKey: Keys.on)
            if enabled { syncNow() }
        }
    }
    /// With the PC game's saves (the account's own folder), or FF7Recomp's folder only.
    @Published var withPC: Bool {
        didSet {
            guard withPC != oldValue else { return }
            UserDefaults.standard.set(withPC, forKey: Keys.withPC)
            UserDefaults.standard.removeObject(forKey: Keys.last)
            last = nil
            if enabled { syncNow() }
        }
    }
    @Published private(set) var busy = false
    /// "1 Dec 11:40: …": when it last synced and what happened.
    @Published private(set) var last: String?
    /// What a sync changed, to show once (Settings' alert).
    @Published var changed: String?

    private let steam: SteamAchievements
    private let saves: URL
    private let dir: URL

    init(steam: SteamAchievements, paths: AppPaths = .standard) {
        self.steam = steam
        saves = AppPaths.documents.appendingPathComponent(UserFolders.saves, isDirectory: true)
        dir = paths.root.appendingPathComponent("steam", isDirectory: true)
        let d = UserDefaults.standard
        enabled = d.bool(forKey: Keys.on)
        withPC = d.object(forKey: Keys.withPC) as? Bool ?? true
        last = d.string(forKey: Keys.last)
        Self.current = self
    }

    /// Backups of saves a sync replaced, in the Files app.
    var backups: URL { saves.appendingPathComponent("Steam Cloud backups", isDirectory: true) }
    var active: Bool { enabled && steam.signedIn }

    func syncNow() {
        Task { await sync(why: "sync", report: true) }
    }

    /// Syncs, and returns when done (nil when off or it failed). `playing`: uploads only.
    @discardableResult
    func sync(playing: Bool = false, why: String, report: Bool = false) async -> CloudSync.Outcome? {
        guard active else { return nil }
        while busy { try? await Task.sleep(nanoseconds: 200_000_000) }
        busy = true
        defer { busy = false }
        let job = CloudSync(saves: saves,
                            state: dir.appendingPathComponent(withPC ? "cloud-sync-pc.txt" : "cloud-sync.txt"),
                            backups: backups,
                            folder: withPC ? CloudSync.pcFolder : CloudSync.ownFolder,
                            uploadOnly: playing,
                            machine: "FF7Recomp on \(UIDevice.current.model)",
                            clientID: clientID())
        let stamp = Date().formatted(.dateTime.day().month(.abbreviated).hour().minute())
        do {
            let c = try await steam.session()
            defer { c.close() }
            let r = try await job.run(c)
            EventLog.write("[cloud] \(why): \(r.log)")
            setLast("\(stamp): \(r.summary)")
            if report || r.didChange { changed = r.summary }
            return r
        } catch {
            let text = SteamAchievements.describe(error)
            EventLog.write("[cloud] \(why): not synced: \(text)")
            setLast("\(stamp): not synced: \(text)")
            if report { changed = "Not synced: \(text)" }
            return nil
        }
    }

    /// Sends the game's saves before the app closes (Quit, or going to the background), for at
    /// most `seconds`.
    func uploadBeforeLeaving(seconds: Double) async {
        guard active else { return }
        await Self.atMost(seconds) { await self.sync(playing: true, why: "leaving") }
    }

    /// Runs `work`, returning when it is done or after `seconds`, whichever comes first (the
    /// work goes on in the background).
    static func atMost(_ seconds: Double, _ work: @escaping @MainActor () async -> Void) async {
        final class Once: @unchecked Sendable {
            private let lock = NSLock()
            private var k: CheckedContinuation<Void, Never>?
            init(_ k: CheckedContinuation<Void, Never>) { self.k = k }
            func fire() { lock.lock(); let c = k; k = nil; lock.unlock(); c?.resume() }
        }
        await withCheckedContinuation { (k: CheckedContinuation<Void, Never>) in
            let once = Once(k)
            Task { @MainActor in await work(); once.fire() }
            Task { try? await Task.sleep(nanoseconds: UInt64(seconds * 1e9)); once.fire() }
        }
    }

    private func setLast(_ s: String) {
        last = s
        UserDefaults.standard.set(s, forKey: Keys.last)
    }

    /// This install's id for Steam's upload batches.
    private func clientID() -> UInt64 {
        let d = UserDefaults.standard
        if let s = d.string(forKey: Keys.client), let v = UInt64(s), v != 0 { return v }
        let v = UInt64.random(in: 1...UInt64(Int64.max))
        d.set(String(v), forKey: Keys.client)
        return v
    }
}

/// One two-way sync of the save folder with a folder of the game's Steam Cloud, over a
/// signed-in connection.
struct CloudSync: Sendable {
    static let app: UInt32 = 3837340
    /// The PC game's own saves: the account's folder itself.
    static let pcFolder = ""
    /// FF7Recomp's own folder (as on Android).
    static let ownFolder = "FF7Recomp"
    /// The PC save file: a 9-byte header and 15 slots of 0x10F4 bytes.
    static let pcSize = 9 + 15 * 0x10F4

    /// Set when the game starts (AppModel.startGame); from then on a sync only uploads, even one
    /// that began before (the game has the saves open). The game runs until the app quits.
    static let gameStarted = Flag()

    final class Flag: @unchecked Sendable {
        private let lock = NSLock()
        private var on = false
        var isSet: Bool { lock.lock(); defer { lock.unlock() }; return on }
        func set() { lock.lock(); on = true; lock.unlock() }
    }

    let saves: URL
    /// Each file's SHA-1 when both sides last matched.
    let state: URL
    let backups: URL
    let folder: String
    let uploadOnly: Bool
    let machine: String
    let clientID: UInt64

    struct Outcome: Sendable {
        var up: [String] = [], down: [String] = [], conflicts: [String] = [], held: [String] = []
        /// Deleted from Steam Cloud elsewhere, unchanged here: kept on this device, not sent back.
        var deletedThere: [String] = []
        var didChange: Bool { !up.isEmpty || !down.isEmpty }
        var summary: String {
            if !didChange && held.isEmpty && deletedThere.isEmpty { return "your saves and Steam Cloud match." }
            var s: [String] = []
            if !down.isEmpty { s.append("from Steam Cloud: \(Self.names(down))") }
            if !up.isEmpty { s.append("to Steam Cloud: \(Self.names(up))") }
            if !held.isEmpty { s.append("newer in Steam Cloud, taken after you play: \(Self.names(held))") }
            if !deletedThere.isEmpty { s.append("deleted from Steam Cloud, still on this device: \(Self.names(deletedThere))") }
            var text = s.joined(separator: "; ") + "."
            if !conflicts.isEmpty {
                text += " Changed on both sides, so the newer was kept: \(Self.names(conflicts)) (the other copy is in Saves › Steam Cloud backups)."
            }
            return text.prefix(1).uppercased() + text.dropFirst()
        }
        var log: String { "down \(down), up \(up), conflicts \(conflicts), held \(held), deleted there \(deletedThere)" }
        /// save03.ff7 -> "Save 4" (the game's own numbering).
        static func names(_ l: [String]) -> String {
            l.map { n in "Save \((Int(n.dropFirst(4).prefix(2)) ?? 0) + 1)" }.joined(separator: ", ")
        }
    }

    struct Failure: Error, CustomStringConvertible {
        let description: String
        init(_ d: String) { description = d }
    }

    private struct Remote { let full: String; let sha: String; let time: UInt64 }

    func run(_ c: SteamConnection) async throws -> Outcome {
        guard try await SteamAchievements.owns(c, Self.app) else {
            throw Failure("This Steam account doesn't have the current FINAL FANTASY VII on Steam, whose Steam Cloud holds the saves.")
        }
        guard let me = c.steamID else { throw Failure("Steam didn't say which account signed in") }
        let sid = String(me)
        let base = "%WinAppDataLocal%FINAL FANTASY VII Steam Edition/\(sid)/" + (folder.isEmpty ? "" : folder + "/")
        var out = Outcome()

        // the cloud's copies
        var req = ProtoWriter()
        req.uint(1, Self.app)
        let list = try await c.service("Cloud.GetAppFileChangelist#1", req)
        let prefixes = list.strings(4)
        var remote: [String: Remote] = [:]
        for f in list.messages(2) {
            let i = Int(f.uint(7) ?? 0)
            let full = (i < prefixes.count ? prefixes[i] : "") + (f.string(1) ?? "")
            guard let name = Self.cloudSave(full, sid: sid, folder: folder) else { continue }
            if (f.uint(5) ?? 0) == 2 { continue }          // k_ECloudStoragePersistStateDeleted
            remote[name] = Remote(full: full, sha: Self.hex(f.data(2) ?? Data()), time: f.uint(3) ?? 0)
        }

        EventLog.write("[cloud] \(list.messages(2).count) files in FF7's Steam Cloud; saves in \(folder.isEmpty ? "the PC game's folder" : folder): \(remote.keys.sorted())")

        // this device's
        let fm = FileManager.default
        var local: [String: URL] = [:]
        for u in (try? fm.contentsOfDirectory(at: saves, includingPropertiesForKeys: nil)) ?? [] {
            let n = u.lastPathComponent.lowercased()
            if Self.isSaveName(n) { local[n] = u }
        }

        var synced = readState()
        var upload: [String] = []
        for n in Set(remote.keys).union(local.keys).sorted() {
            let url = local[n] ?? saves.appendingPathComponent(n)
            let data = local[n].flatMap { try? Data(contentsOf: $0) }
            let lsha = data.map { Self.hex(Self.sha1($0)) }
            let r = remote[n]
            let was = synced[n]
            if let lsha, lsha == r?.sha { synced[n] = lsha; continue }
            if r == nil, let lsha, lsha == was {
                // in Steam Cloud at the last sync (`was` is only set when both sides matched),
                // gone now, and not played here since: deleted on another device. Don't send it
                // back. It stays here; saving to it again uploads it as a new save. (A full
                // changelist leaves deleted files out, so this can't wait for a deleted entry.)
                out.deletedThere.append(n)
                continue
            }
            let localChanged = lsha != nil && lsha != was
            let remoteChanged = r != nil && r?.sha != was
            let takeRemote: Bool
            if r == nil { takeRemote = false }
            else if lsha == nil { takeRemote = true }
            else if remoteChanged && !localChanged { takeRemote = true }
            else if localChanged && !remoteChanged { takeRemote = false }
            else {                                                         // changed on both sides
                let mtime = (try? fm.attributesOfItem(atPath: url.path)[.modificationDate] as? Date)?.timeIntervalSince1970 ?? 0
                takeRemote = Double(r!.time) > mtime
                out.conflicts.append(n)
                if !takeRemote { try backup("cloud-" + n, try await download(c, r!.full)) }
            }
            if takeRemote, let r {
                if uploadOnly || Self.gameStarted.isSet { out.held.append(n); continue }
                let b = try await download(c, r.full)
                guard Self.hex(Self.sha1(b)) == r.sha else { throw Failure("Steam Cloud's \(n) didn't match its checksum") }
                guard Self.isPCSave(b) else { throw Failure("Steam Cloud's \(n) isn't a FINAL FANTASY VII save file") }
                // the game may have started while this downloaded (Play waits 20 seconds at most)
                if Self.gameStarted.isSet { out.held.append(n); continue }
                if let data { try backup(n, data) }
                try fm.createDirectory(at: saves, withIntermediateDirectories: true)
                let dest = local[n] ?? saves.appendingPathComponent(n)
                try b.write(to: dest, options: .atomic)
                try? fm.setAttributes([.modificationDate: Date(timeIntervalSince1970: Double(r.time))], ofItemAtPath: dest.path)
                synced[n] = r.sha
                out.down.append(n)
            } else if let data {
                guard Self.isPCSave(data) else { continue }       // not a save file: leave it here
                upload.append(n)
            }
        }

        if !upload.isEmpty {
            var b = ProtoWriter()
            b.uint(1, Self.app)
            b.string(2, machine)
            for n in upload { b.string(3, base + n) }
            b.uint(5, clientID)
            let batch = try await c.service("Cloud.BeginAppUploadBatch#1", b).uint(1) ?? 0
            var ok = false
            do {
                for n in upload {
                    let url = local[n]!
                    let data = try Data(contentsOf: url)
                    let sha = Self.sha1(data)
                    let mtime = (try? fm.attributesOfItem(atPath: url.path)[.modificationDate] as? Date) ?? Date()
                    try await put(c, base + n, data, sha: sha, time: UInt64(mtime.timeIntervalSince1970), batch: batch)
                    synced[n] = Self.hex(sha)
                    out.up.append(n)
                }
                ok = true
            } catch {
                await complete(c, batch: batch, ok: false)
                writeState(synced)
                throw error
            }
            await complete(c, batch: batch, ok: ok)
        }
        writeState(synced)
        return out
    }

    // MARK: Steam Cloud

    /// One file's bytes (unzipped when Steam keeps it compressed).
    private func download(_ c: SteamConnection, _ full: String) async throws -> Data {
        var r = ProtoWriter()
        r.uint(1, Self.app)
        r.string(2, full)
        let d = try await c.service("Cloud.ClientFileDownload#1", r)
        guard let host = d.string(7), !host.isEmpty, let url = URL(string: "https://" + host + (d.string(8) ?? "")) else {
            throw Failure("Steam gave no download address for \(full)")
        }
        var q = URLRequest(url: url, timeoutInterval: 60)
        for h in d.messages(10) { if let k = h.string(1) { q.setValue(h.string(2), forHTTPHeaderField: k) } }
        let (b, resp) = try await URLSession.shared.data(for: q)
        let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
        guard code == 200 else { throw Failure("Steam Cloud answered HTTP \(code)") }
        if (d.uint(3) ?? 0) != (d.uint(2) ?? 0), b.starts(with: [0x50, 0x4B]) { return try Self.unzipOne(b) }
        return b
    }

    /// Uploads one file into the batch: begin, the blocks Steam asks for, commit.
    private func put(_ c: SteamConnection, _ full: String, _ data: Data, sha: Data, time: UInt64, batch: UInt64) async throws {
        var u = ProtoWriter()
        u.uint(1, Self.app)
        u.uint(2, UInt32(data.count))
        u.uint(3, UInt32(data.count))
        u.bytes(4, sha)
        u.uint(5, time)
        u.string(6, full)
        u.uint(7, UInt32.max)                  // every platform
        u.uint(9, c.cellID)
        u.bool(10, false)
        u.bool(11, false)
        u.uint(13, batch)
        let begin = try await c.service("Cloud.ClientBeginFileUpload#1", u)
        var ok = true
        for blk in begin.messages(2) {
            guard let host = blk.string(1), let url = URL(string: "https://" + host + (blk.string(2) ?? "")) else { ok = false; continue }
            let methods = ["GET", "GET", "HEAD", "POST", "PUT", "DELETE"]
            let m = Int(blk.int32(4) ?? 4)
            var q = URLRequest(url: url, timeoutInterval: 60)
            q.httpMethod = m >= 0 && m < methods.count ? methods[m] : "PUT"
            for h in blk.messages(5) {
                if let k = h.string(1), k.lowercased() != "content-length" { q.setValue(h.string(2), forHTTPHeaderField: k) }
            }
            let body: Data
            if let e = blk.data(8), !e.isEmpty { body = e }
            else {
                let off = Int(blk.uint(6) ?? 0), len = Int(blk.uint(7) ?? UInt64(data.count))
                guard off >= 0, off + len <= data.count else { ok = false; continue }
                body = data.subdata(in: off..<(off + len))
            }
            let (_, resp) = try await URLSession.shared.upload(for: q, from: body)
            let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
            if !(200..<300).contains(code) {
                ok = false
                EventLog.write("[cloud] upload block: HTTP \(code)")
            }
        }
        var commit = ProtoWriter()
        commit.bool(1, ok)
        commit.uint(2, Self.app)
        commit.bytes(3, sha)
        commit.string(4, full)
        let done = try await c.service("Cloud.ClientCommitFileUpload#1", commit)
        guard ok, done.bool(1) else { throw Failure("Steam Cloud didn't take \(full.split(separator: "/").last ?? "")") }
    }

    private func complete(_ c: SteamConnection, batch: UInt64, ok: Bool) async {
        var m = ProtoWriter()
        m.uint(1, Self.app)
        m.uint(2, batch)
        m.uint(3, UInt32(ok ? 1 : 2))
        do { _ = try await c.service("Cloud.CompleteAppUploadBatchBlocking#1", m) }
        catch { EventLog.write("[cloud] complete batch: \(SteamAchievements.describe(error))") }
    }

    // MARK: files

    /// saveNN.ff7 when `full` (a Steam Cloud name) is a save directly in `folder` ("": the
    /// account's own folder) of the account `sid`.
    static func cloudSave(_ full: String, sid: String, folder: String) -> String? {
        let low = full.replacingOccurrences(of: "\\", with: "/").lowercased()
        guard let slash = low.lastIndex(of: "/") else { return nil }
        let name = String(low[low.index(after: slash)...]), dir = String(low[..<slash])
        guard isSaveName(name) else { return nil }
        let want = "/" + sid + (folder.isEmpty ? "" : "/" + folder.lowercased())
        return dir.hasSuffix(want) ? name : nil
    }

    static func isSaveName(_ n: String) -> Bool {
        n.count == 10 && n.hasPrefix("save") && n.hasSuffix(".ff7") && n.dropFirst(4).prefix(2).allSatisfy(\.isNumber)
    }

    static func isPCSave(_ d: Data) -> Bool {
        d.count == pcSize && d.starts(with: [0x71, 0x73, 0x27, 0x06])
    }

    private func backup(_ name: String, _ data: Data) throws {
        try FileManager.default.createDirectory(at: backups, withIntermediateDirectories: true)
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyyMMdd-HHmmss"
        try data.write(to: backups.appendingPathComponent(f.string(from: Date()) + "-" + name), options: .atomic)
    }

    private func readState() -> [String: String] {
        var m: [String: String] = [:]
        guard let s = try? String(contentsOf: state, encoding: .utf8) else { return m }
        for line in s.split(separator: "\n") {
            let p = line.split(separator: " ")
            if p.count == 2 { m[String(p[0])] = String(p[1]) }
        }
        return m
    }

    private func writeState(_ m: [String: String]) {
        let s = m.keys.sorted().map { "\($0) \(m[$0]!)\n" }.joined()
        try? FileManager.default.createDirectory(at: state.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? Data(s.utf8).write(to: state, options: .atomic)
    }

    static func sha1(_ d: Data) -> Data { Data(Insecure.SHA1.hash(data: d)) }
    static func hex(_ d: Data) -> String { d.map { String(format: "%02x", $0) }.joined() }

    /// The one file in a zip archive (Steam Cloud keeps some files compressed).
    static func unzipOne(_ zip: Data) throws -> Data {
        let fm = FileManager.default
        let tmp = fm.temporaryDirectory.appendingPathComponent("cloud-\(UUID().uuidString)", isDirectory: true)
        defer { try? fm.removeItem(at: tmp) }
        let out = tmp.appendingPathComponent("out", isDirectory: true)
        try fm.createDirectory(at: out, withIntermediateDirectories: true)
        let archive = tmp.appendingPathComponent("file.zip")
        try zip.write(to: archive)
        var err = [CChar](repeating: 0, count: 256)
        guard ff7_unzip(archive.path, out.path, &err, err.count) == 0 else {
            throw Failure("a Steam Cloud file couldn't be unpacked (\(String(cString: err)))")
        }
        guard let e = fm.enumerator(at: out, includingPropertiesForKeys: [.isRegularFileKey]) else { throw Failure("empty archive") }
        for case let u as URL in e where (try? u.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile) == true {
            return try Data(contentsOf: u)
        }
        throw Failure("a Steam Cloud file's archive was empty")
    }
}

extension ProtoMessage {
    /// A repeated string field.
    func strings(_ f: Int) -> [String] {
        (fields[f] ?? []).compactMap {
            if case .bytes(let d) = $0 { return String(decoding: d, as: UTF8.self) }
            return nil
        }
    }
}
