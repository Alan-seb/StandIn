import Foundation

/// In-memory countdown for the Timer widget.
///
/// It stores an end date instead of keeping a `Timer`: the view asks for
/// `remaining(at:)` on each tick, so nothing polls while the screen sleeps.
/// The timer remains a session-level convenience. TimerStore owns system alerts.
struct CountdownTimer: Equatable, Sendable {
    static let defaultDuration: TimeInterval = 5 * 60

    private(set) var duration: TimeInterval
    private(set) var remaining: TimeInterval
    private(set) var isRunning = false
    private var endDate: Date?

    init(duration: TimeInterval = CountdownTimer.defaultDuration) {
        let safe = max(1, duration)
        self.duration = safe
        self.remaining = safe
    }

    func remaining(at date: Date) -> TimeInterval {
        guard isRunning, let endDate else { return remaining }
        return min(remaining, max(0, endDate.timeIntervalSince(date)))
    }

    func isFinished(at date: Date) -> Bool {
        remaining(at: date) <= 0
    }

    func progress(at date: Date) -> Double {
        guard duration > 0 else { return 0 }
        return min(max(remaining(at: date) / duration, 0), 1)
    }

    mutating func start(at date: Date) {
        guard !isRunning, remaining > 0 else { return }
        endDate = date.addingTimeInterval(remaining)
        isRunning = true
    }

    mutating func pause(at date: Date) {
        guard isRunning else { return }
        remaining = remaining(at: date)
        endDate = nil
        isRunning = false
    }

    mutating func finishIfElapsed(at date: Date) {
        guard isRunning, isFinished(at: date) else { return }
        pause(at: date)
    }

    mutating func reset() {
        remaining = duration
        endDate = nil
        isRunning = false
    }

    /// "Start" when idle, "Pause" while running, and a fresh run once elapsed.
    mutating func toggle(at date: Date) {
        guard isRunning else {
            if remaining <= 0 { remaining = duration }
            start(at: date)
            return
        }
        if remaining(at: date) <= 0 {
            reset()
            start(at: date)
        } else {
            pause(at: date)
        }
    }
}
