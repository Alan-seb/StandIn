import SwiftUI

struct MusicPage: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme
    @State private var sample = SampleMusicPlayer()
    @State private var showingSamples = false
    @State private var showingQueue = false

    private var playback: MusicPlayback { app.nowPlaying.playback }
    private var authorized: Bool { app.settings.musicControlsEnabled && app.nowPlaying.access == .authorized }
    private var track: MusicTrack? { showingSamples ? sample.track : authorized ? playback.track : nil }
    private var playing: Bool { showingSamples ? sample.isPlaying : playback.isPlaying }

    var body: some View {
        GeometryReader { geometry in
            let diameter = min(Metrics.musicDialMax, max(1, min(geometry.size.height - 72, geometry.size.width * 0.44)))
            VStack(spacing: Metrics.Spacing.tight) {
                header
                if let track {
                    playbackLayout(track, diameter: diameter)
                } else if showingQueue {
                    MusicQueue(sample: sample, showingSamples: showingSamples, select: playSample)
                } else {
                    accessPrompt
                }
                if app.power.isGuardWarningActive { GuardBanner() }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.horizontal, Metrics.outerMargin)
        }
        .background {
            theme.background.ignoresSafeArea()
                .onTapGesture(count: 2) { app.power.toggleNightOverride() }
        }
        .foregroundStyle(theme.ink)
        .tint(theme.accent)
        .onDisappear { sample.stop() }
        .onChange(of: app.power.isRunning) { _, running in
            if !running { sample.stop() }
        }
        .accessibilityAction(.escape) { app.setMusicExpanded(false) }
    }

    private var header: some View {
        HStack(spacing: Metrics.Spacing.tight) {
            if showingSamples && !showingQueue {
                InstrumentButton("Apple Music", icon: "chevron.left", style: .plain) {
                    sample.stop()
                    showingSamples = false
                }
            }
            Spacer()
            if authorized || showingSamples || showingQueue {
                InstrumentButton(showingQueue ? "Player" : "Up Next", icon: "list.bullet", style: .plain) {
                    showingQueue.toggle()
                }
            }
            InstrumentButton("Close", icon: "chevron.down", style: .plain) { app.setMusicExpanded(false) }
                .accessibilityLabel("Close Music")
        }
    }

    @ViewBuilder
    private func playbackLayout(_ track: MusicTrack, diameter: CGFloat) -> some View {
        if playing && app.power.isRunning && !app.power.isSleeping {
            TimelineView(.periodic(from: .now, by: app.power.showsSeconds ? 1 : 60)) { _ in
                player(track, elapsed: position, diameter: diameter)
            }
        } else {
            player(track, elapsed: position, diameter: diameter)
        }
    }

    private var position: TimeInterval { showingSamples ? sample.elapsed : app.nowPlaying.currentPosition() }

    private func player(_ track: MusicTrack, elapsed: TimeInterval, diameter: CGFloat) -> some View {
        HStack(spacing: Metrics.Spacing.extraLarge) {
            MusicProgress(track: track, elapsed: elapsed, playing: playing, diameter: diameter)
            if showingQueue {
                MusicQueue(sample: sample, showingSamples: showingSamples, select: playSample)
            } else {
                ViewThatFits(in: .vertical) {
                    controls(track, elapsed: elapsed)
                    ScrollView { controls(track, elapsed: elapsed) }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func controls(_ track: MusicTrack, elapsed: TimeInterval) -> some View {
        VStack(alignment: .leading, spacing: Metrics.Spacing.small) {
            Text((playing ? "Now Playing" : "Paused") + (showingSamples ? " · Sample" : " · Music"))
                .font(Typography.widgetCaption)
                .foregroundStyle(theme.secondary)
            Text(track.title)
                .font(.system(.title).bold())
                .lineLimit(2)
                .accessibilityAddTraits(.isHeader)
            let detail = [track.artist, track.album].filter { !$0.isEmpty }.joined(separator: " — ")
            if !detail.isEmpty {
                Text(detail).font(Typography.widgetSecondary).foregroundStyle(theme.secondary).lineLimit(1)
            }
            if let error = showingSamples ? sample.error : nil { Text(error).font(Typography.footnote) }

            MusicTimeLabels(elapsed: elapsed, duration: track.duration)
            MusicTransport(
                playing: playing,
                shuffle: showingSamples ? sample.shuffles : playback.shuffle,
                repeatTrack: showingSamples ? sample.repeatsTrack : playback.repeatTrack,
                toggle: { if showingSamples { sample.togglePlayback() } else { app.nowPlaying.togglePlayback() } },
                skip: { if showingSamples { sample.skip(by: $0) } else { app.nowPlaying.skip(by: $0) } },
                toggleShuffle: { if showingSamples { sample.toggleShuffle() } else { app.nowPlaying.toggleShuffle() } },
                toggleRepeat: { if showingSamples { sample.toggleRepeat() } else { app.nowPlaying.toggleRepeat() } }
            )
            if showingSamples {
                HStack {
                    Image(systemName: "speaker.fill").accessibilityHidden(true)
                    Slider(value: $sample.volume, in: 0...1).accessibilityLabel("Sample volume")
                    Image(systemName: "speaker.wave.3.fill").accessibilityHidden(true)
                }
                .foregroundStyle(theme.secondary)
                .frame(minHeight: Metrics.minTouchTarget)
            } else {
                MusicVolume(tint: theme.accentFill).frame(height: Metrics.minTouchTarget)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var accessPrompt: some View {
        VStack(spacing: Metrics.Spacing.small) {
            Image(systemName: "music.note")
                .font(Typography.widgetIcon)
                .foregroundStyle(theme.secondary)
                .accessibilityHidden(true)
            if authorized {
                Text("Nothing playing").font(Typography.title).accessibilityAddTraits(.isHeader)
                Text("Start a track in Apple Music or try the sample queue.").foregroundStyle(theme.secondary)
            } else if app.nowPlaying.access == .denied {
                Text("Music access is off").font(Typography.title).accessibilityAddTraits(.isHeader)
                InstrumentButton("Open Settings", style: .accent) { app.openPermissionSettings() }
            } else {
                Text("Music controls are off").font(Typography.title).accessibilityAddTraits(.isHeader)
                Text("Let StandIn show and control what’s playing in Apple Music. You can turn this off in Settings.")
                    .foregroundStyle(theme.secondary)
                    .multilineTextAlignment(.center)
                InstrumentButton("Turn On", style: .accent) {
                    app.updateSettings { $0.musicControlsEnabled = true }
                    Task { await app.nowPlaying.requestAccess() }
                }
                .environment(\.theme, .resolved(appearance: theme.appearance, accent: .orange))
            }
            InstrumentButton("Try sample queue", style: .plain) { showingQueue = true }
        }
        .frame(maxWidth: 400)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func playSample(_ index: Int) {
        if authorized && playback.isPlaying { app.nowPlaying.togglePlayback() }
        showingSamples = true
        showingQueue = false
        sample.select(index)
    }
}

#if DEBUG
#Preview("Music player", traits: .landscapeLeft) {
    let app = AppState.preview(settings: AppSettings(lastPage: SettingsLimits.widgetPage, musicControlsEnabled: true))
    MusicPage()
        .environment(app)
        .onAppear { app.start() }
        .onDisappear { app.stop() }
}
#endif
