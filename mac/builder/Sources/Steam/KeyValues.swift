import Foundation

/// Valve's text KeyValues ("key" "value", "key" { ... }): the format of an app's info from Steam.
final class KeyValues {
    let key: String
    var value: String?
    var children: [KeyValues] = []

    init(key: String, value: String? = nil) {
        self.key = key
        self.value = value
    }

    subscript(_ k: String) -> KeyValues? {
        children.first { $0.key.caseInsensitiveCompare(k) == .orderedSame }
    }

    /// The first (root) node of a text buffer; a trailing NUL is allowed.
    static func parse(_ text: String) -> KeyValues? {
        var tokens: [String?] = []           // nil: "{"; "\u{0}": "}"
        let s = Array(text.unicodeScalars)
        var i = 0
        while i < s.count {
            let ch = s[i]
            if ch == "\u{0}" { break }
            if ch == " " || ch == "\t" || ch == "\n" || ch == "\r" { i += 1; continue }
            if ch == "/" && i + 1 < s.count && s[i + 1] == "/" {
                while i < s.count && s[i] != "\n" { i += 1 }
                continue
            }
            if ch == "{" { tokens.append(nil); i += 1; continue }
            if ch == "}" { tokens.append("\u{0}"); i += 1; continue }
            var out = String.UnicodeScalarView()
            if ch == "\"" {
                i += 1
                while i < s.count && s[i] != "\"" {
                    if s[i] == "\\", i + 1 < s.count {
                        i += 1
                        switch s[i] {
                        case "n": out.append("\n")
                        case "t": out.append("\t")
                        default: out.append(s[i])
                        }
                    } else {
                        out.append(s[i])
                    }
                    i += 1
                }
                i += 1
            } else {
                while i < s.count, !" \t\r\n{}\"".unicodeScalars.contains(s[i]) {
                    out.append(s[i])
                    i += 1
                }
            }
            tokens.append(String(out))
        }

        var t = 0
        func node(_ key: String) -> KeyValues {
            let kv = KeyValues(key: key)
            while t < tokens.count {
                guard let k = tokens[t] else { t += 1; continue }
                if k == "\u{0}" { t += 1; return kv }
                t += 1
                guard t < tokens.count else { break }
                if tokens[t] == nil {
                    t += 1
                    kv.children.append(node(k))
                } else if let v = tokens[t], v != "\u{0}" {
                    t += 1
                    kv.children.append(KeyValues(key: k, value: v))
                }
            }
            return kv
        }
        guard tokens.count >= 2, let rootKey = tokens[0], tokens[1] == nil else { return nil }
        t = 2
        return node(rootKey)
    }

    /// Valve's binary KeyValues (a game's stats schema, from ClientGetUserStats): each entry is a
    /// type byte, a NUL-terminated name and a value; type 0 opens a block, 8 (or 11) ends one.
    /// Numbers become their decimal text. nil when the buffer is cut short.
    static func parseBinary(_ data: Data) -> KeyValues? {
        let b = [UInt8](data)
        var o = 0
        func cstring() -> String? {
            guard let end = b[o...].firstIndex(of: 0) else { return nil }
            let s = String(decoding: b[o..<end], as: UTF8.self)
            o = end + 1
            return s
        }
        func le(_ n: Int) -> UInt64? {
            guard o + n <= b.count else { return nil }
            var v: UInt64 = 0
            for i in 0..<n { v |= UInt64(b[o + i]) << (8 * i) }
            o += n
            return v
        }
        func block(_ key: String, depth: Int) -> KeyValues? {
            guard depth < 64 else { return nil }
            let kv = KeyValues(key: key)
            while o < b.count {
                let type = b[o]
                o += 1
                if type == 8 || type == 11 { return kv }
                guard let name = cstring() else { return nil }
                switch type {
                case 0:
                    guard let child = block(name, depth: depth + 1) else { return nil }
                    kv.children.append(child)
                case 1:
                    guard let s = cstring() else { return nil }
                    kv.children.append(KeyValues(key: name, value: s))
                case 2, 4, 6:
                    guard let v = le(4) else { return nil }
                    kv.children.append(KeyValues(key: name, value: type == 2 ? String(Int32(truncatingIfNeeded: v)) : String(v)))
                case 3:
                    guard let v = le(4) else { return nil }
                    kv.children.append(KeyValues(key: name, value: String(Float(bitPattern: UInt32(v)))))
                case 7, 10:
                    guard let v = le(8) else { return nil }
                    kv.children.append(KeyValues(key: name, value: type == 10 ? String(Int64(bitPattern: v)) : String(v)))
                default:
                    return nil          // wide strings and the rest: not in a stats schema
                }
            }
            return kv                   // the root block may end with the buffer
        }
        return block("", depth: 0)
    }
}
