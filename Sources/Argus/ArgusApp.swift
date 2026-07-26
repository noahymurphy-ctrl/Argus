import SwiftUI

@main
struct ArgusApp: App {
    @StateObject private var state = AppState()

    init() {
        // Ensure the Metal performance HUD never overlays Argus, regardless of
        // any inherited MTL_HUD_ENABLED environment variable. Runs before the
        // first Metal layer is created.
        unsetenv("MTL_HUD_ENABLED")
        setenv("MTL_HUD_ENABLED", "0", 1)
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(state)
                .frame(minWidth: 1080, minHeight: 720)
                .preferredColorScheme(.dark)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1280, height: 840)
    }
}
