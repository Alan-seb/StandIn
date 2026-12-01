import SwiftUI

struct MusicQueue: View {
    @Environment(\.theme) private var theme
    let sample: SampleMusicPlayer
    let showingSamples: Bool
    let select: (Int) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text("Up Next · Sample queue")
                    .font(Typography.widgetCaption)
                    .foregroundStyle(theme.secondary)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.bottom, Metrics.Spacing.small)
                ForEach(SampleMusicPlayer.samples.indices, id: \.self) { index in
                    let track = SampleMusicPlayer.samples[index]
                    let current = showingSamples && sample.index == index
                    Button {
                        select(index)
                    } label: {
                        HStack(spacing: Metrics.Spacing.small) {
                            Group {
                                if current {
                                    Image(systemName: sample.isPlaying ? "play.fill" : "pause.fill").foregroundStyle(theme.ink)
                                } else {
                                    Text((index + 1).formatted()).foregroundStyle(theme.secondary)
                                }
                            }
                            .frame(width: Metrics.Spacing.large)
                            .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: Metrics.Spacing.tight) {
                                Text(track.title).fontWeight(current ? .bold : .medium).lineLimit(1)
                                Text(track.artist).font(Typography.widgetCaption).foregroundStyle(theme.secondary).lineLimit(1)
                            }
                            Spacer()
                            Text(DurationFormatting.countdown(SampleMusicPlayer.sampleDuration))
                                .font(Typography.widgetCaption.monospacedDigit())
                                .foregroundStyle(theme.secondary)
                        }
                        .frame(minHeight: Metrics.minTouchTarget + Metrics.Spacing.tight)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(current ? .isSelected : [])
                    if index != SampleMusicPlayer.samples.indices.last {
                        Rectangle().fill(theme.cardBorder).frame(height: Metrics.hairline)
                    }
                }
            }
            .frame(maxWidth: 420)
            .frame(maxWidth: .infinity)
        }
        .frame(maxHeight: .infinity)
    }
}
