import Foundation

/// Resolves Night mode and its next transitions from the same calendar boundaries.
struct NightResolver {
    var schedule: NightSchedule
    var calendar: Calendar
    var solarDay: SolarDayProvider

    func isActive(at date: Date) -> Bool {
        switch schedule.mode {
        case .off:
            return false
        case .always:
            return true
        case .fixed:
            return fixedIsActive(schedule, at: date)
        case .sunsetSunrise:
            if let day = solarInterval(on: date) {
                return date < day.start || date >= day.end
            }
            return fixedIsActive(Self.fallbackSchedule, at: date)
        }
    }

    func boundaries(after date: Date) -> [Date] {
        switch schedule.mode {
        case .off, .always:
            return []
        case .fixed:
            return fixedBoundaries(for: schedule, after: date)
        case .sunsetSunrise:
            guard let today = solarInterval(on: date) else {
                return fixedBoundaries(for: Self.fallbackSchedule, after: date)
            }
            var events = [today.start, today.end]
            if let tomorrow = calendar.date(byAdding: .day, value: 1, to: date),
               let next = solarInterval(on: tomorrow) {
                events += [next.start, next.end]
            } else if let midnight = calendar.dateInterval(of: .day, for: date)?.end {
                events.append(midnight)
            }
            return events.filter { $0 > date }.sorted()
        }
    }

    static let fallbackSchedule = NightSchedule(
        mode: .fixed,
        startMinutes: PowerLevels.fallbackNightStartMinutes,
        endMinutes: PowerLevels.fallbackNightEndMinutes
    )

    private func solarInterval(on date: Date) -> DateInterval? {
        guard let day = solarDay(date), let rise = day.sunrise, let set = day.sunset, rise < set else { return nil }
        return DateInterval(start: rise, end: set)
    }

    private func fixedIsActive(_ schedule: NightSchedule, at date: Date) -> Bool {
        guard schedule.startMinutes != schedule.endMinutes else { return false }
        let lastStart = [-1, 0].compactMap { fixedBoundary(minutes: schedule.startMinutes, dayOffset: $0, at: date) }
            .last { $0 <= date }
        let lastEnd = [-1, 0].compactMap { fixedBoundary(minutes: schedule.endMinutes, dayOffset: $0, at: date) }
            .last { $0 <= date }
        guard let lastStart, let lastEnd else { return false }
        return lastStart > lastEnd
    }

    private func fixedBoundaries(for schedule: NightSchedule, after date: Date) -> [Date] {
        guard schedule.startMinutes != schedule.endMinutes else { return [] }
        return [0, 1].flatMap { offset in
            [schedule.startMinutes, schedule.endMinutes].compactMap {
                fixedBoundary(minutes: $0, dayOffset: offset, at: date)
            }
        }.filter { $0 > date }.sorted()
    }

    private func fixedBoundary(minutes: Int, dayOffset: Int, at date: Date) -> Date? {
        guard let startOfDay = calendar.dateInterval(of: .day, for: date)?.start,
              let day = calendar.date(byAdding: .day, value: dayOffset, to: startOfDay) else { return nil }
        let time = DateComponents(hour: minutes / 60, minute: minutes % 60)
        guard let boundary = calendar.nextDate(
            after: day.addingTimeInterval(-1), matching: time, matchingPolicy: .nextTime, repeatedTimePolicy: .first
        ), calendar.isDate(boundary, inSameDayAs: day) else { return nil }
        return boundary
    }
}
