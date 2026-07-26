import Foundation
import CoreLocation

struct POI: Identifiable {
    let id = UUID()
    let title: String
    let distanceM: Int
    let pageURL: URL?
    var distanceText: String {
        distanceM >= 1000 ? String(format: "%.1f km", Double(distanceM)/1000) : "\(distanceM) m"
    }
}

// "What's here" — Wikipedia geosearch for landmarks/points near a coordinate.
enum WikiService {
    private struct Resp: Decodable {
        struct Query: Decodable { let geosearch: [Geo] }
        struct Geo: Decodable { let pageid: Int; let title: String; let dist: Double }
        let query: Query?
    }

    static func nearby(_ coord: CLLocationCoordinate2D) async -> [POI] {
        var comps = URLComponents(string: "https://en.wikipedia.org/w/api.php")!
        comps.queryItems = [
            .init(name: "action", value: "query"),
            .init(name: "list", value: "geosearch"),
            .init(name: "gscoord", value: "\(coord.latitude)|\(coord.longitude)"),
            .init(name: "gsradius", value: "10000"),
            .init(name: "gslimit", value: "15"),
            .init(name: "format", value: "json")
        ]
        guard let resp = try? await Net.json(Resp.self, comps.url!) else { return [] }
        return (resp.query?.geosearch ?? []).map { g in
            let slug = g.title.replacingOccurrences(of: " ", with: "_")
                .addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? g.title
            return POI(title: g.title, distanceM: Int(g.dist),
                       pageURL: URL(string: "https://en.wikipedia.org/wiki/\(slug)"))
        }
    }
}
