import SwiftUI

struct WidgetRing: View {
    @Environment(\.theme) private var theme
    let progress: Double
    let value: String
    var paused = false
    var diameter: CGFloat = Metrics.widgetRingDiameter
    var subtitle: String? = nil

    var body: some View {
        ZStack {
            DialTicks(progress: progress, paused: paused)
            VStack(spacing: Metrics.Spacing.small) {
                Text(value)
                    .font(.system(size: diameter * 0.25, weight: .semibold, design: .rounded).monospacedDigit())
                    .lineLimit(1)
                    .minimumScaleFactor(Metrics.widgetTextScale)
                    .foregroundStyle(paused ? theme.secondary : theme.ink)
                if let subtitle {
                    Text(subtitle)
                        .font(Typography.widgetSecondary)
                        .foregroundStyle(paused ? theme.accent : theme.secondary)
                }
            }
            .padding(.horizontal, Metrics.Spacing.medium)
        }
        .frame(width: diameter, height: diameter)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(subtitle.map { "\(value), \($0)" } ?? value)
    }
}
