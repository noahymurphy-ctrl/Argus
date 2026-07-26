import SwiftUI
import CoreLocation

@MainActor
final class GlobeModel: ObservableObject {
    enum Tab: String, CaseIterable { case intel = "Intel", news = "News", nearby = "Nearby", cameras = "Cameras" }

    @Published var coord: CLLocationCoordinate2D?
    @Published var placeName = "—"
    @Published var news: [NewsItem] = []
    @Published var pois: [POI] = []
    @Published var cams: [Webcam] = []
    @Published var selectedCam: Webcam?
    @Published var liveFeedUnavailable = false  // no public live cam near a curated pin
    @Published var resolvingFeed = false
    @Published var tab: Tab = .cameras
    @Published var loadingNews = false
    @Published var loadingPOIs = false
    @Published var loadingCams = false

    // AI situation report state.
    @Published var reportZone = ""
    @Published var aiReport: String?
    @Published var aiLoading = false
    @Published var aiError: String?

    var key = ""   // Windy Webcams key, injected by the view.
    private let geocoder = CLGeocoder()

    func investigate(_ c: CLLocationCoordinate2D, key: String, preselect: Webcam?) {
        self.key = key
        coord = c
        placeName = "Locating…"
        news = []; pois = []; cams = []
        selectedCam = preselect
        aiReport = nil; aiError = nil; reportZone = ""
        loadingNews = true; loadingPOIs = true; loadingCams = true
        if tab == .intel { tab = .cameras }

        let curated = WebcamCatalog.nearest(to: c, limit: 10)
        cams = curated
        if selectedCam == nil { selectedCam = curated.first }
        loadingCams = false

        Task { await resolvePlaceAndNews(c) }
        Task { pois = await WikiService.nearby(c); loadingPOIs = false }
        Task {
            let windy = await WindyWebcamService.nearby(c, key: key)
            if !windy.isEmpty {
                cams = windy + curated
                if preselect == nil { selectedCam = windy.first }
                else if let p = preselect, !p.hasInlinePlayer { await swapToNearbyWindy(for: p) }
            }
        }
    }

    // User picked a camera from the list.
    func select(_ cam: Webcam) {
        selectedCam = cam
        liveFeedUnavailable = false
        resolvingFeed = false
        if !cam.hasInlinePlayer && !key.isEmpty {
            resolvingFeed = true
            Task { await swapToNearbyWindy(for: cam) }
        }
        if cam.category == .conflict { generateReport(zone: zoneName(for: cam)) }
    }

    // Replace the viewer with a live Windy cam near a curated location so it
    // plays in-app instead of opening a website. If none exists (common in war
    // zones), flag it so the UI shows an honest "no live camera" state.
    private func swapToNearbyWindy(for cam: Webcam) async {
        let windy = await WindyWebcamService.nearby(cam.coordinate, key: key, radiusKm: 150)
        guard selectedCam?.id == cam.id else { return }
        resolvingFeed = false
        if let best = windy.first { selectedCam = best }
        else { liveFeedUnavailable = true }
    }

    func showConflictList() {
        coord = nil
        placeName = "Conflict Watch"
        cams = WebcamCatalog.inCategory(.conflict)
        pois = []
        if let first = cams.first { select(first); tab = .intel }
    }

    // MARK: AI report
    func generateReport(zone: String) {
        reportZone = zone
        aiReport = nil
        aiError = AIService.unavailableReason
        aiLoading = (aiError == nil)
        guard aiError == nil else { return }
        Task {
            let items = await NewsService.headlines(for: zone)
            news = items
            loadingNews = false
            let heads = items.map { $0.title + ($0.source.isEmpty ? "" : " — \($0.source)") }
            if heads.isEmpty {
                aiError = "No recent headlines found for \(zone) to summarize."
                aiLoading = false
                return
            }
            do {
                aiReport = try await AIService.situationReport(zone: zone, headlines: heads)
            } catch {
                aiError = (error as? LocalizedError)?.errorDescription ?? "AI report failed."
            }
            aiLoading = false
        }
    }

    private func zoneName(for cam: Webcam) -> String {
        var base = cam.name
        for sep in [" — ", " / ", ","] {
            if let r = base.range(of: sep) { base = String(base[..<r.lowerBound]); break }
        }
        base = base.trimmingCharacters(in: .whitespaces)
        return cam.country.isEmpty ? base : "\(base), \(cam.country)"
    }

    private func resolvePlaceAndNews(_ c: CLLocationCoordinate2D) async {
        let loc = CLLocation(latitude: c.latitude, longitude: c.longitude)
        var place = String(format: "%.3f, %.3f", c.latitude, c.longitude)
        if let marks = try? await geocoder.reverseGeocodeLocation(loc), let m = marks.first {
            let parts = [m.locality ?? m.subAdministrativeArea ?? m.administrativeArea, m.country]
                .compactMap { $0 }
            if !parts.isEmpty { place = parts.joined(separator: ", ") }
        }
        placeName = place
        let query = place.contains(",") ? place : (place.first(where: { $0.isLetter }) != nil ? place : "world")
        news = await NewsService.headlines(for: query)
        loadingNews = false
    }
}
