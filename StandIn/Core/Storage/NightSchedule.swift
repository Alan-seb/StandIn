/// When Night mode (red-only theme) is active (DESIGN §17).
struct NightSchedule: Codable, Equatable, Sendable {
    enum Mode: String, Codable, CaseIterable, Identifiable, Sendable {
        case off
        case always
        case sunsetSunrise
        case fixed

        var id: String { rawValue }

        var displayName: String {
            switch self {
            case .off: return "Off"
            case .always: return "Always on"
            case .sunsetSunrise: return "Sunset to sunrise"
            case .fixed: return "Custom hours"
            }
        }
    }

    var mode: Mode
    /// Minutes after midnight. Only used when `mode == .fixed`.
    var startMinutes: Int
    var endMinutes: Int

    init(mode: Mode = .sunsetSunrise, startMinutes: Int = 22 * 60, endMinutes: Int = 7 * 60) {
        self.mode = mode
        self.startMinutes = startMinutes
        self.endMinutes = endMinutes
    }

    static let standard = NightSchedule()

    /// True when the given time of day falls inside the fixed window.
    /// Windows may wrap midnight (e.g. 22:00 → 07:00). `sunsetSunrise` is
    /// resolved by `SolarCalculator` (Phase 2), so it never matches here.
    func isActive(minutesAfterMidnight minutes: Int) -> Bool {
        guard mode == .fixed else { return false }
        let start = Self.wrapToDay(startMinutes)
        let end = Self.wrapToDay(endMinutes)
        guard start != end else { return false }
        let value = Self.wrapToDay(minutes)
        if start < end {
            return value >= start && value < end
        }
        return value >= start || value < end
    }

    func normalized() -> NightSchedule {
        NightSchedule(
            mode: mode,
            startMinutes: Self.wrapToDay(startMinutes),
            endMinutes: Self.wrapToDay(endMinutes)
        )
    }

    private static func wrapToDay(_ minutes: Int) -> Int {
        let day = 24 * 60
        let remainder = minutes % day
        return remainder >= 0 ? remainder : remainder + day
    }
}
