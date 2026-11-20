/// Power states of the display (ARCHITECTURE §3).
///
/// The state machine itself is `PowerEngine` (Phase 2). The enum lives here from
/// Phase 0 because the UI, theme and refresh policy all key off it.
enum PowerState: String, Codable, CaseIterable, Sendable {
    case active
    case dimmed
    case night
    case sleeping

    /// Palette used for this state. `sleeping` renders pure black.
    var appearance: ThemeAppearance {
        switch self {
        case .active, .dimmed, .sleeping: return .normal
        case .night: return .night
        }
    }

    /// `false` only in `Sleeping`: no content, no timers, no network.
    var showsContent: Bool {
        self != .sleeping
    }
}
