import SwiftUI

struct ClockWidget: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme
    let date: Date

    var body: some View {
        if app.widgetsAreVisible && app.power.showsSeconds {
            TimelineView(.periodic(from: .now, by: 1)) { readout(at: $0.date, seconds: true) }
        } else {
            readout(at: date, seconds: false)
        }
    }

    private func readout(at date: Date, seconds: Bool) -> some View {
        let hour = Date.FormatStyle.Symbol.VerbatimHour.defaultDigits(clock: .twelveHour, hourCycle: .oneBased)
        let format: Date.FormatString = seconds ? "\(hour: hour):\(minute: .twoDigits):\(second: .twoDigits)"
                                                : "\(hour: hour):\(minute: .twoDigits)"
        let time = Date.VerbatimFormatStyle(format: format, locale: .current, timeZone: .current, calendar: .current)
        let period = Date.VerbatimFormatStyle(
            format: "\(dayPeriod: .standard(.abbreviated))", locale: .current, timeZone: .current, calendar: .current
        )
        return VStack(spacing: Metrics.Spacing.small) {
            HStack(alignment: .firstTextBaseline, spacing: Metrics.Spacing.tight) {
                Text(date.formatted(time))
                    .font(Typography.widgetPrimary.monospacedDigit())
                    .lineLimit(1)
                    .minimumScaleFactor(Metrics.widgetTextScale)
                Text(date.formatted(period))
                    .font(Typography.widgetCaption)
            }
            Text(ClockText.day(date))
                .font(Typography.widgetSecondary)
            if let alarm = app.alarms.next {
                NextAlarmLabel(alarm: alarm)
            } else {
                Text("No upcoming alarm")
                    .font(Typography.widgetCaption)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
