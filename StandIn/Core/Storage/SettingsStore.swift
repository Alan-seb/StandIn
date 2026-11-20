import Observation

/// Single source of truth for persisted configuration (D11).
///
/// Views only read `settings` and call `update`; they never touch persistence.
/// Writes go through `normalized()` so invariants hold even if a caller passes
/// nonsense (a slider bug can never corrupt the saved file).
@MainActor
@Observable
final class SettingsStore {
    private(set) var settings: AppSettings

    private let persistence: SettingsPersisting

    init(persistence: SettingsPersisting = FileSettingsPersistence()) {
        self.persistence = persistence
        let loaded = persistence.load() ?? AppSettings.standard
        self.settings = loaded.normalized()
    }

    /// Mutates a copy, normalizes it, and saves only when something changed.
    func update(_ mutate: (inout AppSettings) -> Void) {
        var draft = settings
        mutate(&draft)
        let normalized = draft.normalized()
        guard normalized != settings else { return }
        settings = normalized
        persistence.save(normalized)
    }

    func resetToDefaults() {
        let defaults = AppSettings.standard
        guard defaults != settings else { return }
        settings = defaults
        persistence.save(defaults)
    }
}

#if DEBUG
extension SettingsStore {
    /// Store backed by memory, for previews and tests.
    static func preview(_ settings: AppSettings = .standard) -> SettingsStore {
        SettingsStore(persistence: InMemorySettingsPersistence(stored: settings))
    }
}
#endif
