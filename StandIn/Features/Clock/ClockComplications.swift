import SwiftUI

struct ClockComplications: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme
    let config: FaceConfig
    let date: Date
    var layout: Layout = .row
    var showsFaceDate = true

    enum Layout { case row, analogDate, analogReadouts }

    private var items: [Complication] {
        Complication.allCases.filter { item in
            switch item {
            case .date: return layout != .analogReadouts && ((showsFaceDate && config.showDate) || config.complications.contains(.date))
            case .nextAlarm: return layout != .analogDate && config.displaysNextAlarm && app.alarms.next != nil
            case .weather: return layout != .analogDate && config.complications.contains(.weather) && !app.privateContentIsLocked
            }
        }
    }

    var body: some View {
        Group {
            if layout == .row {
                HStack(spacing: Metrics.Spacing.medium) {
                    ForEach(Array(items.enumerated()), id: \.element) { index, item in
                        if index > 0 {
                            Circle().fill(theme.railInactive)
                                .frame(width: Metrics.Spacing.tight, height: Metrics.Spacing.tight)
                                .accessibilityHidden(true)
                        }
                        readout(item)
                    }
                }
            } else {
                VStack(alignment: layout == .analogDate ? .leading : .trailing, spacing: Metrics.Spacing.small) {
                    ForEach(items, id: \.self) { readout($0) }
                }
            }
        }
        .font(Typography.dateLine)
        .foregroundStyle(theme.secondary)
        .lineLimit(1)
        .minimumScaleFactor(Metrics.widgetTextScale)
    }

    @ViewBuilder
    private func readout(_ item: Complication) -> some View {
        switch item {
        case .date:
            if layout == .analogDate {
                Text(date, format: .dateTime.weekday(.wide))
                    .font(Typography.widgetCaption)
                    .foregroundStyle(theme.accent)
                Text(date, format: .dateTime.month(.abbreviated).day())
                    .foregroundStyle(theme.ink)
            } else {
                Text(ClockText.day(date)).foregroundStyle(theme.ink)
            }
        case .nextAlarm:
            if let alarm = app.alarms.next {
                Label(alarm.date.formatted(.dateTime.hour().minute()), systemImage: "bell")
                    .accessibilityLabel("Next alarm, \(alarm.date.formatted(date: .abbreviated, time: .shortened))")
            }
        case .weather:
            if app.weather.status != .locationDenied, let snapshot = app.weather.snapshot {
                Label(WeatherSnapshot.degrees(snapshot.temperature), systemImage: snapshot.condition.symbolName(isDay: snapshot.isDay))
            } else {
                Button("Enable weather") { app.enableClockWeather() }
                    .frame(minHeight: Metrics.minTouchTarget)
            }
        }
    }
}
