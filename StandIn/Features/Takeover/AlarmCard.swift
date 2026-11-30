import SwiftUI

struct AlarmCard: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let alarm: StandInAlarm

    var body: some View {
        VStack(spacing: Metrics.Spacing.medium) {
            if theme.isNight && !reduceMotion && !app.power.isLowPowerMode {
                heading.phaseAnimator([false, true]) { content, dimmed in
                    content.opacity(dimmed ? Theme.Opacity.alarmPulseDim : 1)
                } animation: { _ in
                    .easeInOut(duration: Motion.alarmPulseHalfPeriod)
                }
            } else {
                heading
            }

            HStack(spacing: Metrics.Spacing.large) {
                DisplayButton("Snooze \(app.settings.snoozeMinutes) min") {
                    Task { await app.alarms.snooze(alarm) }
                }

                Button {
                    app.alarms.stop(alarm)
                } label: {
                    Text("Stop")
                        .foregroundStyle(theme.background)
                        .frame(minWidth: Metrics.stopButtonSize, minHeight: Metrics.stopButtonSize)
                        .padding(.horizontal, Metrics.Spacing.large)
                        .background(theme.accent, in: Capsule())
                }
            }
            .buttonStyle(.plain)
            .font(Typography.dateLine)
            .foregroundStyle(theme.accent)

            if let error = app.alarms.error {
                Text(error).font(Typography.footnote).foregroundStyle(theme.secondary)
            }
        }
    }

    private var heading: some View {
        VStack(spacing: Metrics.Spacing.tight) {
            Text(alarm.date, format: .dateTime.hour().minute())
                .font(Typography.widgetDisplay)
                .monospacedDigit()
            Text(alarm.title)
                .font(Typography.dateLine)
                .foregroundStyle(theme.secondary)
                .lineLimit(1)
        }
        .foregroundStyle(theme.primary)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

#if DEBUG
#Preview("Alarm takeover") {
    let alarm = StandInAlarm(date: .now, title: "Wake up", delivery: .notification)
    AlarmCard(alarm: alarm)
        .environment(AppState.preview(settings: AppSettings(alarms: [alarm])))
}
#endif
