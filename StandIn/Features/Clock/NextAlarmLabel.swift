import SwiftUI

struct NextAlarmLabel: View {
    @Environment(\.theme) private var theme
    let alarm: StandInAlarm

    var body: some View {
        let time = alarm.date.formatted(.dateTime.hour().minute())
        Label(time, systemImage: "alarm")
            .font(Typography.widgetCaption)
            .foregroundStyle(theme.secondary)
            .accessibilityLabel("Next alarm, \(alarm.date.formatted(date: .abbreviated, time: .shortened))")
    }
}
