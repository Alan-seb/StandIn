import SwiftUI

struct WeatherSparkline: View {
    let temperatures: [Double]

    var body: some View {
        let low = temperatures.min() ?? 0
        let range = max(1, (temperatures.max() ?? low) - low)
        HStack(alignment: .bottom, spacing: Metrics.widgetSparklineGap) {
            ForEach(temperatures.indices, id: \.self) { index in
                let fraction = (temperatures[index] - low) / range
                Capsule().frame(
                    width: Metrics.widgetSparklineBarWidth,
                    height: Metrics.widgetSparklineBarWidth
                        + fraction * (Metrics.widgetSparklineHeight - Metrics.widgetSparklineBarWidth)
                )
            }
        }
        .frame(height: Metrics.widgetSparklineHeight, alignment: .bottom)
        .accessibilityHidden(true)
    }
}
