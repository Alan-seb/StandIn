import Foundation

/// Short, glanceable time copy for widget secondary lines (DESIGN §9/§13).
enum RelativeTime {
    /// "now", "in 18m", "in 2h", or a date for anything further out.
    static func until(_ date: Date, from now: Date) -> String {
        let seconds = date.timeIntervalSince(now)
        if seconds <= 30 { return "now" }
        let minutes = Int(seconds / 60)
        if minutes < 60 { return "in \(minutes)m" }
        let hours = minutes / 60
        if hours < 24 { return "in \(hours)h" }
        return date.formatted(.dateTime.weekday(.abbreviated).hour().minute())
    }

    /// "just now", "12m ago", "3h ago".
    static func ago(_ date: Date, from now: Date) -> String {
        let minutes = Int(max(0, now.timeIntervalSince(date)) / 60)
        if minutes < 1 { return "just now" }
        if minutes < 60 { return "\(minutes)m ago" }
        return "\(minutes / 60)h ago"
    }

    /// "updated 3h ago" (shown when weather is older than 3 h).
    static func updated(_ date: Date, from now: Date) -> String {
        "updated \(ago(date, from: now))"
    }
}
