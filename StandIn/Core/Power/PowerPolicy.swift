import Foundation

/// Sunrise/sunset provider injected into the engine (nil when unknown).
typealias SolarDayProvider = (Date) -> SolarDay?

/// Power configuration derived from `AppSettings`.
struct PowerPolicy: Equatable, Sendable {
    var batteryGuardPercent: Int
    var autoOffMinutes: Int?
    var dimAfterSeconds: Int
    var nightSchedule: NightSchedule
    var nightBrightness: Double
    var preferredBrightness: Double?

    init(
        batteryGuardPercent: Int = 20,
        autoOffMinutes: Int? = nil,
        dimAfterSeconds: Int = 120,
        nightSchedule: NightSchedule = .standard,
        nightBrightness: Double = PowerLevels.night,
        preferredBrightness: Double? = nil
    ) {
        self.batteryGuardPercent = batteryGuardPercent
        self.autoOffMinutes = autoOffMinutes
        self.dimAfterSeconds = dimAfterSeconds
        self.nightSchedule = nightSchedule
        self.nightBrightness = nightBrightness
        self.preferredBrightness = preferredBrightness
    }

    init(settings: AppSettings) {
        self.init(
            batteryGuardPercent: settings.batteryGuardPercent,
            autoOffMinutes: settings.autoOffMinutes,
            dimAfterSeconds: settings.dimAfterSeconds,
            nightSchedule: settings.nightSchedule,
            nightBrightness: settings.nightBrightness,
            preferredBrightness: settings.preferredBrightness
        )
    }
}

/// Fixed brightness levels per power state (DESIGN §8).
enum PowerLevels {
    static let dimmed: Double = 0.10
    static let night: Double = 0.04
    static let sleeping: Double = 0.0
    static let dimmedContentOpacity: Double = 0.60
    static let nightContentOpacity: Double = 0.80
    /// DESIGN §9: warn, then sleep thirty seconds later.
    static let guardWarningSeconds: TimeInterval = 30
    /// Night window used when sunset/sunrise is unavailable (no location yet).
    static let fallbackNightStartMinutes = 22 * 60
    static let fallbackNightEndMinutes = 7 * 60
}

enum SleepReason: Equatable, Sendable {
    case batteryGuard
    case autoOff
}
