import SwiftUI

/// Opens the player outward from the center of the five-bar launcher.
struct MusicReveal: Shape {
    var progress: CGFloat

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let amount = min(1, max(0, progress))
        let width = min(rect.width, Metrics.musicLauncherWidth + (rect.width - Metrics.musicLauncherWidth) * amount)
        let height = min(rect.height, Metrics.minTouchTarget + (rect.height - Metrics.minTouchTarget) * amount)
        let frame = CGRect(x: rect.midX - width / 2, y: rect.midY - height / 2, width: width, height: height)
        return Path(roundedRect: frame, cornerRadius: Metrics.widgetCornerRadius * (1 - amount))
    }
}

private struct MusicRevealMask: ViewModifier, Animatable {
    var progress: CGFloat

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    func body(content: Content) -> some View {
        content.mask { MusicReveal(progress: progress).ignoresSafeArea() }
    }
}

extension AnyTransition {
    static let musicReveal = modifier(active: MusicRevealMask(progress: 0), identity: MusicRevealMask(progress: 1))
}
