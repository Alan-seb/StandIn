import SwiftUI

struct MonthCalendarWidget: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme
    let date: Date

    var body: some View {
        let calendar = Calendar.current
        if let month = calendar.dateInterval(of: .month, for: date),
           let dates = calendar.range(of: .day, in: .month, for: date) {
            let weekdays = calendar.shortStandaloneWeekdaySymbols
            let offset = (calendar.component(.weekday, from: month.start) - calendar.firstWeekday + 7) % 7
            VStack(spacing: Metrics.Spacing.tight) {
                Text(date.formatted(.dateTime.month(.wide).year()))
                    .font(Typography.widgetCaption)
                    .lineLimit(1)
                    .accessibilityAddTraits(.isHeader)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 7), spacing: 0) {
                    ForEach(0..<7) { index in
                        Text(weekdays[(calendar.firstWeekday - 1 + index) % 7])
                            .lineLimit(1)
                            .minimumScaleFactor(Metrics.widgetTextScale)
                            .foregroundStyle(theme.secondary)
                            .accessibilityHidden(true)
                    }
                    ForEach(0..<(offset + dates.count), id: \.self) { index in
                        if index >= offset,
                           let day = calendar.date(byAdding: .day, value: index - offset, to: month.start) {
                            cell(day, calendar: calendar)
                        } else {
                            Color.clear.accessibilityHidden(true)
                        }
                    }
                }
                .font(Typography.batteryText.monospacedDigit())

                if app.calendar.access != .granted {
                    Button(app.calendar.access == .denied ? "Calendar Settings" : "Show event days") {
                        if app.calendar.access == .denied { app.openPermissionSettings() }
                        else { Task { await app.calendar.requestAccess() } }
                    }
                    .font(Typography.batteryText)
                    .frame(minHeight: Metrics.minTouchTarget)
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
        }
    }

    private func cell(_ day: Date, calendar: Calendar) -> some View {
        let today = calendar.isDate(day, inSameDayAs: date)
        let past = day < calendar.startOfDay(for: date)
        let hasEvent = app.calendar.access == .granted && app.calendar.eventDays.contains(day)
        return VStack(spacing: 0) {
            Text(day.formatted(.dateTime.day()))
                .fontWeight(today ? .bold : .regular)
                .foregroundStyle(today ? theme.background : (past ? theme.accent.opacity(0.55) : theme.accent))
                .frame(minWidth: Metrics.Spacing.large)
                .background(today ? theme.accent : .clear, in: Capsule())
            Circle()
                .fill(hasEvent ? theme.accent : Color.clear)
                .frame(width: Metrics.Spacing.tight, height: Metrics.Spacing.tight)
        }
        .padding(.vertical, 1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(day.formatted(.dateTime.weekday(.wide).month(.wide).day()))
        .accessibilityValue(today ? (hasEvent ? "Today, events" : "Today") : (hasEvent ? "Events" : ""))
    }
}
