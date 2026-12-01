import SwiftUI

struct WorldFace: View {
    @Environment(\.theme) private var theme
    let config: FaceConfig
    let date: Date

    var body: some View {
        GeometryReader { geometry in
            let columnSize = geometry.size.width / CGFloat(max(1, config.cities.count))
            HStack(spacing: 0) {
                ForEach(Array(config.cities.enumerated()), id: \.element) { index, city in
                    if index > 0 {
                        Rectangle().fill(theme.cardBorder).frame(width: Metrics.hairline)
                            .accessibilityHidden(true)
                    }
                    column(city, digitSize: columnSize * 0.32)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, Metrics.Spacing.small)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(.horizontal, Metrics.clockFaceInset)
    }

    private func column(_ city: WorldCity, digitSize: CGFloat) -> some View {
        let offset = city.offset(at: date)
        let local = city.timeZone.identifier == TimeZone.current.identifier
        let daylight = city.isDaylight(at: date)
        return VStack(alignment: .leading, spacing: Metrics.Spacing.small) {
            Capsule().fill(local ? theme.accentFill : .clear)
                .frame(width: Metrics.Spacing.medium, height: Metrics.hairline * 3)
                .accessibilityHidden(true)
            Text(city.name)
                .font(Typography.widgetTitle)
                .lineLimit(2, reservesSpace: true)
                .minimumScaleFactor(Metrics.widgetTextScale)
            SoftClockReadout(parts: ClockText.parts(date, use24Hour: config.use24Hour, zone: city.timeZone),
                             size: digitSize, mutedColon: !local, centersTime: false)
            Label(local ? "Local" : offsetLabel(offset), systemImage: daylight ? "sun.max" : "moon")
                .accessibilityHint(daylight ? "Daytime" : "Night")
            Text(dayLabel(in: city.timeZone))
                .foregroundStyle(theme.secondary)
        }
        .font(Typography.widgetCaption)
        .foregroundStyle(theme.ink)
        .accessibilityElement(children: .combine)
    }

    private func dayLabel(in zone: TimeZone) -> String {
        let calendar = Calendar.current
        var cityCalendar = calendar
        cityCalendar.timeZone = zone
        let cityDay = cityCalendar.dateComponents([.year, .month, .day], from: date)
        let localDay = calendar.dateComponents([.year, .month, .day], from: date)
        if cityDay == localDay { return "Today" }
        if let localDate = calendar.date(from: localDay), let cityDate = calendar.date(from: cityDay) {
            return cityDate < localDate ? "Yesterday" : "Tomorrow"
        }
        return ClockText.day(date, zone: zone)
    }

    private func offsetLabel(_ offset: Double) -> String {
        let minutes = Int((abs(offset) * 60).rounded())
        let sign = offset < 0 ? "−" : "+"
        let hours = "\(sign)\(minutes / 60)h"
        return minutes.isMultiple(of: 60) ? hours : "\(hours) \(minutes % 60)m"
    }
}
