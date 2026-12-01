import SwiftUI

struct PositionRail: View {
    @Environment(\.theme) private var theme

    let count: Int
    let selected: Int

    var body: some View {
        VStack(spacing: Metrics.stackDotSize) {
            ForEach(0..<count, id: \.self) { index in
                Capsule()
                    .fill(index == selected ? theme.ink : theme.railInactive)
                    .frame(width: Metrics.railWidth, height: index == selected ? Metrics.railSelectedHeight : Metrics.railWidth)
            }
        }
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}
