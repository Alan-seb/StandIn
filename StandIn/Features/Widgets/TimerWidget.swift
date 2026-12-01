import SwiftUI

struct TimerWidget: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme

    let side: CGFloat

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

        let paused = !running && timer.remaining(at: date) < timer.duration && !timer.isFinished(at: date)

        return ZStack {
            WidgetRing(progress: timer.progress(at: date), value: time, paused: paused,
                       diameter: max(1, side - Metrics.widgetTimerInset))
                .accessibilityLabel("Timer, \(time)")
            VStack {
                HStack {
                    Text("Timer")
                    Spacer()
                    if running {
                        Text("Ends \(date.addingTimeInterval(timer.remaining(at: date)).formatted(.dateTime.hour().minute()))")
                    } else {
                        Text(paused ? "Paused" : timer.isFinished(at: date) ? "Finished" : "5 min")
                    }
                }
                .font(Typography.widgetCaption)
                .foregroundStyle(theme.secondary)

                Spacer(minLength: 0)
                HStack {
                    if !running && timer.remaining(at: date) < timer.duration {
                        InstrumentButton("Reset", icon: "arrow.counterclockwise", diameter: Metrics.minTouchTarget, iconOnly: true) {
                            app.timer.reset()
                        }
                    }
                    Spacer()
                    InstrumentButton(running ? "Pause" : (paused ? "Resume" : "Start"),
                                     icon: running ? "pause.fill" : "play.fill", style: .accent,
                                     diameter: Metrics.minTouchTarget, iconOnly: true) { app.timer.toggle() }
                }
            }
        }
        .accessibilityElement(children: .contain)
    }
}
