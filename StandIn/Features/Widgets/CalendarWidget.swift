import SwiftUI

struct CalendarWidget: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme
    let date: Date

    var body: some View {
        switch app.calendar.access {
        case .notDetermined:
            WidgetMessage(
                icon: WidgetKind.calendar.systemImage, title: "Calendar",
                detail: "Show your next events.", actionTitle: "Allow calendar access"
            ) {
                Task { await app.calendar.requestAccess() }
            }
        case .denied:
            WidgetMessage(
                icon: WidgetKind.calendar.systemImage, title: "Calendar access off",
                detail: "Allow calendar access in Settings.", actionTitle: "Settings", actionIcon: "gear"
            ) { app.openPermissionSettings() }
        case .granted:
            let events = app.calendar.events.filter { $0.end > date }
            if events.isEmpty {
                WidgetMessage(icon: WidgetKind.calendar.systemImage, title: "Calendar", detail: "No upcoming events")
            } else {
                VStack(alignment: .leading, spacing: Metrics.Spacing.medium) {
                    ForEach(events) { event in
                        VStack(alignment: .leading, spacing: Metrics.Spacing.tight) {
                            Text(event.title)
                                .font(Typography.widgetTitle)
                                .lineLimit(1)
                            Text(eventSummary(event))
                                .font(Typography.widgetCaption)
                                .foregroundStyle(theme.secondary)
                                .lineLimit(1)
                        }
                    }
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Calendar, " + events.map { "\($0.title), \(eventSummary($0))" }.joined(separator: ", "))
            }
        }
    }

    private func eventSummary(_ event: CalendarEvent) -> String {
        let relative = event.start <= date ? "In progress" : RelativeTime.until(event.start, from: date)
        return "\(event.timeText) · \(relative)"
    }
}
