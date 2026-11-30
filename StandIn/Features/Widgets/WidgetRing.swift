import SwiftUI

struct WidgetRing: View {
    @Environment(\.theme) private var theme
    let progress: Double
    let value: String

    var body: some View {
        ZStack {
            Circle().strokeBorder(theme.cardBorder, lineWidth: Metrics.widgetRingLineWidth)
            Circle()
                .inset(by: Metrics.widgetRingLineWidth / 2)
                .trim(from: 0, to: progress)
                .stroke(style: StrokeStyle(lineWidth: Metrics.widgetRingLineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text(value)
                .font(Typography.widgetDial)
        }
        .frame(width: Metrics.widgetRingDiameter, height: Metrics.widgetRingDiameter)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(value)
    }
}
