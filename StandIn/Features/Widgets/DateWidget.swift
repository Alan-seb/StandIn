import SwiftUI

struct DateWidget: View {
    @Environment(\.theme) private var theme
    let date: Date

    var body: some View {
        VStack(spacing: Metrics.Spacing.tight) {
            Text(date, format: .dateTime.weekday(.abbreviated))
                .textCase(.uppercase)
                .font(Typography.widgetSecondary)
                .foregroundStyle(theme.secondary)
            Text(date, format: .dateTime.day())
                .font(Typography.widgetDisplay)
            Text(date, format: .dateTime.month(.abbreviated))
                .textCase(.uppercase)
                .font(Typography.widgetSecondary)
                .foregroundStyle(theme.secondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Date, \(date.formatted(.dateTime.weekday(.wide).month(.wide).day()))")
    }
}
