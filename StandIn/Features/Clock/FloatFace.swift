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

        VStack(spacing: Metrics.Spacing.small) {
            SoftClockReadout(parts: ClockText.parts(date, use24Hour: config.use24Hour),
                             size: Metrics.clockDigitSize(forHeight: size.height) * 0.8)
            if config.showDate && !config.complications.contains(.date) {
                Text(ClockText.day(date)).font(Typography.dateLine).foregroundStyle(theme.secondary)
            }
        }
        .frame(maxWidth: size.width * Metrics.floatTextWidthRatio)
        .offset(offset)
    }
}
