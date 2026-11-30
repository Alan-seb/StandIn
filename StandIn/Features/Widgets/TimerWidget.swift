import SwiftUI

struct TimerWidget: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme

    var body: some View {
        if app.widgetsAreVisible && app.countdown.isRunning && app.power.showsSeconds {
            TimelineView(.periodic(from: .now, by: WidgetCadence.countdown)) { context in
                controls(at: context.date)
            }
        } else if app.widgetsAreVisible && app.countdown.isRunning {
            TimelineView(.everyMinute) { context in controls(at: context.date) }
        } else {
            controls(at: .now)
        }
    }

    private func controls(at date: Date) -> some View {
        let timer = app.countdown
        let time = DurationFormatting.countdown(timer.remaining(at: date))
        let running = timer.isRunning && !timer.isFinished(at: date)

        return VStack(spacing: Metrics.Spacing.tight) {
            WidgetRing(progress: timer.progress(at: date), value: time)
                .accessibilityLabel("Timer, \(time)")
            HStack(spacing: Metrics.Spacing.small) {
                DisplayButton(running ? "Pause" : "Start") { app.timer.toggle() }
                if !running && timer.remaining(at: date) < timer.duration {
                    DisplayButton("Reset") { app.timer.reset() }
                        .foregroundStyle(theme.secondary)
                }
            }
            .font(Typography.widgetSecondary)
        }
        .accessibilityElement(children: .contain)
    }
}
