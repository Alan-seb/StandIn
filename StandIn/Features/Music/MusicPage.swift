import SwiftUI

struct MusicPage: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme
    @State private var sample = SampleMusicPlayer()
    @State private var showingSamples = false
    @State private var showingQueue = false

    private var playback: MusicPlayback { app.nowPlaying.playback }

    var body: some View {
        VStack(spacing: Metrics.Spacing.small) {
            header
            Group {
                if showingQueue {
                    queue
                } else if showingSamples {
                    player(track: sample.track, playing: sample.isPlaying, position: { sample.elapsed })
                } else if app.settings.musicControlsEnabled && app.nowPlaying.access == .authorized {
                    if let track = playback.track {
                        player(track: track, playing: playback.isPlaying, position: app.nowPlaying.currentPosition)
                    } else {
                        empty("Nothing playing", detail: "Start a track in Music or try the sample queue.")
                    }
                } else {
                    accessPrompt
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            if app.power.isGuardWarningActive { GuardBanner() }
        }
        .padding(.horizontal, Metrics.outerMargin)
        .background {
            theme.background.ignoresSafeArea()
                .onTapGesture(count: 2) { app.power.toggleNightOverride() }
        }
        .foregroundStyle(theme.primary)
        .tint(theme.accent)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .onDisappear { sample.stop() }
        .onChange(of: app.power.isRunning) { _, running in
            if !running { sample.stop() }
        }
        .accessibilityAction(.escape) { app.setMusicExpanded(false) }
    }

    private var header: some View {
        HStack {
            if showingQueue || showingSamples {
                DisplayButton(showingQueue ? "Back" : "Apple Music") {
                    if showingQueue { showingQueue = false }
                    else { sample.stop(); showingSamples = false }
                }
            } else {
                DisplayButton("Up Next") { showingQueue = true }
                    .disabled(!app.settings.musicControlsEnabled || app.nowPlaying.access != .authorized)
                    .opacity(app.settings.musicControlsEnabled && app.nowPlaying.access == .authorized ? 1 : 0)
            }

            Spacer()
            Text(showingQueue ? "Up Next" : (showingSamples ? "Sample music" : "Music"))
                .font(Typography.widgetTitle)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            DisplayButton("Close") { app.setMusicExpanded(false) }
        }
        .font(Typography.widgetSecondary)
    }

    private var queue: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Metrics.Spacing.tight) {
                Text("Sample queue · Desk Sessions")
                    .font(Typography.widgetCaption)
                    .foregroundStyle(theme.secondary)
                ForEach(SampleMusicPlayer.titles.indices, id: \.self) { index in
                    Button {
                        if app.settings.musicControlsEnabled && app.nowPlaying.playback.isPlaying { app.nowPlaying.togglePlayback() }
                        showingSamples = true
                        showingQueue = false
                        sample.select(index)
                    } label: {
                        HStack {
                            Text(SampleMusicPlayer.titles[index])
                            Spacer()
                            if showingSamples && sample.index == index {
                                Image(systemName: "checkmark")
                            }
                        }
                        .frame(minHeight: Metrics.minTouchTarget)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(showingSamples && sample.index == index ? .isSelected : [])
                }
            }
            .frame(maxWidth: 400)
            .frame(maxWidth: .infinity)
        }
    }

    private var accessPrompt: some View {
        VStack(spacing: Metrics.Spacing.medium) {
            if !app.settings.musicControlsEnabled && app.nowPlaying.access != .denied {
                empty("Music controls are off", detail: "Allow access to control playback from the Music app.")
            }
            if app.nowPlaying.access == .denied {
                Text("Music access is off")
                    .font(Typography.widgetTitle)
                DisplayButton("Open Settings") { app.openPermissionSettings() }
            } else {
                DisplayButton(app.settings.musicControlsEnabled ? "Allow Music access" : "Enable Music controls") {
                    app.updateSettings { $0.musicControlsEnabled = true }
                    Task { await app.nowPlaying.requestAccess() }
                }
            }
            DisplayButton("Try sample queue") { showingQueue = true }
        }
    }

    private func empty(_ title: String, detail: String) -> some View {
        VStack(spacing: Metrics.Spacing.small) {
            Text(title).font(Typography.widgetTitle)
            Text(detail)
                .font(Typography.widgetSecondary)
                .foregroundStyle(theme.secondary)
                .multilineTextAlignment(.center)
        }
    }

    private func player(track: MusicTrack, playing: Bool, position: @escaping () -> TimeInterval) -> some View {
        ViewThatFits(in: .vertical) {
            playerLayout(track: track, playing: playing, position: position)
            ScrollView { playerLayout(track: track, playing: playing, position: position) }
        }
    }

    private func playerLayout(track: MusicTrack, playing: Bool, position: @escaping () -> TimeInterval) -> some View {
        HStack(spacing: Metrics.Spacing.large) {
            if playing && app.power.isRunning && !app.power.isSleeping {
                TimelineView(.periodic(from: .now, by: app.power.showsSeconds ? 1 : 60)) { _ in
                    MusicProgress(track: track, elapsed: position())
                }
            } else {
                MusicProgress(track: track, elapsed: position())
            }

            VStack(alignment: .leading, spacing: Metrics.Spacing.small) {
                Text(track.title)
                    .font(Typography.title)
                    .lineLimit(2)
                let details = [track.artist, track.album].filter { !$0.isEmpty }
                ForEach(details.indices, id: \.self) { index in
                    Text(details[index])
                        .font(Typography.widgetCaption)
                        .foregroundStyle(theme.secondary)
                        .lineLimit(1)
                }
                if let error = showingSamples ? sample.error : nil { Text(error) }
                MusicTransport(
                    playing: playing,
                    shuffle: showingSamples ? sample.shuffles : playback.shuffle,
                    repeatTrack: showingSamples ? sample.repeatsTrack : playback.repeatTrack,
                    toggle: { if showingSamples { sample.togglePlayback() } else { app.nowPlaying.togglePlayback() } },
                    skip: { if showingSamples { sample.skip(by: $0) } else { app.nowPlaying.skip(by: $0) } },
                    toggleShuffle: { if showingSamples { sample.toggleShuffle() } else { app.nowPlaying.toggleShuffle() } },
                    toggleRepeat: { if showingSamples { sample.toggleRepeat() } else { app.nowPlaying.toggleRepeat() } }
                )
                Group {
                    if showingSamples {
                        Slider(value: $sample.volume, in: 0...1)
                            .accessibilityLabel("Sample volume")
                    } else {
                        MusicVolume(tint: theme.accent)
                    }
                }
                .frame(maxWidth: 250)
                .frame(height: Metrics.minTouchTarget)
                if showingSamples {
                    DisplayButton("Up Next") { showingQueue = true }
                }
            }
            .frame(maxWidth: 440, alignment: .leading)
        }
    }
}


#if DEBUG
#Preview("Music controls off", traits: .landscapeLeft) {
    MusicPage()
        .environment(AppState.preview())
}

#Preview("Music player", traits: .landscapeLeft) {
    let app = AppState.preview(settings: AppSettings(lastPage: SettingsLimits.widgetPage, musicControlsEnabled: true))
    MusicPage()
        .environment(app)
        .onAppear { app.start() }
        .onDisappear { app.stop() }
}
#endif
