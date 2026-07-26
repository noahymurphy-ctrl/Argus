import SwiftUI
import MapKit

// A clean satellite snapshot of a camera's location, used when we don't have a
// chrome-free embeddable stream. No web chrome, just imagery + a marker.
struct CamSnapshot: View {
    let cam: Webcam
    @State private var image: NSImage?
    @State private var failed = false

    var body: some View {
        ZStack {
            if let image {
                Image(nsImage: image).resizable().scaledToFill()
            } else {
                LinearGradient(colors: [Theme.bgRaised, Theme.bgInset],
                               startPoint: .top, endPoint: .bottom)
                if !failed {
                    ProgressView().controlSize(.small).tint(Theme.amber)
                } else {
                    Image(systemName: "globe.americas.fill")
                        .font(.system(size: 30)).foregroundStyle(Theme.textFaint)
                }
            }
            // Marker + gradient scrim for legibility.
            LinearGradient(colors: [.clear, .black.opacity(0.55)],
                           startPoint: .center, endPoint: .bottom)
            VStack {
                Spacer()
                HStack(spacing: 6) {
                    Image(systemName: "mappin.circle.fill")
                        .foregroundStyle(cam.category == .conflict ? Theme.violet : Theme.amber)
                    Text("Live feed opens in browser")
                        .font(Theme.mono(10)).foregroundStyle(.white.opacity(0.85))
                    Spacer()
                }
                .padding(10)
            }
            Image(systemName: "scope")
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(Theme.amber)
                .shadow(color: .black.opacity(0.8), radius: 4)
        }
        .task(id: cam.id) { await load() }
    }

    private func load() async {
        image = nil; failed = false
        let opts = MKMapSnapshotter.Options()
        opts.region = MKCoordinateRegion(center: cam.coordinate,
                                         latitudinalMeters: 3500, longitudinalMeters: 3500)
        opts.mapType = .hybridFlyover
        opts.size = CGSize(width: 430, height: 240)
        opts.showsBuildings = true
        let shooter = MKMapSnapshotter(options: opts)
        let result: MKMapSnapshotter.Snapshot? = await withCheckedContinuation { cont in
            shooter.start(with: .global(qos: .userInitiated)) { snap, _ in cont.resume(returning: snap) }
        }
        await MainActor.run {
            if let snap = result { image = snap.image } else { failed = true }
        }
    }
}
