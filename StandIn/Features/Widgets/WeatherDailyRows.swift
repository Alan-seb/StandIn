import SwiftUI

struct WeatherDailyRows: View {
    @Environment(\.theme) private var theme
    let forecast: [WeatherSnapshot.ForecastDay]
    let date: Date

    private var today: String {
        let dateParts = Calendar(identifier: .gregorian).dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", dateParts.year ?? 0, dateParts.month ?? 0, dateParts.day ?? 0)
    }

    var body: some View {
        let minimum = forecast.map(\.low).min() ?? 0
        let maximum = forecast.map(\.high).max() ?? minimum
        let range = max(1, maximum - minimum)

        VStack(spacing: Metrics.Spacing.tight) {
            ForEach(forecast, id: \.localDate) { day in
                HStack(spacing: Metrics.Spacing.small) {
                    Text(day.localDate == today ? "Today" : day.weekday)
                        .fontWeight(.semibold)
                        .frame(minWidth: Metrics.Spacing.extraLarge, alignment: .leading)
                    if let code = day.weatherCode {
                        Image(systemName: WeatherCondition(code: code).symbolName(isDay: true))
                            .accessibilityHidden(true)
                    }
                    Text(WeatherSnapshot.degrees(day.low)).foregroundStyle(theme.secondary)
                    GeometryReader { bar in
                        Capsule().fill(theme.unlitTick)
                            .overlay(alignment: .leading) {
                                let leading = min(1, max(0, (day.low - minimum) / range))
                                let width = min(1 - leading, max(0, (day.high - day.low) / range))
                                Capsule().fill(theme.accentFill)
                                    .frame(width: bar.size.width * width)
                                    .offset(x: bar.size.width * leading)
                            }
                    }
                    .frame(height: Metrics.Spacing.tight)
                    .accessibilityHidden(true)
                    Text(WeatherSnapshot.degrees(day.high)).fontWeight(.semibold)
                }
                .lineLimit(1)
                .minimumScaleFactor(Metrics.widgetTextScale)
                .accessibilityElement(children: .combine)
            }
        }
        .font(Typography.widgetCaption.monospacedDigit())
        .foregroundStyle(theme.ink)
    }
}
