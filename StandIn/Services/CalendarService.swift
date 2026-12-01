import EventKit

enum CalendarAccess: Equatable, Sendable {
    case notDetermined
    case granted
    case denied
}

/// EventKit seam. Read-only: the Calendar widget never writes events.
@MainActor
protocol CalendarServicing: AnyObject {
    var access: CalendarAccess { get }
    /// Fires when the calendar database changes (sync, new event).
    var onChange: (() -> Void)? { get set }
    func requestAccess() async -> CalendarAccess
    func upcomingEvents(limit: Int, now: Date) -> [CalendarEvent]
    func eventDays(in month: DateInterval, calendar: Calendar) -> Set<Date>
}

extension CalendarServicing {
    func eventDays(in month: DateInterval, calendar: Calendar) -> Set<Date> { [] }
}

@MainActor
final class CalendarService: CalendarServicing {
    private let store = EKEventStore()
    private var observer: NSObjectProtocol?
    var onChange: (() -> Void)?

    init() {
        observer = NotificationCenter.default.addObserver(
            forName: .EKEventStoreChanged,
            object: store,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.onChange?()
            }
        }
    }

    var access: CalendarAccess {
        switch EKEventStore.authorizationStatus(for: .event) {
        case .fullAccess:
            return .granted
        case .notDetermined:
            return .notDetermined
        default:
            return .denied
        }
    }

    func requestAccess() async -> CalendarAccess {
        guard access == .notDetermined else { return access }
        // iOS 17+ full-access request; denial is a normal, silent outcome.
        _ = try? await store.requestFullAccessToEvents()
        return access
    }

    func eventDays(in month: DateInterval, calendar: Calendar) -> Set<Date> {
        guard access == .granted else { return [] }
        let predicate = store.predicateForEvents(withStart: month.start, end: month.end, calendars: nil)
        let events = store.events(matching: predicate).filter { $0.status != .canceled }
        var days = Set<Date>()
        for event in events {
            let end = min(event.endDate, month.end)
            var day = calendar.startOfDay(for: max(event.startDate, month.start))
            while day < end {
                days.insert(day)
                guard let next = calendar.date(byAdding: .day, value: 1, to: day), next > day else { break }
                day = next
            }
        }
        return days
    }

    func upcomingEvents(limit: Int, now: Date) -> [CalendarEvent] {
        guard access == .granted, limit > 0 else { return [] }
        let start = now.addingTimeInterval(-60)
        let end = now.addingTimeInterval(7 * 24 * 60 * 60)
        let predicate = store.predicateForEvents(withStart: start, end: end, calendars: nil)
        let events = store.events(matching: predicate)
            .filter { $0.status != .canceled && $0.endDate > now }
            .sorted { $0.startDate < $1.startDate }

        return events.prefix(limit).map { event in
            CalendarEvent(
                id: event.eventIdentifier ?? UUID().uuidString,
                title: event.title ?? "Untitled",
                start: event.startDate,
                end: event.endDate,
                isAllDay: event.isAllDay,
                location: event.location
            )
        }
    }
}
