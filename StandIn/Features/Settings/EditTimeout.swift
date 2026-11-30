import SwiftUI

struct EditTimeout: ViewModifier {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dismiss) private var dismiss
    @State private var lastActivity = Date.now
    let enabled: Bool

    func body(content: Content) -> some View {
        if enabled {
            content
                .simultaneousGesture(SpatialTapGesture().onEnded { _ in lastActivity = .now })
                .simultaneousGesture(DragGesture(minimumDistance: Metrics.Spacing.small).onChanged { _ in
                    lastActivity = .now
                })
                .task(id: scenePhase == .active ? lastActivity : nil) {
                    guard scenePhase == .active else { return }
                    do {
                        try await Task.sleep(for: .seconds(SettingsLimits.editTimeoutSeconds))
                    } catch {
                        return
                    }
                    dismiss()
                }
        } else {
            content
        }
    }
}
