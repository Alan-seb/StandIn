/// Bounds and option lists for persisted settings.
///
/// UI and normalization read the same constants, so a Settings control can
/// never produce a value the model would reject.
enum SettingsLimits {
    /// Pages: Widgets · Photos · Clock (D6).
    static let pageCount = 3
    static let photosPage = 1
    static let defaultPage = 2

    static let batteryGuard = 5...50
    static let autoOffMinutes = 15...(24 * 60)
    static let dimAfterSeconds = 10...(30 * 60)
    static let editTimeoutSeconds = 30
    static let nightBrightness = 0.03...0.05
    static let widgetPage = 0
    static let photoIntervalSeconds = 5...(60 * 60)
    static let snoozeMinutes = 1...30
    /// App-controlled display brightness (not a percentage).
    static let brightness = 0.05...1.0
    static let maxClockFaces = 20
    static let maxWidgetsPerStack = 12

    /// Options offered in Settings (DESIGN §17).
    static let autoOffOptions = [60, 120, 240, 480]
    static let photoIntervalOptions = [10, 30, 60, 300]
    static let dimAfterOptions = [30, 60, 120, 300, 600]
}

extension Int {
    /// Clamp into `range`. Only used by `AppSettings.normalized()`.
    func clamped(to range: ClosedRange<Int>) -> Int {
        if self < range.lowerBound { return range.lowerBound }
        if self > range.upperBound { return range.upperBound }
        return self
    }
}
