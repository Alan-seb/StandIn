import SwiftUI

struct AlarmCard: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme

    let alarm: StandInAlarm

    var body: some View {
        GeometryReader { geometry in
            let diameter = min(Metrics.stopButtonSize, max(88, geometry.size.height - 150))
            HStack(spacing: Metrics.Spacing.large) {
                VStack(alignment: .leading, spacing: Metrics.Spacing.small) {
                    Label("Alarm", systemImage: "bell")
                        .font(Typography.widgetSecondary.bold())
                        .foregroundStyle(theme.accent)
                    SoftClockReadout(parts: ClockText.parts(alarm.date, use24Hour: nil),
                                     size: Metrics.clockDigitSize(forHeight: geometry.size.height) * 0.82,
                                     centersTime: false)
                    Text(alarm.title)
                        .font(Typography.title)
                        .foregroundStyle(theme.ink)
                        .lineLimit(2)
                        .accessibilityAddTraits(.isHeader)
                    InstrumentButton("Snooze \(app.settings.snoozeMinutes) min", icon: "moon.zzz") {
                        Task { await app.alarms.snooze(alarm) }
                    }
                    .padding(.top, Metrics.Spacing.small)

                    if let error = app.alarms.error {
                        Text(error).font(Typography.footnote).foregroundStyle(theme.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Button {
                    app.alarms.stop(alarm)
                } label: {
                    Text("Stop")
                        .font(Typography.title.bold())
                        .foregroundStyle(theme.background)
                        .frame(width: diameter, height: diameter)
                        .background(theme.accentFill, in: Circle())
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Stop alarm")
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.horizontal, Metrics.outerMargin)
        }
    }
}

#if DEBUG
#Preview("Alarm takeover", traits: .landscapeLeft) {
    let alarm = StandInAlarm(date: .now, title: "Wake up", delivery: .notification)
    AlarmCard(alarm: alarm)
        .environment(AppState.preview(settings: AppSettings(alarms: [alarm])))
        .environment(\.theme, .normal(accent: .orange))
        .background(.black)
}
#endif
