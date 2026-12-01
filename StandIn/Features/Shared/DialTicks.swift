import SwiftUI

/// Shared 60-mark instrument dial for the clock, battery, timer and Music.
struct DialTicks: View {
    @Environment(\.theme) private var theme

    var progress: Double = 0
    var paused = false
    var isClock = false
    var tickCount = Metrics.dialTickCount
    var unlit: Color? = nil
    var tint: Color? = nil

    var body: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let side = min(size.width, size.height)
            let strokeInset = max(Metrics.hairline, side * 0.014)
            let radius = max(0, side / 2 - strokeInset)
            let count = max(1, tickCount)
            let value = progress.isFinite ? min(1, max(0, progress)) : 0
            let illuminated = Int((value * Double(count)).rounded())
            let lit = (tint ?? theme.accentFill).opacity(paused ? Theme.Opacity.dialPaused : 1)
            for index in 0..<count {
                let major = index.isMultiple(of: Metrics.majorTickInterval)
                let fraction = Double(index) / Double(count)
                let baseLength = min(radius * 0.5, max(3, side * 0.06))
                let length = isClock && major ? side * (index == 0 ? 0.081 : 0.065) :
                    (major ? baseLength : baseLength * 0.62)
                let color: Color
                if isClock {
                    color = index == 0 ? theme.accentFill : (major ? theme.ink : theme.railInactive)
                } else {
                    color = index < illuminated ? lit : (unlit ?? theme.unlitTick)
                }
                var mark = Path()
                mark.move(to: Self.point(at: fraction, radius: max(0, radius - length), center: center))
                mark.addLine(to: Self.point(at: fraction, radius: radius, center: center))
                let width = isClock && major ? side * 0.02 : max(Metrics.hairline, side * 0.014)
                context.stroke(mark, with: .color(color),
                               style: StrokeStyle(lineWidth: major && !isClock ? width * 1.25 : width, lineCap: .round))
            }
        }
        .accessibilityHidden(true)
    }

    static func point(at fraction: Double, radius: CGFloat, center: CGPoint) -> CGPoint {
        let angle = fraction * 2 * .pi
        return CGPoint(x: center.x + radius * sin(angle), y: center.y - radius * cos(angle))
    }
}
