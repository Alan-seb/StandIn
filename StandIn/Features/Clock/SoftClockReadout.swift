import SwiftUI

/// A centered hour and minute with the reference's two drawn dots and trailing metadata.
struct SoftClockReadout: View {
    @Environment(\.theme) private var theme

    let parts: ClockText.Parts
    let size: CGFloat
    var mutedColon = false
    var centersTime = true

    var body: some View {
        ViewThatFits(in: .horizontal) {
            readout(size)
            readout(size * 0.82)
            readout(size * 0.64)
            readout(size * 0.48)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spokenTime)
    }

    private var spokenTime: String {
        let digits = [parts.hour, parts.minute, parts.second].compactMap { $0 }.joined(separator: ":")
        return [digits, parts.period].compactMap { $0 }.joined(separator: " ")
    }

    private func readout(_ size: CGFloat) -> some View {
        let digits = Font.system(size: size, weight: .semibold, design: .rounded).monospacedDigit()
        let dot = max(4, size * 0.092)
        let metaSize = size * 0.19

        return HStack(spacing: size * 0.08) {
            if centersTime { meta(fontSize: metaSize, height: size * 0.68).hidden() }
            HStack(spacing: size * 0.055) {
                Text(parts.hour)
                VStack(spacing: size * 0.20) {
                    Circle().frame(width: dot, height: dot)
                    Circle().frame(width: dot, height: dot)
                }
                .foregroundStyle(mutedColon ? theme.secondary : theme.accentFill)
                .offset(y: size * 0.015)
                Text(parts.minute)
            }
            .tracking(-size * 0.02)
            .font(digits)
            .foregroundStyle(theme.ink)

            meta(fontSize: metaSize, height: size * 0.68)
        }
        .lineLimit(1)
        .environment(\.layoutDirection, .leftToRight)
        .fixedSize(horizontal: true, vertical: false)
    }

    @ViewBuilder
    private func meta(fontSize: CGFloat, height: CGFloat) -> some View {
        if parts.second != nil || parts.period != nil {
            VStack(alignment: .leading, spacing: Metrics.Spacing.tight) {
                if let second = parts.second {
                    Text(second).foregroundStyle(theme.accent)
                }
                if parts.period != nil { Spacer(minLength: 0) }
                if let period = parts.period {
                    Text(period)
                        .font(.system(size: max(10, fontSize * 0.82), weight: .semibold, design: .rounded))
                        .foregroundStyle(theme.secondary)
                }
            }
            .font(.system(size: max(10, fontSize), weight: .semibold, design: .rounded).monospacedDigit())
            .frame(height: height, alignment: .topLeading)
        }
    }
}
