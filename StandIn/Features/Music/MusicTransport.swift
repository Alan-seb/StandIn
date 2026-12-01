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
        ViewThatFits(in: .horizontal) {
            transport(compact: false)
            transport(compact: true)
        }
    }

    private func transport(compact: Bool) -> some View {
        HStack(spacing: Metrics.Spacing.tight) {
            control("Shuffle", "shuffle", selected: shuffle, action: toggleShuffle)
            control("Previous track", "backward.end.fill", size: compact ? Metrics.minTouchTarget : Metrics.musicSkipSize) { skip(-1) }
            control(playing ? "Pause" : "Play", playing ? "pause.fill" : "play.fill", prominent: true, size: compact ? Metrics.playButtonSize : Metrics.musicPlaySize, action: toggle)
            control("Next track", "forward.end.fill", size: compact ? Metrics.minTouchTarget : Metrics.musicSkipSize) { skip(1) }
            control("Repeat track", repeatTrack ? "repeat.1" : "repeat", selected: repeatTrack, action: toggleRepeat)
        }
        .frame(maxWidth: .infinity)
    }

    private func control(_ name: String, _ symbol: String, selected: Bool = false, prominent: Bool = false, size: CGFloat = Metrics.minTouchTarget, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(Typography.widgetTitle)
                .foregroundStyle(prominent ? theme.background : (selected ? theme.accent : theme.primary))
                .frame(width: size, height: size)
                .background(prominent ? theme.accentFill : (selected ? theme.controlFill : .clear), in: Circle())
                .overlay {
                    if selected && theme.isNight {
                        Circle().strokeBorder(theme.accentFill, lineWidth: Metrics.hairline)
                    }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(name)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
