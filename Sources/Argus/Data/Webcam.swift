import Foundation
import CoreLocation

// A viewable public webcam. `embed` loads in the in-app browser; `page` is an
// external fallback. `youtube` is a 24/7 live stream id when available.
struct Webcam: Identifiable {
    enum Category: String, CaseIterable {
        case city, beach, traffic, landmark, nature, conflict
        var label: String {
            switch self {
            case .city: return "City"; case .beach: return "Beach"
            case .traffic: return "Traffic"; case .landmark: return "Landmark"
            case .nature: return "Nature"; case .conflict: return "Conflict Watch"
            }
        }
        var tint: String { self == .conflict ? "violet" : "teal" }
    }

    let id: String
    let name: String
    let country: String
    let iso: String
    let lat: Double
    let lon: Double
    let category: Category
    var youtube: String? = nil    // youtube live video id
    var page: String? = nil       // external webcam page
    var windyEmbed: String? = nil // windy player id (numeric)
    var previewImage: String? = nil // windy current-image URL (instant still)

    var coordinate: CLLocationCoordinate2D { .init(latitude: lat, longitude: lon) }

    // True only when we have a clean, chrome-free embeddable stream. Otherwise
    // the inspector shows a satellite preview + external link instead of
    // embedding a cluttered full webpage.
    var hasInlinePlayer: Bool { youtube != nil || windyEmbed != nil }

    // URL to show inside the app's WebView.
    var embedURL: URL? {
        if let yt = youtube {
            return URL(string: "https://www.youtube.com/embed/\(yt)?autoplay=1&mute=1&playsinline=1")
        }
        if let w = windyEmbed {
            // The /day timelapse player reliably plays for interval still-image
            // cams (the majority); its built-in dropdown exposes the live stream
            // for the minority of cams that actually have one.
            return URL(string: "https://webcams.windy.com/webcams/public/embed/player/\(w)/day")
        }
        if let p = page { return URL(string: p) }
        return Webcam.windyExplore(lat: lat, lon: lon)
    }

    var externalURL: URL? {
        if let w = windyEmbed { return URL(string: "https://www.windy.com/webcams/\(w)") }
        if let p = page { return URL(string: p) }
        if let yt = youtube { return URL(string: "https://www.youtube.com/watch?v=\(yt)") }
        return Webcam.windyExplore(lat: lat, lon: lon)
    }

    // Windy's public global webcam map centered on a point — works for any
    // country with no API key. The always-available fallback.
    static func windyExplore(lat: Double, lon: Double, zoom: Int = 9) -> URL? {
        URL(string: "https://www.windy.com/webcams?\(lat),\(lon),\(zoom)")
    }

    func distance(to c: CLLocationCoordinate2D) -> CLLocationDistance {
        CLLocation(latitude: lat, longitude: lon)
            .distance(from: CLLocation(latitude: c.latitude, longitude: c.longitude))
    }
}
