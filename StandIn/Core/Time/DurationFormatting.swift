import Foundation

/// Timer and stopwatch strings. No locale formatting: digits must not jitter
/// (both fonts are monospaced-digit).
enum DurationFormatting {
    /// Countdown: `04:32`, or `1:04:32` past an hour. Rounds up so 4:59.2
    /// still reads 05:00 rather than skipping a second.
    static func countdown(_ seconds: TimeInterval) -> String {
        let total = max(0, Int(seconds.rounded(.up)))
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        let remainder = total % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, remainder)
        }
        return String(format: "%02d:%02d", minutes, remainder)
    }

    /// Stopwatch: `01:23.4`, or `1:01:23.4` past an hour.
    static func stopwatch(_ seconds: TimeInterval) -> String {
        let total = max(0, seconds)
        let whole = Int(total)
        let hours = whole / 3600
        let minutes = (whole % 3600) / 60
        let remainder = whole % 60
        let tenths = Int((total * 10).rounded(.down)) % 10
        if hours > 0 {
            return String(format: "%d:%02d:%02d.%d", hours, minutes, remainder, tenths)
        }
        return String(format: "%02d:%02d.%d", minutes, remainder, tenths)
    }
}
