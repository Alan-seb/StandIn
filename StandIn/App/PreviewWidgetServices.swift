#if DEBUG
import Foundation

@MainActor
final class PreviewCalendarService: CalendarServicing {
    var access: CalendarAccess = .granted
    var onChange: (() -> Void)?

    func requestAccess() async -> CalendarAccess { access }

    func eventDays(in month: DateInterval, calendar: Calendar) -> Set<Date> {
        Set([6, 18, 23].compactMap { calendar.date(byAdding: .day, value: $0, to: month.start) })
    }

    func upcomingEvents(limit: Int, now: Date) -> [CalendarEvent] {
        let meeting = CalendarEvent(
            id: "preview-meeting", title: "Project review",
            start: now.addingTimeInterval(18 * 60), end: now.addingTimeInterval(48 * 60),
            isAllDay: false
        )
        return Array([meeting].prefix(limit))
    }
}

struct PreviewWeatherService: WeatherServicing {
    static let snapshot = WeatherSnapshot(
        temperature: 28, high: 31, low: 22, weatherCode: 1,
        isDay: true, hourly: [28, 29, 30, 31, 30, 28], unitSymbol: "°C", fetchedAt: .now
    )

    func fetch(latitude: Double, longitude: Double, now: Date) async throws -> WeatherSnapshot {
        var reading = Self.snapshot
        reading.fetchedAt = now
        return reading
    }
}

final class PreviewWeatherCache: WeatherCaching {
    private var snapshot = PreviewWeatherService.snapshot
    func load() -> WeatherSnapshot? { snapshot }
    func save(_ snapshot: WeatherSnapshot) { self.snapshot = snapshot }
}
#endif
