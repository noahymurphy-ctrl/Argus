import Foundation

// DNS lookups via Cloudflare DNS-over-HTTPS (free, no key).
struct DNSRecord: Identifiable {
    let id = UUID()
    let type: String
    let value: String
    let ttl: Int
}

enum DNSService {
    private struct DoHAnswer: Decodable { let name: String?; let type: Int?; let TTL: Int?; let data: String? }
    private struct DoHResponse: Decodable { let Answer: [DoHAnswer]? }

    static let typeNames: [Int: String] = [
        1: "A", 2: "NS", 5: "CNAME", 6: "SOA", 15: "MX",
        16: "TXT", 28: "AAAA", 33: "SRV", 257: "CAA"
    ]

    static func query(_ domain: String, type: String) async throws -> [DNSRecord] {
        var comps = URLComponents(string: "https://cloudflare-dns.com/dns-query")!
        comps.queryItems = [
            .init(name: "name", value: domain),
            .init(name: "type", value: type)
        ]
        let resp = try await Net.json(DoHResponse.self, comps.url!,
                                      headers: ["Accept": "application/dns-json"])
        return (resp.Answer ?? []).map {
            DNSRecord(type: typeNames[$0.type ?? 0] ?? "TYPE\($0.type ?? 0)",
                      value: $0.data ?? "", ttl: $0.TTL ?? 0)
        }
    }

    // Fetch a set of record types concurrently.
    static func survey(_ domain: String, types: [String]) async -> [DNSRecord] {
        await withTaskGroup(of: [DNSRecord].self) { group in
            for t in types {
                group.addTask { (try? await query(domain, type: t)) ?? [] }
            }
            var all: [DNSRecord] = []
            for await recs in group { all.append(contentsOf: recs) }
            return all
        }
    }

    static func mxHosts(_ domain: String) async -> [String] {
        let recs = (try? await query(domain, type: "MX")) ?? []
        // MX data looks like "10 mail.example.com."
        return recs.compactMap { rec in
            rec.value.split(separator: " ").last.map { String($0).trimmingCharacters(in: CharacterSet(charactersIn: ".")) }
        }
    }
}
