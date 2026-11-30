import Foundation

/// Fixed UTC calendar so daylight math and power windows are date-independent.
enum TestCalendar {
    static let utc: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }()
}

extension Date {
    /// Parses an ISO-8601 instant, e.g. `"2024-06-21T12:00:00Z"`.
    static func utc(_ string: String) -> Date {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        guard let date = formatter.date(from: string) else {
            preconditionFailure("Invalid test date: \(string)")
        }
        return date
    }
}
