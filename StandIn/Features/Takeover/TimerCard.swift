import SwiftUI

struct TimerCard: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme

    var body: some View {
        VStack {
            HStack {
                Spacer()
                Button {
                    app.timer.dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .frame(width: Metrics.minTouchTarget, height: Metrics.minTouchTarget)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("Hide timer")
            }
            Spacer(minLength: 0)
            if app.countdown.isRunning && app.power.showsSeconds {
                TimelineView(.periodic(from: .now, by: WidgetCadence.countdown)) { context in
                    timerContent(at: context.date)
                }
            } else if app.countdown.isRunning {
                TimelineView(.everyMinute) { context in timerContent(at: context.date) }
            } else {
                timerContent(at: .now)
            }
            Spacer(minLength: 0)
        }
        .buttonStyle(.plain)
        .foregroundStyle(theme.accent)
        .padding(.horizontal, Metrics.outerMargin)
    }

    private func timerContent(at date: Date) -> some View {
        let time = DurationFormatting.countdown(app.countdown.remaining(at: date))
        return VStack(spacing: Metrics.Spacing.medium) {
            WidgetRing(progress: app.countdown.progress(at: date), value: time)
                .accessibilityLabel("Timer, \(time)")
            HStack(spacing: Metrics.Spacing.large) {
                DisplayButton(app.countdown.isRunning ? "Pause" : "Resume") { app.timer.toggle() }
                DisplayButton("Cancel") { app.timer.reset() }
                    .foregroundStyle(theme.secondary)
            }
            .font(Typography.dateLine)
        }
    }
}

#if DEBUG
#Preview("Timer takeover") {
    TimerCard()
        .environment(AppState.preview())
}
#endif
