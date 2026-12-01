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
            .accessibilityHint(showsHourly ? "Shows the daily forecast" : "Shows the hourly forecast")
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
        let status = cacheStatus(reading)
        let hours = Array(reading.hourly.prefix(4))
        let offsets = reading.hourOffsets ?? Array(1...6)
        return VStack(alignment: .leading, spacing: Metrics.Spacing.small) {
            HStack {
                Text("Local weather")
                Spacer()
                if let status {
                    Text(status)
                        .lineLimit(1)
                        .minimumScaleFactor(Metrics.widgetTextScale)
                } else {
                    Image(systemName: reading.condition.symbolName(isDay: reading.isDay))
                        .font(Typography.widgetTitle)
                        .foregroundStyle(theme.ink)
                }
            }
            .font(Typography.widgetCaption)
            .foregroundStyle(theme.secondary)

            HStack(alignment: .center, spacing: Metrics.Spacing.small) {
                Text(WeatherSnapshot.degrees(reading.temperature))
                    .font(Typography.cardReadout)
                VStack(alignment: .leading, spacing: Metrics.Spacing.tight) {
                    Text(reading.condition.label).fontWeight(.semibold)
                    Text("H \(WeatherSnapshot.degrees(reading.high)) · L \(WeatherSnapshot.degrees(reading.low))")
                        .foregroundStyle(theme.secondary)
                }
                .font(Typography.widgetCaption.monospacedDigit())
                .lineLimit(1)
                .minimumScaleFactor(Metrics.widgetTextScale)
            }
            .foregroundStyle(theme.ink)

            Spacer(minLength: 0)
            if showsHourly && !hours.isEmpty {
                WeatherSparkline(
                    temperatures: [reading.temperature] + hours,
                    labels: ["Now"] + offsets.prefix(hours.count).map { "+\($0)h" }
                )
            } else if let days = reading.daily, !days.isEmpty {
                WeatherDailyRows(forecast: days, date: date)
            } else {
                Text("Daily forecast unavailable")
                    .font(Typography.widgetCaption)
                    .foregroundStyle(theme.secondary)
            }
        }
    }

    private func cacheStatus(_ reading: WeatherSnapshot) -> String? {
        if reading.isStale(at: date) {
            let age = RelativeTime.updated(reading.fetchedAt, from: date)
            return app.weather.isOffline ? "Offline · " + age : age
        }
        return app.weather.isOffline ? "Offline" : nil
    }

    private func summary(_ reading: WeatherSnapshot) -> String {
        let unit = reading.unitSymbol == "°F" ? "Fahrenheit" : "Celsius"
        let range = "high \(WeatherSnapshot.degrees(reading.high)), low \(WeatherSnapshot.degrees(reading.low))"
        var status: [String] = []
        if app.weather.isOffline { status.append("offline") }
        if reading.isStale(at: date) { status.append(RelativeTime.updated(reading.fetchedAt, from: date)) }
        let hourly = reading.hourly.map(WeatherSnapshot.degrees).joined(separator: ", ")
        if showsHourly && !hourly.isEmpty { status.append("hourly temperatures \(hourly)") }
        if !showsHourly {
            for day in reading.daily ?? [] {
                status.append("\(day.weekday), high \(WeatherSnapshot.degrees(day.high)), low \(WeatherSnapshot.degrees(day.low))")
            }
        }
        return (["Weather, \(WeatherSnapshot.degrees(reading.temperature)) \(unit), \(reading.condition.label), \(range)"] + status)
            .joined(separator: ", ")
    }
}
