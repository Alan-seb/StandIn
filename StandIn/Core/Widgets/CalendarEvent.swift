import Foundation

/// EventKit data reduced to the fields the Calendar widget needs.
struct CalendarEvent: Identifiable, Equatable, Sendable {
    var id: String
    var title: String
    var start: Date
    var end: Date
    var isAllDay: Bool
    var location: String?

    var timeText: String {
        isAllDay ? "All day" : start.formatted(date: .omitted, time: .shortened)
    }
}
