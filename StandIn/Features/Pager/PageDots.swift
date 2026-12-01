import SwiftUI

/// Three dots under the pages; fade after 3 s (P1-8) and hide when Sleeping.
struct PageDots: View {
    let isVisible: Bool

    @Environment(AppState.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.theme) private var theme

    var body: some View {
        HStack(spacing: Metrics.pageDotSpacing) {
            ForEach(0..<app.pageCount, id: \.self) { index in
                Circle()
                    .fill(index == app.page ? theme.ink : theme.railInactive)
                    .frame(width: Metrics.pageDotSize, height: Metrics.pageDotSize)
            }
        }
        .opacity(isVisible ? 1 : 0)
        .animation(theme.isNight || reduceMotion || app.power.isLowPowerMode ? nil :
                   .easeOut(duration: Motion.chromeFade), value: isVisible)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
