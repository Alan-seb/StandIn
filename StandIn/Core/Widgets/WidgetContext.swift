import Foundation

/// Everything the Relevance Engine is allowed to look at (ARCHITECTURE §6).
///
/// Pure values only: the engine can then be unit-tested without services.
struct WidgetContext: Equatable, Sendable {
    var now: Date
    var hour: Int
    var batteryLevel: Double?
    var timerRunning: Bool
    var timerRemaining: TimeInterval
    var nextEventStart: Date?
    var isMusicPlaying: Bool
    var weatherIsChanging: Bool

    init(
        now: Date,
        batteryLevel: Double? = nil,
        timerRunning: Bool = false,
        timerRemaining: TimeInterval = 0,
        nextEventStart: Date? = nil,
        isMusicPlaying: Bool = false,
        weatherIsChanging: Bool = false,
        calendar: Calendar = .current
    ) {
        self.now = now
        self.hour = calendar.component(.hour, from: now)
        self.batteryLevel = batteryLevel
        self.timerRunning = timerRunning
        self.timerRemaining = timerRemaining
        self.nextEventStart = nextEventStart
        self.isMusicPlaying = isMusicPlaying
        self.weatherIsChanging = weatherIsChanging
    }
}
