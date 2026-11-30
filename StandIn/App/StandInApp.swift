import SwiftUI

@main
struct StandInApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var appState: AppState

    init() {
        _appState = State(initialValue: AppState.live())
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(appState)
                .environment(appState.settingsStore)
                .preferredColorScheme(.dark)
        }
    }
}
