import Foundation
import CryptoKit

// Aggregated, ethical email recon: Gravatar public profile, MX/deliverability,
// syntax + disposable + role-account classification, and optional HIBP breaches.
struct EmailReport {
    var address: String
    var valid: Bool
    var localPart: String
    var domain: String
    var isRole: Bool
    var isDisposable: Bool
    var mxHosts: [String]
    var deliverable: Bool { valid && !mxHosts.isEmpty }
    var gravatar: GravatarProfile?
    var gravatarURL: URL?
    var breaches: [Breach]
    var breachError: String?   // nil = ok / not run; text = note (e.g. needs key)
}

struct GravatarProfile {
    var displayName: String?
    var location: String?
    var aboutMe: String?
    var accounts: [(service: String, url: String)]
    var thumbnail: String?
}

struct Breach: Identifiable {
    let id = UUID()
    let name: String
    let date: String
    let count: Int
    let dataClasses: [String]
}

enum EmailRecon {
    static let disposable: Set<String> = [
        "mailinator.com","guerrillamail.com","10minutemail.com","tempmail.com",
        "trashmail.com","yopmail.com","getnada.com","dispostable.com","maildrop.cc",
        "throwawaymail.com","fakeinbox.com","sharklasers.com","temp-mail.org","mohmal.com"
    ]
    static let roleLocals: Set<String> = [
        "admin","info","support","sales","contact","help","no-reply","noreply",
        "postmaster","webmaster","abuse","hostmaster","security","billing","team","hello"
    ]

    static func md5Hex(_ s: String) -> String {
        let digest = Insecure.MD5.hash(data: Data(s.utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    static func run(_ raw: String, hibpKey: String) async -> EmailReport {
        let email = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let parts = email.split(separator: "@", maxSplits: 1).map(String.init)
        let local = parts.first ?? ""
        let domain = parts.count > 1 ? parts[1] : ""
        let valid = isValidSyntax(email)

        var report = EmailReport(
            address: email, valid: valid, localPart: local, domain: domain,
            isRole: roleLocals.contains(local),
            isDisposable: disposable.contains(domain),
            mxHosts: [], gravatar: nil, gravatarURL: nil,
            breaches: [], breachError: nil
        )
        guard valid else { return report }

        // Run the independent lookups concurrently.
        async let mx = DNSService.mxHosts(domain)
        async let grav = gravatar(email)
        let (mxHosts, gravResult) = await (mx, grav)
        report.mxHosts = mxHosts
        report.gravatar = gravResult.0
        report.gravatarURL = gravResult.1

        if hibpKey.isEmpty {
            report.breachError = "Add a HaveIBeenPwned API key in Settings to check breaches."
        } else {
            do { report.breaches = try await breaches(email, key: hibpKey) }
            catch { report.breachError = (error as? LocalizedError)?.errorDescription ?? "Breach check failed." }
        }
        return report
    }

    static func isValidSyntax(_ email: String) -> Bool {
        let re = "^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
        return email.range(of: re, options: .regularExpression) != nil
    }

    // Gravatar public profile JSON (only what the person chose to publish).
    private static func gravatar(_ email: String) async -> (GravatarProfile?, URL?) {
        let hash = md5Hex(email)
        let avatar = URL(string: "https://www.gravatar.com/avatar/\(hash)?s=200&d=404")
        guard let url = URL(string: "https://www.gravatar.com/\(hash).json") else { return (nil, avatar) }
        guard let data = try? await Net.data(url) else { return (nil, avatar) }
        guard let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let entry = (obj["entry"] as? [[String: Any]])?.first else { return (nil, nil) }

        var accounts: [(String, String)] = []
        if let accs = entry["accounts"] as? [[String: Any]] {
            for a in accs {
                let svc = (a["shortname"] as? String) ?? (a["name"] as? String) ?? "link"
                if let u = a["url"] as? String { accounts.append((svc, u)) }
            }
        }
        let profile = GravatarProfile(
            displayName: entry["displayName"] as? String,
            location: entry["currentLocation"] as? String,
            aboutMe: entry["aboutMe"] as? String,
            accounts: accounts,
            thumbnail: entry["thumbnailUrl"] as? String
        )
        // Only surface a gravatar link if the account exists.
        return (profile, URL(string: "https://gravatar.com/\(hash)"))
    }

    // HaveIBeenPwned breachedaccount (requires user's key).
    private static func breaches(_ email: String, key: String) async throws -> [Breach] {
        guard let enc = email.addingPercentEncoding(withAllowedCharacters: .urlHostAllowed),
              let url = URL(string: "https://haveibeenpwned.com/api/v3/breachedaccount/\(enc)?truncateResponse=false")
        else { throw NetError.message("Bad email.") }
        do {
            let data = try await Net.data(url, headers: ["hibp-api-key": key])
            guard let arr = try JSONSerialization.jsonObject(with: data) as? [[String: Any]] else { return [] }
            return arr.map {
                Breach(name: ($0["Name"] as? String) ?? "?",
                       date: ($0["BreachDate"] as? String) ?? "",
                       count: ($0["PwnCount"] as? Int) ?? 0,
                       dataClasses: ($0["DataClasses"] as? [String]) ?? [])
            }
        } catch NetError.badStatus(404) {
            return []   // 404 = no breaches, a clean result
        }
    }
}
