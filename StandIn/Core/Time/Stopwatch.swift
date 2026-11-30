import Foundation

/// In-memory stopwatch for the Stopwatch widget. Same rule as the timer: the
/// model stores an origin date, the view derives elapsed time from the clock.
struct Stopwatch: Equatable, Sendable {
    private(set) var accumulated: TimeInterval = 0
    private(set) var startedAt: Date?
    private(set) var laps: [TimeInterval] = []

    var isRunning: Bool { startedAt != nil }

    func elapsed(at date: Date) -> TimeInterval {
        guard let startedAt else { return accumulated }
        return accumulated + max(0, date.timeIntervalSince(startedAt))
    }

    mutating func start(at date: Date) {
        guard startedAt == nil else { return }
        startedAt = date
    }

    mutating func pause(at date: Date) {
        guard isRunning else { return }
        accumulated = elapsed(at: date)
        self.startedAt = nil
    }

    mutating func toggle(at date: Date) {
        if isRunning { pause(at: date) } else { start(at: date) }
    }

    mutating func lap(at date: Date) {
        guard isRunning else { return }
        laps.append(elapsed(at: date))
    }

    mutating func reset() {
        accumulated = 0
        startedAt = nil
        laps = []
    }

    /// Primary control (DESIGN §6/§13): Start when idle, Lap while running.
    mutating func startOrLap(at date: Date) {
        if isRunning { lap(at: date) } else { start(at: date) }
    }

    /// Secondary control: Stop while running, Reset when idle.
    mutating func stopOrReset(at date: Date) {
        if isRunning { pause(at: date) } else { reset() }
    }
}
