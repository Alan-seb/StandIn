import SwiftUI

struct AnalogFace: View {
    @Environment(\.theme) private var theme
    private var handColor: Color { theme.isNight ? theme.primary : Theme.Palette.white }
    let config: FaceConfig
    let date: Date
    let showsSeconds: Bool
    let size: CGSize

    var body: some View {
        let side = max(1, min(size.width, size.height) - Metrics.analogClearance)
        let hands = ClockHands(date: date, includesSeconds: showsSeconds)
        Canvas { context, canvas in
            let radius = canvas.width / 2
            let center = CGPoint(x: radius, y: radius)
            if config.analogNumerals ?? true {
                for number in [12, 3, 6, 9] where number != 3 || !showsDate {
                    let position = DialTicks.point(at: Double(number) / 12, radius: radius * Metrics.analogNumeralRatio, center: center)
                    context.draw(Text("\(number)").font(Typography.widgetCaption).foregroundStyle(theme.secondary), at: position)
                }
            }

            drawHand(hands.hour, length: Metrics.analogHourRatio, width: Metrics.analogHourWidth, radius: radius, center: center, context: context)
            drawHand(hands.minute, length: Metrics.analogMinuteRatio, width: Metrics.analogMinuteWidth, radius: radius, center: center, context: context)
            if showsSeconds {
                drawHand(hands.second, length: Metrics.analogSecondRatio, width: Metrics.hairline, radius: radius, center: center, context: context)
            }
            let pin = Metrics.Spacing.small
            context.fill(Path(ellipseIn: CGRect(x: center.x - pin / 2, y: center.y - pin / 2, width: pin, height: pin)),
                         with: .color(theme.accent))
        }
        .background { DialTicks(isClock: true) }
        .frame(width: side, height: side)
        .overlay(alignment: .trailing) {
            if showsDate {
                Text(date, format: .dateTime.day())
                    .font(Typography.widgetCaption.monospacedDigit())
                    .foregroundStyle(theme.primary)
                    .padding(Metrics.Spacing.small)
                    .background(theme.background, in: RoundedRectangle(cornerRadius: Metrics.Spacing.small))
                    .overlay { RoundedRectangle(cornerRadius: Metrics.Spacing.small).strokeBorder(theme.cardBorder) }
                    .padding(.trailing, side * 0.20)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(ClockText.time(date, config: config, showsSeconds: showsSeconds)
                            + (showsDate ? ", " + ClockText.day(date) : ""))
    }

    private var showsDate: Bool { config.displaysAnalogDateWindow }

    private func drawHand(_ fraction: Double, length: CGFloat, width: CGFloat, radius: CGFloat, center: CGPoint, context: GraphicsContext) {
        var line = Path()
        line.move(to: center)
        line.addLine(to: DialTicks.point(at: fraction, radius: radius * length, center: center))
        context.stroke(line, with: .color(handColor), style: StrokeStyle(lineWidth: width, lineCap: .round))
    }
}
