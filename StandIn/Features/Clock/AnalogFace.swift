import SwiftUI

struct AnalogFace: View {
    @Environment(\.theme) private var theme
    let config: FaceConfig
    let date: Date
    let showsSeconds: Bool
    let size: CGSize

    var body: some View {
        let side = min(size.width, size.height) * Metrics.analogSizeRatio
        let hands = ClockHands(date: date, includesSeconds: showsSeconds)
        Canvas { context, canvas in
            let radius = canvas.width / 2
            let center = CGPoint(x: radius, y: radius)
            for tick in 0..<60 {
                let major = tick.isMultiple(of: 5)
                let ratio = major ? Metrics.analogMajorTickRatio : Metrics.analogMinorTickRatio
                let fraction = Double(tick) / 60
                let edge = point(on: fraction, radius: radius, center: center)
                let inner = point(on: fraction, radius: radius * ratio, center: center)
                var line = Path()
                line.move(to: inner)
                line.addLine(to: edge)
                context.stroke(line, with: .color(major ? theme.primary : theme.secondary), lineWidth: Metrics.hairline)
            }

            if config.analogNumerals ?? true {
                for number in [12, 3, 6, 9] {
                    let position = point(on: Double(number) / 12, radius: radius * Metrics.analogNumeralRatio, center: center)
                    context.draw(Text("\(number)").font(Typography.widgetCaption).foregroundStyle(theme.secondary), at: position)
                }
            }

            drawHand(hands.hour, length: Metrics.analogHourRatio, width: Metrics.analogHourWidth, radius: radius, center: center, context: context)
            drawHand(hands.minute, length: Metrics.analogMinuteRatio, width: Metrics.analogMinuteWidth, radius: radius, center: center, context: context)
            if showsSeconds {
                drawHand(hands.second, length: Metrics.analogSecondRatio, width: Metrics.hairline, radius: radius, center: center, context: context)
            }
        }
        .frame(width: side, height: side)
        .overlay(alignment: .bottomTrailing) {
            if config.showDate && !config.complications.contains(.date) {
                Text(date, format: .dateTime.day())
                    .font(Typography.widgetCaption.monospacedDigit())
                    .foregroundStyle(theme.primary)
                    .padding(Metrics.Spacing.small)
                    .background(theme.background, in: RoundedRectangle(cornerRadius: Metrics.Spacing.small))
                    .overlay { RoundedRectangle(cornerRadius: Metrics.Spacing.small).strokeBorder(theme.cardBorder) }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(ClockText.time(date, config: config, showsSeconds: showsSeconds))
    }

    private func point(on fraction: Double, radius: CGFloat, center: CGPoint) -> CGPoint {
        let angle = fraction * 2 * .pi
        return CGPoint(x: center.x + radius * sin(angle), y: center.y - radius * cos(angle))
    }

    private func drawHand(_ fraction: Double, length: CGFloat, width: CGFloat, radius: CGFloat, center: CGPoint, context: GraphicsContext) {
        var line = Path()
        line.move(to: center)
        line.addLine(to: point(on: fraction, radius: radius * length, center: center))
        context.stroke(line, with: .color(theme.primary), style: StrokeStyle(lineWidth: width, lineCap: .round))
    }
}
