import SwiftUI

struct WidgetsPage: View {
    @Environment(AppState.self) private var app

    var body: some View {
        GeometryReader { geometry in
            let side = Metrics.widgetSide(for: geometry.size, safeAreaInsets: geometry.safeAreaInsets)
            HStack(spacing: Metrics.widgetGap) {
                ForEach(Array(app.settings.stacks.enumerated()), id: \.element.id) { index, stack in
                    SmartStack(stack: stack, side: side, railEdge: index == 0 ? .leading : .trailing)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay { MusicLauncher() }
            .offset(y: -Metrics.stackLift)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
    }
}

#if DEBUG
#Preview("Smart Stacks") {
    RootView()
        .environment(AppState.preview(settings: AppSettings(lastPage: 0)))
}
#Preview("Clock and month tiles", traits: .landscapeLeft) {
    RootView()
        .environment(AppState.preview(settings: tilePreviewSettings))
}

#Preview("Clock and month tiles · Night", traits: .landscapeLeft) {
    RootView()
        .environment(AppState.preview(settings: tilePreviewSettings, nightMode: .always))
}

@MainActor
private var tilePreviewSettings: AppSettings {
    AppSettings(
        stacks: [StackConfig(widgets: [.clock]), StackConfig(widgets: [.monthCalendar], accent: .orange)],
        lastPage: SettingsLimits.widgetPage
    )
}
#endif
