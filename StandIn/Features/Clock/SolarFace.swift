import SwiftUI

struct SolarFace: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme
    let config: FaceConfig
    let date: Date
    let size: CGSize

    var body: some View {
        let position = SolarPosition(at: date, solarDay: app.solarDay)
        VStack(spacing: Metrics.Spacing.small) {
            ZStack(alignment: .bottom) {
                let height = size.height * Metrics.solarArcHeightRatio
                let width = size.width * Metrics.solarArcWidthRatio
                Path { path in
                    path.move(to: CGPoint(x: 0, y: height))
                    path.addQuadCurve(to: CGPoint(x: width, y: height), control: CGPoint(x: width / 2, y: -height))
                }
                .stroke(theme.secondary, style: StrokeStyle(lineWidth: Metrics.hairline, dash: [Metrics.Spacing.tight]))
                if let position {
                    let progress = position.progress
                    Image(systemName: position.daylight ? "sun.max.fill" : "moon.fill")
                        .font(Typography.widgetTitle)
                        .position(x: width * progress, y: height * (1 - 4 * progress * (1 - progress)))
                        .accessibilityHidden(true)
                }
                Text(ClockText.time(date, config: config))
                    .font(Typography.widgetDisplay.monospacedDigit())
                    .lineLimit(1)
                    .minimumScaleFactor(Metrics.widgetTextScale)
            }
            .frame(width: size.width * Metrics.solarArcWidthRatio, height: size.height * Metrics.solarArcHeightRatio)
            Rectangle()
                .fill(theme.cardBorder)
                .frame(width: size.width * Metrics.solarArcWidthRatio, height: Metrics.hairline)

            if !app.hasLocation {
                Button("Enable location") { app.enableLocationFromFace() }
                    .font(Typography.widgetCaption)
                    .frame(minHeight: Metrics.minTouchTarget)
            } else if position == nil {
                Text("Sunrise and sunset unavailable")
                    .font(Typography.widgetCaption)
                    .foregroundStyle(theme.secondary)
            } else if let day = app.solarDay(date), let sunrise = day.sunrise, let sunset = day.sunset {
                HStack(spacing: Metrics.Spacing.medium) {
                    Label(ClockText.time(sunrise, config: config), systemImage: "sunrise")
                    Label(ClockText.time(sunset, config: config), systemImage: "sunset")
                }
                .font(Typography.widgetCaption)
                .foregroundStyle(theme.secondary)
            }
        }
        .foregroundStyle(theme.primary)
    }
}
