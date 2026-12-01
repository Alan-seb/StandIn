import SwiftUI

struct GuardBanner: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let remaining = app.power.guardSecondsRemaining(at: context.date)
            HStack(spacing: Metrics.Spacing.small) {
                ZStack {
                    DialTicks(progress: Double(remaining) / PowerLevels.guardWarningSeconds, tickCount: 30, tint: theme.warning)
                    Text(remaining.formatted()).font(Typography.footnote.bold()).monospacedDigit()
                }
                .frame(width: Metrics.widgetGlyph, height: Metrics.widgetGlyph)
                .accessibilityHidden(true)
                Text("\(Text("Battery low.").bold()) Display sleeps in \(remaining) seconds unless you plug in.")
                    .font(Typography.widgetCaption)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(theme.ink)
            .padding(.horizontal, Metrics.Spacing.medium)
            .padding(.vertical, Metrics.Spacing.small)
            .background(theme.rowFill, in: RoundedRectangle(cornerRadius: Metrics.Spacing.medium))
            .overlay {
                if theme.isNight {
                    RoundedRectangle(cornerRadius: Metrics.Spacing.medium)
                        .strokeBorder(theme.accentFill, lineWidth: Metrics.hairline)
                }
            }
        }
        .allowsHitTesting(false)
    }
}
