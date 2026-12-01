import SwiftUI

struct ClockWidget: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme
    let date: Date
    let side: CGFloat

    var body: some View {
        if app.widgetsAreVisible && app.power.showsSeconds {
            TimelineView(.periodic(from: .now, by: 1)) { readout(at: $0.date, seconds: true) }
        } else {
            readout(at: date, seconds: false)
        }
    }

    private func readout(at date: Date, seconds: Bool) -> some View {
        let zone = TimeZone.current
        let city = WorldCity.allCases.first { $0.timeZone.identifier == zone.identifier }?.name

        return VStack(spacing: Metrics.Spacing.small) {
            HStack {
                Text("Local").foregroundStyle(theme.accent)
                Spacer()
                Text(city ?? zone.abbreviation(for: date) ?? "")
                    .foregroundStyle(theme.secondary)
                    .lineLimit(1)
            }
            .font(Typography.widgetCaption)

            Spacer(minLength: 0)
            SoftClockReadout(parts: ClockText.parts(date, use24Hour: false, showsSeconds: seconds), size: side * 0.29,
                             centersTime: false)
            Spacer(minLength: 0)

            HStack(spacing: Metrics.Spacing.tight) {
                Text(ClockText.day(date)).foregroundStyle(theme.ink)
                Spacer(minLength: 0)
                if let alarm = app.alarms.next {
                    NextAlarmLabel(alarm: alarm)
                } else {
                    Text("No alarm").foregroundStyle(theme.secondary)
                }
            }
            .font(Typography.widgetCaption)
            .lineLimit(1)
            .minimumScaleFactor(Metrics.widgetTextScale)
        }
        .accessibilityElement(children: .combine)
    }
}
