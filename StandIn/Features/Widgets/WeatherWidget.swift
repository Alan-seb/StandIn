import SwiftUI

struct WeatherWidget: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme
    @State private var showsHourly = true

    let date: Date

    var body: some View {
        if app.weather.status == .locationDenied {
            WidgetMessage(
                icon: WidgetKind.weather.systemImage, title: "Enable location",
                detail: "Allow location access for local weather.", actionTitle: "Settings", actionIcon: "gear"
            ) { app.openPermissionSettings() }
        } else if let reading = app.weather.snapshot {
            Button {
                showsHourly.toggle()
            } label: {
                forecast(reading)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(summary(reading))
            .accessibilityHint(showsHourly ? "Shows today's forecast" : "Shows the hourly forecast")
        } else if app.weather.status == .loading {
            WidgetMessage(icon: WidgetKind.weather.systemImage, title: "Weather", detail: "Loading local forecast…")
        } else if app.weather.status == .failed {
            WidgetMessage(icon: WidgetKind.weather.systemImage, title: "Weather", detail: "Forecast unavailable")
        } else {
            WidgetMessage(
                icon: WidgetKind.weather.systemImage, title: "Weather",
                detail: "Use your approximate location for local weather.", actionTitle: "Enable location"
            ) { app.weather.requestLocation() }
        }
    }

    private func forecast(_ reading: WeatherSnapshot) -> some View {
        VStack(spacing: Metrics.Spacing.small) {
            HStack(spacing: Metrics.Spacing.small) {
                Image(systemName: reading.condition.symbolName(isDay: reading.isDay))
                    .symbolRenderingMode(.monochrome)
                    .font(Typography.widgetIcon)
                Text(WeatherSnapshot.degrees(reading.temperature))
                    .font(Typography.widgetPrimary)
            }

            if showsHourly && !reading.hourly.isEmpty {
                WeatherSparkline(temperatures: reading.hourly)
            } else {
                Text(reading.condition.label)
                    .font(Typography.widgetSecondary)
            }

            Text(forecastDetail(reading))
                .font(Typography.widgetCaption)
                .foregroundStyle(theme.secondary)
                .lineLimit(2)
        }
    }

    private func forecastDetail(_ reading: WeatherSnapshot) -> String {
        let range = "H \(WeatherSnapshot.degrees(reading.high)) · L \(WeatherSnapshot.degrees(reading.low))"
        if reading.isStale(at: date) {
            let status = app.weather.isOffline ? "Offline · " : ""
            return "\(range)\n\(status)\(RelativeTime.updated(reading.fetchedAt, from: date))"
        }
        return app.weather.isOffline ? "\(range)\nOffline" : range
    }

    private func summary(_ reading: WeatherSnapshot) -> String {
        let unit = reading.unitSymbol == "°F" ? "Fahrenheit" : "Celsius"
        let range = "high \(WeatherSnapshot.degrees(reading.high)), low \(WeatherSnapshot.degrees(reading.low))"
        var status: [String] = []
        if app.weather.isOffline { status.append("offline") }
        if reading.isStale(at: date) { status.append(RelativeTime.updated(reading.fetchedAt, from: date)) }
        let hourly = reading.hourly.map(WeatherSnapshot.degrees).joined(separator: ", ")
        if showsHourly && !hourly.isEmpty { status.append("hourly temperatures \(hourly)") }
        return (["Weather, \(WeatherSnapshot.degrees(reading.temperature)) \(unit), \(reading.condition.label), \(range)"] + status)
            .joined(separator: ", ")
    }
}
