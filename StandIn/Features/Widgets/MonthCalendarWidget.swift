import SwiftUI

struct MonthCalendarWidget: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme
    let date: Date

    var body: some View {
        let calendar = Calendar.current
        if let month = calendar.dateInterval(of: .month, for: date),
           let dates = calendar.range(of: .day, in: .month, for: date) {
            let weekdays = calendar.veryShortStandaloneWeekdaySymbols
            let offset = (calendar.component(.weekday, from: month.start) - calendar.firstWeekday + 7) % 7
            let rows = (offset + dates.count + 6) / 7
            VStack(spacing: Metrics.Spacing.tight) {
                HStack {
                    Text(date, format: .dateTime.month(.wide)).foregroundStyle(theme.accent)
                    Spacer()
                    Text(date, format: .dateTime.year()).foregroundStyle(theme.secondary)
                }
                .font(Typography.widgetSecondary.weight(.semibold))
                .lineLimit(1)
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isHeader)

                HStack(spacing: 0) {
                    ForEach(0..<7) { index in
                        Text(weekdays[(calendar.firstWeekday - 1 + index) % 7])
                            .frame(maxWidth: .infinity)
                    }
                }
                .foregroundStyle(theme.secondary)
                .accessibilityHidden(true)

                VStack(spacing: 0) {
                    ForEach(0..<rows, id: \.self) { row in
                        HStack(spacing: 0) {
                            ForEach(0..<7) { column in
                                let index = row * 7 + column - offset
                                Group {
                                    if index >= 0 && index < dates.count,
                                       let day = calendar.date(byAdding: .day, value: index, to: month.start) {
                                        cell(day, calendar: calendar)
                                    } else {
                                        Color.clear.accessibilityHidden(true)
                                    }
                                }
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                            }
                        }
                    }
                }
                .frame(maxHeight: .infinity)

                if app.calendar.access != .granted {
                    InstrumentButton(app.calendar.access == .denied ? "Calendar Settings" : "Show event days", style: .plain) {
                        if app.calendar.access == .denied { app.openPermissionSettings() }
                        else { Task { await app.calendar.requestAccess() } }
                    }
                }
            }
            .font(Typography.batteryText.monospacedDigit())
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
        }
    }

    private func cell(_ day: Date, calendar: Calendar) -> some View {
        let today = calendar.isDate(day, inSameDayAs: date)
        let past = day < calendar.startOfDay(for: date)
        let hasEvent = app.calendar.access == .granted && app.calendar.eventDays.contains(day)
        return Text(day.formatted(.dateTime.day()))
            .fontWeight(today ? .bold : .medium)
            .foregroundStyle(today ? theme.background : (past ? theme.secondary : theme.ink))
            .frame(width: Metrics.Spacing.large, height: Metrics.Spacing.large)
            .background(today ? theme.accentFill : .clear, in: Circle())
            .frame(maxHeight: .infinity)
            .overlay(alignment: .bottom) {
                if hasEvent && !today {
                    Circle().fill(theme.accentFill)
                        .frame(width: Metrics.Spacing.tight, height: Metrics.Spacing.tight)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(day.formatted(.dateTime.weekday(.wide).month(.wide).day()))
            .accessibilityValue(today ? (hasEvent ? "Today, events" : "Today") : (hasEvent ? "Events" : ""))
    }
}
