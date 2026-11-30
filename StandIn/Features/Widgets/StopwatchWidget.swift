import SwiftUI

struct StopwatchWidget: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme

    var body: some View {
        if app.widgetsAreVisible && app.stopwatch.isRunning && app.power.showsSeconds {
            TimelineView(.periodic(from: .now, by: WidgetCadence.stopwatch)) { context in
                controls(at: context.date)
            }
        } else if app.widgetsAreVisible && app.stopwatch.isRunning {
            TimelineView(.everyMinute) { context in controls(at: context.date) }
        } else {
            controls(at: .now)
        }
    }

    private func controls(at date: Date) -> some View {
        let stopwatch = app.stopwatch
        let time = DurationFormatting.stopwatch(stopwatch.elapsed(at: date))

        return VStack(spacing: Metrics.Spacing.small) {
            Text(time)
                .font(Typography.widgetPrimary.monospacedDigit())
                .lineLimit(1)
                .minimumScaleFactor(Metrics.widgetTextScale)
                .accessibilityLabel("Stopwatch, \(time)")
            if let lap = stopwatch.laps.last {
                Text("Lap \(stopwatch.laps.count) · \(DurationFormatting.stopwatch(lap))")
                    .font(Typography.widgetCaption)
                    .foregroundStyle(theme.secondary)
            }
            HStack(spacing: Metrics.Spacing.medium) {
                DisplayButton(stopwatch.isRunning ? "Lap" : "Start") { app.startOrLapStopwatch(at: .now) }
                if stopwatch.isRunning || stopwatch.accumulated > 0 {
                    DisplayButton(stopwatch.isRunning ? "Stop" : "Reset") { app.stopOrResetStopwatch(at: .now) }
                }
            }
            .font(Typography.widgetSecondary)
        }
        .accessibilityElement(children: .contain)
    }
}
