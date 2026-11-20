import SwiftUI

@main
struct StandInApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var settingsStore = SettingsStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(settingsStore)
                .preferredColorScheme(.dark)
        }
    }
}
