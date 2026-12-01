/// In-app widget kinds (DESIGN §6). System WidgetKit widgets cannot be embedded (D10).
enum WidgetKind: String, Codable, CaseIterable, Identifiable, Sendable {
    case clock
    case monthCalendar
    case date
    case weather
    case calendar
    case battery
    case nowPlaying
    case timer
    case stopwatch

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .clock: return "Clock"
        case .monthCalendar: return "Month calendar"
        case .date: return "Date"
        case .weather: return "Weather"
        case .calendar: return "Calendar"
        case .battery: return "Battery"
        case .nowPlaying: return "Now Playing"
        case .timer: return "Timer"
        case .stopwatch: return "Stopwatch"
        }
    }

    /// SF Symbols from DESIGN §19.
    var systemImage: String {
        switch self {
        case .clock: return "clock"
        case .monthCalendar: return "calendar"
        case .date: return "calendar"
        case .weather: return "cloud.sun.fill"
        case .calendar: return "calendar.badge.clock"
        case .battery: return "battery.100"
        case .nowPlaying: return "music.note"
        case .timer: return "timer"
        case .stopwatch: return "stopwatch"
        }
    }
}
