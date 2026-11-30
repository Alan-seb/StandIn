import AppIntents
import Foundation

extension Notification.Name {
    static let startStandInRequested = Notification.Name("com.alox.standin.startRequested")
}

struct StartStandInIntent: AppIntent {
    static var title: LocalizedStringResource { "Start StandIn" }
    static var description: IntentDescription { IntentDescription("Opens StandIn and wakes its display.") }

    static var openAppWhenRun: Bool { true }

    @available(iOS 26.0, *)
    static var supportedModes: IntentModes { .foreground(.immediate) }

    @MainActor
    func perform() async throws -> some IntentResult {
        NotificationCenter.default.post(name: .startStandInRequested, object: nil)
        return .result()
    }
}

struct StandInShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartStandInIntent(),
            phrases: ["Start \(.applicationName)", "Open \(.applicationName)"],
            shortTitle: "Start StandIn",
            systemImageName: "clock"
        )
    }
}
