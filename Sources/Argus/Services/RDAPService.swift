import Foundation

// Domain & IP WHOIS via RDAP (rdap.org) — free, no key, structured JSON.
struct RDAPReport {
    var query: String
    var kind: String            // "Domain" or "IP Network"
    var handle: String
    var name: String
    var status: [String]
    var registrar: String
    var registered: String
    var expires: String
    var updated: String
    var nameservers: [String]
    var entities: [String]      // role: name
    var country: String
    var cidr: String
}

enum RDAPService {
    static func lookup(_ raw: String) async throws -> RDAPReport {
        let q = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let looksIP = isValidIP(q)
        let path = looksIP ? "ip" : "domain"
        guard let url = URL(string: "https://rdap.org/\(path)/\(q)") else { throw NetError.message("Bad query.") }
        let data = try await Net.data(url, headers: ["Accept": "application/rdap+json"])
        guard let obj = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw NetError.message("Unexpected RDAP response.")
        }
        return parse(obj, query: q, isIP: looksIP)
    }

    static func isValidIP(_ s: String) -> Bool {
        if s.contains(":") { return s.range(of: "^[0-9a-fA-F:]+$", options: .regularExpression) != nil }
        let parts = s.split(separator: ".")
        guard parts.count == 4 else { return false }
        return parts.allSatisfy { Int($0).map { (0...255).contains($0) } ?? false }
    }

    private static func parse(_ obj: [String: Any], query: String, isIP: Bool) -> RDAPReport {
        var r = RDAPReport(query: query, kind: isIP ? "IP Network" : "Domain",
                           handle: (obj["handle"] as? String) ?? "—",
                           name: (obj["ldhName"] as? String) ?? (obj["name"] as? String) ?? query,
                           status: (obj["status"] as? [String]) ?? [],
                           registrar: "—", registered: "—", expires: "—", updated: "—",
                           nameservers: [], entities: [], country: (obj["country"] as? String) ?? "—",
                           cidr: "—")

        // Events → dates.
        if let events = obj["events"] as? [[String: Any]] {
            for e in events {
                let action = (e["eventAction"] as? String ?? "").lowercased()
                let date = shortDate(e["eventDate"] as? String)
                switch action {
                case "registration": r.registered = date
                case "expiration":   r.expires = date
                case "last changed", "last update", "last update of rdap database": r.updated = date
                default: break
                }
            }
        }
        // Nameservers.
        if let ns = obj["nameservers"] as? [[String: Any]] {
            r.nameservers = ns.compactMap { ($0["ldhName"] as? String)?.lowercased() }
        }
        // Entities → registrar and roles.
        if let entities = obj["entities"] as? [[String: Any]] {
            for ent in entities {
                let roles = (ent["roles"] as? [String]) ?? []
                let name = vcardName(ent["vcardArray"]) ?? (ent["handle"] as? String) ?? "—"
                if roles.contains("registrar") { r.registrar = name }
                if let first = roles.first { r.entities.append("\(first): \(name)") }
            }
        }
        // IP block info.
        if isIP {
            if let start = obj["startAddress"] as? String, let end = obj["endAddress"] as? String {
                r.cidr = "\(start) – \(end)"
            }
            if let name = obj["name"] as? String { r.name = name }
        }
        return r
    }

    private static func vcardName(_ vcard: Any?) -> String? {
        guard let arr = vcard as? [Any], arr.count > 1, let props = arr[1] as? [[Any]] else { return nil }
        for p in props where (p.first as? String) == "fn" {
            if p.count > 3, let v = p[3] as? String { return v }
        }
        return nil
    }

    private static func shortDate(_ iso: String?) -> String {
        guard let iso else { return "—" }
        return String(iso.prefix(10))
    }
}
