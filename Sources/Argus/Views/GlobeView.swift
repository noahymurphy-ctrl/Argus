import SwiftUI
import MapKit
import CoreLocation

struct GlobeView: View {
    @EnvironmentObject var state: AppState
    @StateObject private var model = GlobeModel()
    @State private var camera: MapCameraPosition = .camera(
        MapCamera(centerCoordinate: .init(latitude: 25, longitude: 5), distance: 42_000_000))

    var body: some View {
        HStack(spacing: 0) {
            mapPane
            Divider().overlay(Theme.stroke)
            GlobeInspector(model: model)
                .frame(width: 430)
                .background(Theme.bgInset)
        }
    }

    private var mapPane: some View {
        ZStack(alignment: .top) {
            MapReader { proxy in
                Map(position: $camera) {
                    ForEach(WebcamCatalog.all) { cam in
                        Annotation("", coordinate: cam.coordinate) {
                            Circle()
                                .fill(cam.category == .conflict ? Theme.violet : Theme.teal)
                                .frame(width: cam.category == .conflict ? 8 : 5,
                                       height: cam.category == .conflict ? 8 : 5)
                                .overlay(Circle().strokeBorder(.white.opacity(0.5), lineWidth: 0.5))
                                .shadow(color: (cam.category == .conflict ? Theme.violet : Theme.teal).opacity(0.8), radius: 4)
                                .onTapGesture { pick(cam.coordinate, focus: cam) }
                        }
                    }
                    if let sel = model.coord {
                        Annotation(model.placeName, coordinate: sel) {
                            Image(systemName: "scope")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundStyle(Theme.amber)
                                .shadow(color: Theme.amber, radius: 8)
                        }
                    }
                }
                .mapStyle(.imagery(elevation: .realistic))
                .onTapGesture { loc in
                    if let c = proxy.convert(loc, from: .local) { pick(c, focus: nil) }
                }
            }
            topBar
        }
    }

    private var topBar: some View {
        HStack(spacing: 8) {
            HStack(spacing: 7) {
                Image(systemName: "hand.tap.fill").font(.system(size: 11))
                Text("Click the globe anywhere").font(Theme.mono(11, .medium))
            }
            .foregroundStyle(Theme.text)
            .padding(.horizontal, 12).padding(.vertical, 8)
            .background(.ultraThinMaterial, in: Capsule())

            Spacer()

            quickJump("Biloxi", Theme.amber) { jump(30.3935, -88.8853, 60000) }
            quickJump("Conflict Watch", Theme.violet) {
                model.key = state.windyKey
                model.showConflictList()
                jump(35, 40, 9_000_000)
            }
        }
        .padding(14)
    }

    private func quickJump(_ title: String, _ color: Color, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(Theme.mono(11, .semibold))
                .foregroundStyle(color)
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(.ultraThinMaterial, in: Capsule())
                .overlay(Capsule().strokeBorder(color.opacity(0.5), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func pick(_ c: CLLocationCoordinate2D, focus: Webcam?) {
        model.investigate(c, key: state.windyKey, preselect: focus)
        if let f = focus {
            withAnimation(.easeInOut(duration: 0.8)) {
                camera = .camera(MapCamera(centerCoordinate: f.coordinate, distance: 400_000))
            }
        }
        state.log(.location, query: String(format: "%.3f, %.3f", c.latitude, c.longitude),
                  summary: focus?.name ?? "map pin")
    }

    private func jump(_ lat: Double, _ lon: Double, _ dist: Double) {
        let c = CLLocationCoordinate2D(latitude: lat, longitude: lon)
        withAnimation(.easeInOut(duration: 0.9)) {
            camera = .camera(MapCamera(centerCoordinate: c, distance: dist))
        }
        if dist < 200000 { model.investigate(c, key: state.windyKey, preselect: nil) }
    }
}
