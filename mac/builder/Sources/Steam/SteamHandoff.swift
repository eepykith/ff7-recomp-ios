import Foundation

/// Bringing the Builder's Steam sign-in to FF7Recomp on the iPhone, so the player doesn't sign
/// in twice: the Builder shows it as a QR code and the iPhone app scans it with its camera. It is
/// never put in the IPA (an IPA that gets passed on would carry the player's Steam account).
/// The code holds the account name and the Builder's refresh token, and stops being accepted
/// ten minutes after it was shown.
enum SteamHandoff {
    private static let prefix = "FF7RECOMP-STEAM1:"
    static let lifetime: TimeInterval = 600

    private struct Payload: Codable { let a: String; let t: String; let x: Double }

    static func code(for account: SteamAccount, now: Date = Date()) -> String {
        let p = Payload(a: account.accountName, t: account.refreshToken,
                        x: now.addingTimeInterval(lifetime).timeIntervalSince1970)
        let data = (try? JSONEncoder().encode(p)) ?? Data()
        return prefix + data.base64EncodedString()
    }

    enum Result { case account(SteamAccount), expired, notOurs }

    static func read(_ code: String, now: Date = Date()) -> Result {
        guard code.hasPrefix(prefix),
              let data = Data(base64Encoded: String(code.dropFirst(prefix.count))),
              let p = try? JSONDecoder().decode(Payload.self, from: data),
              !p.a.isEmpty, !p.t.isEmpty else { return .notOurs }
        guard now.timeIntervalSince1970 <= p.x else { return .expired }
        return .account(SteamAccount(accountName: p.a, refreshToken: p.t))
    }
}
