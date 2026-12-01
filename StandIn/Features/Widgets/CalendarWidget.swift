import SwiftUI

struct CalendarWidget: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme
    let date: Date

    var body: some View {
        switch app.calendar.access {
        case .notDetermined:
            WidgetMessage(icon: "calendar", title: "Your next events", detail: "Allow calendar access to show your next two events.",
                          actionTitle: "Allow Calendar") {
                Task { await app.calendar.requestAccess() }
            }
        case .denied:
            WidgetMessage(icon: "calendar", title: "Calendar is off", detail: "Turn on calendar access for StandIn in Settings.",
                          actionTitle: "Open Settings", actionIcon: "gear") { app.openPermissionSettings() }
        case .granted:
            eventsCard(app.calendar.events.filter { $0.end > date })
        }
    }

    private func eventsCard(_ events: [CalendarEvent]) -> some View {
        VStack(alignment: .leading, spacing: Metrics.Spacing.small) {
            HStack {
                Text("Today").foregroundStyle(theme.accent)
                Spacer()
                Text(date, format: .dateTime.weekday(.abbreviated).day()).foregroundStyle(theme.secondary)
            }
            .font(Typography.widgetCaption)

            Spacer(minLength: 0)
            if let first = events.first, Calendar.current.isDate(first.start, inSameDayAs: date) || first.start < date {
                Text(first.timeText)
                    .font(Typography.cardReadout)
                    .lineLimit(1)
                    .minimumScaleFactor(Metrics.widgetTextScale)
                Text(first.title).font(Typography.widgetTitle).lineLimit(1)
                Text(eventDetail(first))
                    .font(Typography.widgetCaption)
                    .foregroundStyle(theme.secondary)
                    .lineLimit(1)
                Spacer(minLength: 0)
                if let second = events.dropFirst().first {
                    Rectangle().fill(theme.cardBorder).frame(height: Metrics.hairline)
                    HStack(spacing: Metrics.Spacing.small) {
                        Text(second.timeText).fontWeight(.semibold)
                        Text(second.title).foregroundStyle(theme.secondary).lineLimit(1)
                    }
                    .font(Typography.widgetCaption.monospacedDigit())
                }
            } else {
                Text("No more events today").font(Typography.widgetTitle)
                if let upcoming = events.first {
                    Text("\(ClockText.day(upcoming.start)) · \(upcoming.timeText) \(upcoming.title)")
                        .font(Typography.widgetCaption)
                        .foregroundStyle(theme.secondary)
                        .lineLimit(2)
                }
                Spacer(minLength: 0)
            }
        }
        .foregroundStyle(theme.ink)
        .accessibilityElement(children: .combine)
    }

    private func eventDetail(_ event: CalendarEvent) -> String {
        let relative = event.start <= date ? "In progress" : RelativeTime.until(event.start, from: date)
        return [relative, event.location].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " · ")
    }
}
