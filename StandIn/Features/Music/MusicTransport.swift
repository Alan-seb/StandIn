import SwiftUI

struct MusicTransport: View {
    @Environment(\.theme) private var theme

    let playing: Bool
    let shuffle: Bool
    let repeatTrack: Bool
    let toggle: () -> Void
    let skip: (Int) -> Void
    let toggleShuffle: () -> Void
    let toggleRepeat: () -> Void

    var body: some View {
        HStack(spacing: Metrics.Spacing.tight) {
            control("Shuffle", "shuffle", selected: shuffle, action: toggleShuffle)
            control("Previous track", "backward.fill") { skip(-1) }
            control(playing ? "Pause" : "Play", playing ? "pause.fill" : "play.fill", action: toggle)
            control("Next track", "forward.fill") { skip(1) }
            control("Repeat track", repeatTrack ? "repeat.1" : "repeat", selected: repeatTrack, action: toggleRepeat)
        }
    }

    private func control(_ name: String, _ symbol: String, selected: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(Typography.widgetTitle)
                .frame(width: Metrics.minTouchTarget, height: Metrics.minTouchTarget)
                .background(selected ? theme.cardBorder : .clear, in: Circle())
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(name)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
