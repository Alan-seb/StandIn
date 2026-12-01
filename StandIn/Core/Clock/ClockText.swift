import Foundation

enum ClockText {
    struct Parts {
        let hour: String
        let minute: String
        let second: String?
        let period: String?
    }

    static func uses24Hours(_ override: Bool?) -> Bool {
        override ?? [.zeroToTwentyThree, .oneToTwentyFour].contains(Locale.current.hourCycle)
    }

    static func parts(
        _ date: Date, use24Hour: Bool?, showsSeconds: Bool = false, zone: TimeZone = .current
    ) -> Parts {
        let is24Hour = uses24Hours(use24Hour)
        let hour = is24Hour
            ? Date.FormatStyle.Symbol.VerbatimHour.twoDigits(clock: .twentyFourHour, hourCycle: .zeroBased)
            : .defaultDigits(clock: .twelveHour, hourCycle: .oneBased)

        func field(_ pattern: Date.FormatString) -> String {
            date.formatted(Date.VerbatimFormatStyle(format: pattern, locale: .current, timeZone: zone, calendar: .current))
        }

        return Parts(
            hour: field("\(hour: hour)"), minute: field("\(minute: .twoDigits)"),
            second: showsSeconds ? field("\(second: .twoDigits)") : nil,
            period: is24Hour ? nil : field("\(dayPeriod: .standard(.abbreviated))")
        )
    }

    static func time(_ date: Date, config: FaceConfig, showsSeconds: Bool = false, zone: TimeZone = .current) -> String {
        var format = Date.FormatStyle.dateTime
            .hour(uses24Hours(config.use24Hour) ? .twoDigits(amPM: .omitted) : .defaultDigits(amPM: .abbreviated))
            .minute(.twoDigits)
        format.timeZone = zone
        if showsSeconds { format = format.second(.twoDigits) }
        return date.formatted(format)
    }

    static func day(_ date: Date, zone: TimeZone = .current) -> String {
        var format = Date.FormatStyle.dateTime.weekday(.abbreviated).day().month(.abbreviated)
        format.timeZone = zone
        return date.formatted(format)
    }
}
