import SwiftUI

struct FloatFace: View {
    @Environment(\.theme) private var theme

    let config: FaceConfig
    let date: Date
    let size: CGSize
    let drifting: Bool

    var body: some View {
        let offset = drifting ? FloatDrift.offset(
            at: date,
            horizontal: size.width * Metrics.floatHorizontalRatio,
            vertical: size.height * Metrics.floatVerticalRatio,
            speed: config.driftSpeed
        ) : .zero

        Text(ClockText.time(date, config: config))
            .font(Typography.clockDigits(forHeight: size.height))
            .monospacedDigit()
            .foregroundStyle(theme.primary)
            .lineLimit(1)
            .minimumScaleFactor(Metrics.widgetTextScale)
            .frame(maxWidth: size.width * Metrics.floatTextWidthRatio)
            .offset(offset)
    }
}
