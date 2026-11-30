import SwiftUI

struct ClockComplications: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme
    let config: FaceConfig
    let date: Date

    var body: some View {
        HStack(spacing: Metrics.Spacing.medium) {
            ForEach(Complication.allCases.filter { config.complications.contains($0) }) { item in
                switch item {
                case .date:
                    Label(ClockText.day(date), systemImage: "calendar")
                case .nextAlarm:
                    if let alarm = app.alarms.next { NextAlarmLabel(alarm: alarm) }
                case .weather:
                    if app.privateContentIsLocked {
                        EmptyView()
                    } else if app.weather.status != .locationDenied, let snapshot = app.weather.snapshot {
                        Label(WeatherSnapshot.degrees(snapshot.temperature), systemImage: snapshot.condition.symbolName(isDay: snapshot.isDay))
                    } else {
                        Button("Enable weather") { app.enableClockWeather() }
                            .frame(minHeight: Metrics.minTouchTarget)
                    }
                }
            }
        }
        .font(Typography.widgetCaption)
        .foregroundStyle(theme.secondary)
    }
}
