import SwiftUI

struct TimerCard: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme

    var body: some View {
        GeometryReader { geometry in
            let diameter = max(1, min(geometry.size.height - 56, geometry.size.width * 0.48))
            Group {
                if app.countdown.isRunning && app.power.showsSeconds {
                    TimelineView(.periodic(from: .now, by: WidgetCadence.countdown)) { content(at: $0.date, diameter: diameter) }
                } else if app.countdown.isRunning {
                    TimelineView(.everyMinute) { content(at: $0.date, diameter: diameter) }
                } else {
                    content(at: .now, diameter: diameter)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.horizontal, Metrics.outerMargin)
            .overlay(alignment: .topTrailing) {
                InstrumentButton("Hide", icon: "chevron.down", style: .plain) { app.timer.dismiss() }
                    .accessibilityLabel("Hide timer, keeps running")
            }
        }
    }

    private func content(at date: Date, diameter: CGFloat) -> some View {
        let paused = !app.countdown.isRunning
        let remaining = app.countdown.remaining(at: date)
        let time = DurationFormatting.countdown(remaining)
        let duration = DurationFormatting.countdown(app.countdown.duration)
        return HStack(spacing: Metrics.Spacing.large) {
            WidgetRing(progress: app.countdown.progress(at: date), value: time, paused: paused,
                       diameter: diameter, subtitle: paused ? "Paused" : "of \(duration)")
                .accessibilityLabel("Timer, \(time) remaining\(paused ? ", paused" : "")")

            Spacer(minLength: 0)
            VStack(alignment: .trailing, spacing: Metrics.Spacing.small) {
                Text("Timer").font(Typography.title).foregroundStyle(theme.ink)
                Text(paused ? "Resume to finish" : "Ends \(date.addingTimeInterval(remaining).formatted(.dateTime.hour().minute()))")
                    .font(Typography.widgetSecondary)
                    .foregroundStyle(theme.secondary)
                HStack(spacing: Metrics.Spacing.medium) {
                    InstrumentButton("Cancel", icon: "xmark", diameter: Metrics.timerControlSize) { app.timer.reset() }
                    InstrumentButton(paused ? "Resume" : "Pause", icon: paused ? "play.fill" : "pause.fill",
                                     style: .accent, diameter: Metrics.timerControlSize) { app.timer.toggle() }
                }
                .padding(.top, Metrics.Spacing.medium)
            }
        }
    }
}

#if DEBUG
#Preview("Timer takeover", traits: .landscapeLeft) {
    TimerCard()
        .environment(AppState.preview())
        .environment(\.theme, .normal(accent: .orange))
        .background(.black)
}
#endif
