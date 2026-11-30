import SwiftUI

struct WidgetsPage: View {
    @Environment(AppState.self) private var app

    var body: some View {
        GeometryReader { geometry in
            let side = Metrics.widgetSide(for: geometry.size, safeAreaInsets: geometry.safeAreaInsets)
            HStack(spacing: Metrics.widgetGap) {
                ForEach(app.settings.stacks) { stack in
                    SmartStack(stack: stack, side: side)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
    }
}

#if DEBUG
#Preview("Smart Stacks") {
    RootView()
        .environment(AppState.preview(settings: AppSettings(lastPage: 0)))
}
#endif
