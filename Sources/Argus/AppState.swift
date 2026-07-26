import SwiftUI
import Combine

// App-wide settings (optional API keys) and a lightweight local case history.
@MainActor
final class AppState: ObservableObject {
    // Optional keys — the app works fully without them; these just unlock extras.
    @AppStorage("hibpKey")  var hibpKey: String = ""      // HaveIBeenPwned breach API
    @AppStorage("windyKey") var windyKey: String = ""     // Windy Webcams — global coverage

    @Published var cases: [CaseRecord] = []

    private let saveURL: URL = {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Argus", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("cases.json")
    }()

    init() { load() }

    func log(_ kind: CaseRecord.Kind, query: String, summary: String) {
        let rec = CaseRecord(id: UUID(), kind: kind, query: query, summary: summary, date: Date())
        cases.insert(rec, at: 0)
        if cases.count > 200 { cases.removeLast(cases.count - 200) }
        save()
    }

    func delete(_ rec: CaseRecord) {
        cases.removeAll { $0.id == rec.id }
        save()
    }

    func clearAll() { cases.removeAll(); save() }

    private func load() {
        guard let data = try? Data(contentsOf: saveURL),
              let decoded = try? JSONDecoder().decode([CaseRecord].self, from: data) else { return }
        cases = decoded
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(cases) else { return }
        try? data.write(to: saveURL)
    }
}

struct CaseRecord: Identifiable, Codable, Equatable {
    enum Kind: String, Codable {
        case email, phone, domain, location
        var icon: String {
            switch self {
            case .email:    return "envelope"
            case .phone:    return "phone"
            case .domain:   return "globe"
            case .location: return "mappin.and.ellipse"
            }
        }
        var color: Color {
            switch self {
            case .email:    return Theme.teal
            case .phone:    return Theme.amber
            case .domain:   return Theme.violet
            case .location: return Theme.coral
            }
        }
    }
    let id: UUID
    let kind: Kind
    let query: String
    let summary: String
    let date: Date
}

enum Section: String, CaseIterable, Identifiable {
    case email, phone, domain, globe, cases, settings
    var id: String { rawValue }
    var title: String {
        switch self {
        case .email:    return "Email Recon"
        case .phone:    return "Phone Recon"
        case .domain:   return "Domain / IP"
        case .globe:    return "Live Globe"
        case .cases:    return "Case Log"
        case .settings: return "Settings"
        }
    }
    var icon: String {
        switch self {
        case .email:    return "envelope.badge.shield.half.filled"
        case .phone:    return "phone.badge.waveform"
        case .domain:   return "network"
        case .globe:    return "globe.americas.fill"
        case .cases:    return "tray.full"
        case .settings: return "gearshape"
        }
    }
}
