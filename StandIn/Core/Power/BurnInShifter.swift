import SwiftUI

/// Subtle burn-in protection: content drifts within ±`Metrics.pixelShiftRange`
/// points every three minutes (ARCHITECTURE §3.6).
///
/// Deterministic from the clock, so there is no stored state and no timer of our
/// own — `TimelineView` asks for a value at 180 s intervals.
enum BurnInShifter {
    static let interval: TimeInterval = 180
    static let animationDuration: TimeInterval = 2

    static func offset(at date: Date) -> CGSize {
        let bucket = Int(date.timeIntervalSinceReferenceDate / interval)
        let seed = UInt64(bitPattern: Int64(bucket))
        let range = Int(Metrics.pixelShiftRange)
        let x = Int(seed &* 2_654_435_761 % UInt64(range * 2 + 1)) - range
        let y = Int(seed &* 40_503 % UInt64(range * 2 + 1)) - range
        return CGSize(width: CGFloat(x), height: CGFloat(y))
    }
}

extension View {
    /// Applies the pixel shifter to a page. Settings sheets never use this.
    func pixelShift(enabled: Bool) -> some View {
        modifier(PixelShiftModifier(enabled: enabled))
    }
}

struct PixelShiftModifier: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.theme) private var theme
    let enabled: Bool

    func body(content: Content) -> some View {
        if enabled {
            TimelineView(.periodic(from: .now, by: BurnInShifter.interval)) { context in
                let offset = BurnInShifter.offset(at: context.date)
                content
                    .offset(offset)
                    .animation(reduceMotion || theme.isNight ? nil : .easeInOut(duration: BurnInShifter.animationDuration), value: offset)
            }
        } else {
            content
        }
    }
}
