import Foundation
import CoreLocation

// Optional: query Windy's global webcam network for cameras near any point.
// Requires a free Windy Webcams API key (Settings). Without it, Argus falls
// back to the curated catalog + Windy's public map, so the globe still works.
enum WindyWebcamService {
    private struct Resp: Decodable {
        let webcams: [Cam]?
        struct Cam: Decodable {
            let webcamId: Int
            let title: String?
            let status: String?
            let location: Loc?
            let images: Images?
        }
        struct Loc: Decodable {
            let latitude: Double?
            let longitude: Double?
            let city: String?
            let country: String?
        }
        struct Images: Decodable { let current: Current? }
        struct Current: Decodable { let preview: String? }
    }

    static func nearby(_ c: CLLocationCoordinate2D, key: String, radiusKm: Int = 100) async -> [Webcam] {
        guard !key.isEmpty else { return [] }
        var comps = URLComponents(string: "https://api.windy.com/webcams/api/v3/webcams")!
        comps.queryItems = [
            .init(name: "nearby", value: "\(c.latitude),\(c.longitude),\(radiusKm)"),
            .init(name: "limit", value: "15"),
            .init(name: "include", value: "location,images")
        ]
        guard let url = comps.url,
              let resp = try? await Net.json(Resp.self, url, headers: ["x-windy-api-key": key])
        else { return [] }

        return (resp.webcams ?? [])
            .filter { ($0.status ?? "active") == "active" }
            .map { cam in
                let place = [cam.location?.city, cam.location?.country].compactMap { $0 }.joined(separator: ", ")
                return Webcam(id: "windy-\(cam.webcamId)",
                       name: cam.title ?? "Webcam \(cam.webcamId)",
                       country: place.isEmpty ? "Windy Webcams" : place,
                       iso: "",
                       lat: cam.location?.latitude ?? c.latitude,
                       lon: cam.location?.longitude ?? c.longitude,
                       category: .city,
                       windyEmbed: String(cam.webcamId),
                       previewImage: cam.images?.current?.preview)
            }
    }
}
