import AppIntents

@available(iOS 26.0, *)
struct OpenAlarmIntent: LiveActivityIntent {
    static var title: LocalizedStringResource { "Open StandIn alarm" }
    static var supportedModes: IntentModes { .foreground(.immediate) }
    static var isDiscoverable: Bool { false }

    func perform() async throws -> some IntentResult { .result() }
}
