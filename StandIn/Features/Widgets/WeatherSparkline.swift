import SwiftUI

struct WeatherSparkline: View {
    @Environment(\.theme) private var theme
    let temperatures: [Double]
    let labels: [String]

    var body: some View {
        VStack(spacing: Metrics.Spacing.tight) {
            Canvas { context, size in
                guard let low = temperatures.min(), let high = temperatures.max() else { return }
                let range = max(1, high - low)
                let step = size.width / CGFloat(temperatures.count)
                let diameter = Metrics.Spacing.small
                let points = temperatures.enumerated().map { index, value in
                    CGPoint(x: (CGFloat(index) + 0.5) * step,
                            y: diameter + (1 - (value - low) / range) * max(0, size.height - 2 * diameter))
                }
                var path = Path()
                path.addLines(points)
                context.stroke(path, with: .color(theme.accentFill), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                for (index, point) in points.enumerated() {
                    let dot = Path(ellipseIn: CGRect(x: point.x - diameter / 2, y: point.y - diameter / 2,
                                                    width: diameter, height: diameter))
                    context.fill(dot, with: .color(index == 0 ? theme.accentFill : theme.background))
                    context.stroke(dot, with: .color(theme.accentFill), lineWidth: 2)
                }
            }
            .frame(height: Metrics.widgetSparklineHeight)

            HStack(spacing: 0) {
                ForEach(temperatures.indices, id: \.self) { index in
                    VStack(spacing: Metrics.Spacing.tight) {
                        Text(WeatherSnapshot.degrees(temperatures[index])).foregroundStyle(theme.ink)
                        if labels.indices.contains(index) {
                            Text(labels[index]).foregroundStyle(theme.secondary)
                        }
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(Metrics.widgetTextScale)
                    .frame(maxWidth: .infinity)
                }
            }
            .font(Typography.batteryText.monospacedDigit())
        }
        .accessibilityHidden(true)
    }
}
