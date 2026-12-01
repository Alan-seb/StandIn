import SwiftUI

struct DateWidget: View {
    @Environment(\.theme) private var theme
    let date: Date
    let side: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: Metrics.Spacing.small) {
            Text(date, format: .dateTime.weekday(.wide))
                .font(Typography.dateLine)
                .foregroundStyle(theme.accent)
            Spacer(minLength: 0)
            Text(date, format: .dateTime.day())
                .font(.system(size: side * 0.42, weight: .semibold, design: .rounded).monospacedDigit())
                .foregroundStyle(theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(Metrics.widgetTextScale)
            Text(date, format: .dateTime.month(.wide))
                .font(Typography.dateLine)
                .foregroundStyle(theme.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Date, \(date.formatted(.dateTime.weekday(.wide).month(.wide).day()))")
    }
}
