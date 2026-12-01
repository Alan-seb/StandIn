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

        let elapsed = stopwatch.elapsed(at: date)
        let last = stopwatch.laps.last ?? 0
        let previous = stopwatch.laps.dropLast().last ?? 0

        return VStack(alignment: .leading, spacing: Metrics.Spacing.small) {
            Text("Stopwatch")
                .font(Typography.widgetCaption)
                .foregroundStyle(theme.secondary)

            let fields = time.split(separator: ".", maxSplits: 1)
            if fields.count == 2 {
                Text("\(Text(fields[0]).foregroundColor(theme.ink))\(Text("." + fields[1]).foregroundColor(theme.accent))")
                    .font(Typography.cardReadout)
                    .lineLimit(1)
                    .minimumScaleFactor(Metrics.widgetTextScale)
                    .accessibilityLabel("Stopwatch, \(time)")
            }
            if !stopwatch.laps.isEmpty {
                if stopwatch.isRunning {
                    lap(stopwatch.laps.count + 1, time: elapsed - last)
                }
                lap(stopwatch.laps.count, time: last - previous)
                    .foregroundStyle(theme.secondary)
            }
            Spacer(minLength: 0)

            HStack(spacing: Metrics.Spacing.small) {
                InstrumentButton(stopwatch.isRunning ? "Lap" : "Reset") {
                    if stopwatch.isRunning { app.startOrLapStopwatch(at: .now) }
                    else { app.stopOrResetStopwatch(at: .now) }
                }
                .disabled(!stopwatch.isRunning && stopwatch.accumulated == 0)
                Spacer(minLength: 0)
                InstrumentButton(stopwatch.isRunning ? "Stop" : "Start", style: .accent) {
                    if stopwatch.isRunning { app.stopOrResetStopwatch(at: .now) }
                    else { app.startOrLapStopwatch(at: .now) }
                }
            }
        }
        .accessibilityElement(children: .contain)
    }

    private func lap(_ index: Int, time: TimeInterval) -> some View {
        HStack {
            Text("Lap \(index)")
            Spacer()
            Text(DurationFormatting.stopwatch(time)).monospacedDigit()
        }
        .font(Typography.widgetCaption)
    }
}
