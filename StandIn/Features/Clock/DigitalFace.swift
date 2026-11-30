import SwiftUI

struct DigitalFace: View {
    @Environment(\.theme) private var theme

    let config: FaceConfig
    let height: CGFloat
    let date: Date
    let showsSeconds: Bool

    var body: some View {
        let time = ClockText.time(date, config: config, showsSeconds: showsSeconds)
        VStack(spacing: Metrics.Spacing.small) {
            digits(time)
                .font(Typography.clockDigits(forHeight: height))
                .monospacedDigit()
                .foregroundStyle(theme.color(for: config.color))
                .lineLimit(1)
                .minimumScaleFactor(Metrics.widgetTextScale)
                .accessibilityLabel(time)
            if config.showDate && !config.complications.contains(.date) {
                Text(ClockText.day(date))
                    .font(Typography.dateLine)
                    .foregroundStyle(theme.secondary)
            }
        }
        .padding(.horizontal, Metrics.clockFaceInset)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func digits(_ time: String) -> some View {
        if showsSeconds, let separator = time.firstIndex(of: ":") {
            let leading = String(time[..<separator])
            let trailing = String(time[time.index(after: separator)...])
            let colon = Text(":").foregroundColor(Calendar.current.component(.second, from: date).isMultiple(of: 2)
                ? theme.primary : theme.background)
            Text("\(Text(leading))\(colon)\(Text(trailing))")
        } else {
            Text(time)
        }
    }
}
