import SwiftUI

/// The pull handle that opens Display settings (DESIGN §14).
struct SettingsGrabber: View {
    let action: () -> Void

    @Environment(\.theme) private var theme

    var body: some View {
        Button(action: action) {
            Capsule()
                .fill(theme.grabber)
                .frame(width: Metrics.grabberWidth, height: Metrics.grabberHeight)
                .frame(width: Metrics.minTouchTarget, height: Metrics.minTouchTarget, alignment: .top)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: Metrics.settingsPullDistance).onEnded { gesture in
                let offset = gesture.translation
                if offset.height >= Metrics.settingsPullDistance, offset.height > abs(offset.width) {
                    action()
                }
            }
        )
        .accessibilityLabel("Display settings")
        .accessibilityHint("Opens brightness, clock face and power options")
    }
}
