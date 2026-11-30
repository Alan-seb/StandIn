import Foundation

enum ClockText {
    static func time(_ date: Date, config: FaceConfig, showsSeconds: Bool = false, zone: TimeZone = .current) -> String {
        let use24Hour = config.use24Hour ?? [.zeroToTwentyThree, .oneToTwentyFour].contains(Locale.current.hourCycle)
        var format = Date.FormatStyle.dateTime
            .hour(use24Hour ? .twoDigits(amPM: .omitted) : .defaultDigits(amPM: .abbreviated))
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
