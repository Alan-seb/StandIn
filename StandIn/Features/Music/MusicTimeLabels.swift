import SwiftUI

struct MusicTimeLabels: View {
    @Environment(\.theme) private var theme
    let elapsed: TimeInterval
    let duration: TimeInterval

    var body: some View {
        let length = duration.isFinite ? max(0, duration) : 0
        let position = elapsed.isFinite ? max(0, elapsed) : 0
        let time = DurationFormatting.countdown(length > 0 ? min(position, length) : position)
        let left = length > 0 ? DurationFormatting.countdown(max(0, length - position)) : "–:––"

        HStack {
            Text(time).foregroundStyle(theme.ink)
            Spacer()
            Text(length > 0 ? "−" + left : left).foregroundStyle(theme.secondary)
        }
        .font(Typography.widgetCaption.monospacedDigit())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Elapsed \(time), remaining \(length > 0 ? left : "unknown")")
    }
}
