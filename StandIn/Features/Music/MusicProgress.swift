import SwiftUI

struct MusicProgress: View {
    @Environment(\.theme) private var theme
    let track: MusicTrack
    let elapsed: TimeInterval

    var body: some View {
        let duration = track.duration.isFinite ? max(0, track.duration) : 0
        let time = duration > 0 ? min(elapsed, duration) : elapsed
        let side = Metrics.takeoverArtworkSide
        VStack(spacing: Metrics.Spacing.small) {
            ZStack {
                MusicArtwork(track: track, side: side - Metrics.Spacing.large)
                    .clipShape(Circle())
                Canvas { context, size in
                    let center = CGPoint(x: size.width / 2, y: size.height / 2)
                    let radius = min(center.x, center.y) - Metrics.Spacing.tight
                    let ticks = Metrics.musicTickCount
                    for index in 0..<ticks {
                        let angle = Double(index) / Double(ticks) * 2 * .pi - .pi / 2
                        let inner = radius - (index.isMultiple(of: 5) ? Metrics.Spacing.small : Metrics.Spacing.tight)
                        var mark = Path()
                        mark.move(to: CGPoint(x: center.x + cos(angle) * inner, y: center.y + sin(angle) * inner))
                        mark.addLine(to: CGPoint(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius))
                        let reached = duration > 0 && Double(index + 1) / Double(ticks) <= time / duration
                        context.stroke(mark, with: .color(reached ? theme.accent : theme.cardBorder), lineWidth: reached ? 2 : 1)
                    }
                }
                .accessibilityHidden(true)
            }
            .frame(width: side, height: side)

            HStack {
                Text(DurationFormatting.countdown(time))
                Spacer()
                Text(duration > 0 ? "−\(DurationFormatting.countdown(duration - time))" : "–:––")
            }
            .frame(width: side)
            .font(Typography.widgetCaption.monospacedDigit())
            .foregroundStyle(theme.secondary)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Elapsed \(DurationFormatting.countdown(time)), remaining \(duration > 0 ? DurationFormatting.countdown(duration - time) : "unknown")")
        }
    }
}
