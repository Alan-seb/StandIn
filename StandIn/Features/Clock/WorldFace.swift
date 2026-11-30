import SwiftUI

struct WorldFace: View {
    @Environment(\.theme) private var theme
    let config: FaceConfig
    let date: Date

    var body: some View {
        HStack(spacing: Metrics.Spacing.medium) {
            ForEach(config.cities) { city in
                let daylight = city.isDaylight(at: date)
                let offset = city.offset(at: date)
                VStack(spacing: Metrics.Spacing.small) {
                    Text(city.name)
                        .font(Typography.widgetTitle)
                        .lineLimit(1)
                        .minimumScaleFactor(Metrics.widgetTextScale)
                    Text(ClockText.time(date, config: config, zone: city.timeZone))
                        .font(Typography.widgetDial)
                        .lineLimit(1)
                        .minimumScaleFactor(Metrics.widgetTextScale)
                    Label(ClockText.day(date, zone: city.timeZone), systemImage: daylight ? "sun.max" : "moon")
                        .font(Typography.widgetCaption)
                        .foregroundStyle(theme.secondary)
                        .accessibilityLabel(ClockText.day(date, zone: city.timeZone) + (daylight ? ", daylight" : ", night"))
                    let difference = offset.formatted(.number.sign(strategy: .always()).precision(.fractionLength(0...2)))
                    Text("\(difference) h")
                        .font(Typography.widgetCaption)
                        .foregroundStyle(theme.secondary)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .combine)
            }
        }
        .foregroundStyle(theme.primary)
        .padding(.horizontal, Metrics.clockFaceInset)
    }
}
