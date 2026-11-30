import SwiftUI

/// Three dots under the pages; fade after 3 s (P1-8) and hide when Sleeping.
struct PageDots: View {
    let isVisible: Bool

    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme

    var body: some View {
        HStack(spacing: Metrics.pageDotSpacing) {
            ForEach(0..<app.pageCount, id: \.self) { index in
                Circle()
                    .fill(theme.primary)
                    .opacity(index == app.page ? Theme.Opacity.pageDotActive : Theme.Opacity.pageDotInactive)
                    .frame(width: Metrics.pageDotSize, height: Metrics.pageDotSize)
            }
        }
        .opacity(isVisible ? 1 : 0)
        .animation(.easeOut(duration: 0.6), value: isVisible)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
