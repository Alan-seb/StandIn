import Foundation

struct ClockHands: Equatable {
    let hour: Double
    let minute: Double
    let second: Double

    init(date: Date, calendar: Calendar = .current, includesSeconds: Bool) {
        let parts = calendar.dateComponents([.hour, .minute, .second], from: date)
        let seconds = Double(parts.second ?? 0)
        let minutes = Double(parts.minute ?? 0)
        let hours = Double((parts.hour ?? 0) % 12)
        hour = (hours + minutes / 60) / 12
        minute = (minutes + (includesSeconds ? seconds / 60 : 0)) / 60
        second = seconds / 60
    }
}

struct SolarPosition {
    let progress: Double
    let daylight: Bool

    init?(at date: Date, calendar: Calendar = .current, solarDay: (Date) -> SolarDay?) {
        guard let today = solarDay(date), let rise = today.sunrise, let set = today.sunset,
              rise < set else { return nil }

        let interval: (Date, Date)
        if date < rise {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: date),
                  let previousSet = solarDay(yesterday)?.sunset else { return nil }
            interval = (previousSet, rise)
            daylight = false
        } else if date >= set {
            guard let tomorrow = calendar.date(byAdding: .day, value: 1, to: date),
                  let nextRise = solarDay(tomorrow)?.sunrise else { return nil }
            interval = (set, nextRise)
            daylight = false
        } else {
            interval = (rise, set)
            daylight = true
        }

        let duration = interval.1.timeIntervalSince(interval.0)
        guard duration > 0 else { return nil }
        progress = min(1, max(0, date.timeIntervalSince(interval.0) / duration))
    }
}

enum FloatDrift {
    static func offset(at date: Date, horizontal: CGFloat, vertical: CGFloat, speed: Double) -> CGSize {
        let elapsed = date.timeIntervalSinceReferenceDate
        return CGSize(
            width: bounce(elapsed * speed, limit: horizontal),
            height: bounce(elapsed * speed * 0.68, limit: vertical)
        )
    }

    private static func bounce(_ distance: Double, limit: CGFloat) -> CGFloat {
        guard limit > 0 else { return 0 }
        let cycle = Double(4 * limit)
        let phase = (distance.truncatingRemainder(dividingBy: cycle) + cycle).truncatingRemainder(dividingBy: cycle)
        return limit - abs(CGFloat(phase) - 2 * limit)
    }
}
