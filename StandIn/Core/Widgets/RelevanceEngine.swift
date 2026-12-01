import Foundation

/// Picks which widget a Smart Stack should show (ARCHITECTURE §6).
///
/// Scores are additive and deterministic. Ties keep the current widget, so a
/// stack never flickers between equally relevant cards; when the current widget
/// falls out of the lead, the next tied card after it wins.
enum RelevanceEngine {
    static func baseScore(for kind: WidgetKind) -> Int {
        switch kind {
        case .date, .battery: return 10
        case .weather, .calendar, .timer, .stopwatch, .clock, .monthCalendar: return 5
        case .nowPlaying: return 0
        }
    }

    static func score(of kind: WidgetKind, in context: WidgetContext) -> Int {
        var score = baseScore(for: kind)
        switch kind {
        case .timer:
            if context.timerRunning && context.timerRemaining > 0 { score += 50 }
        case .calendar:
            if let start = context.nextEventStart,
               start >= context.now,
               start.timeIntervalSince(context.now) <= 60 * 60 {
                score += 40
            }
        case .nowPlaying:
            if context.isMusicPlaying { score += 30 }
        case .weather:
            if (6..<10).contains(context.hour), context.weatherIsChanging {
                score += 20
            }
        case .battery:
            if let level = context.batteryLevel, level <= 0.30 { score += 10 }
        case .date, .stopwatch, .clock, .monthCalendar:
            break
        }
        return score
    }

    /// Index of the widget to display. Empty stacks return 0 so callers can
    /// render an empty-state card instead of crashing.
    static func bestIndex(
        in widgets: [WidgetKind],
        context: WidgetContext,
        after current: Int?
    ) -> Int {
        guard !widgets.isEmpty else { return 0 }

        let scores = widgets.map { score(of: $0, in: context) }
        guard let best = scores.max() else { return 0 }
        let leaders = scores.indices.filter { scores[$0] == best }

        if let current, widgets.indices.contains(current), leaders.contains(current) {
            return current
        }
        guard let current, widgets.indices.contains(current) else {
            return leaders[0]
        }
        // First leading card after the current one, wrapping around.
        let next = (1...widgets.count)
            .lazy
            .map { (current + $0) % widgets.count }
            .first { leaders.contains($0) }
        return next ?? leaders[0]
    }
}
