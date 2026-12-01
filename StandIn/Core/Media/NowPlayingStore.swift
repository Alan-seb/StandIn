import Foundation
import Observation

@MainActor
@Observable
final class NowPlayingStore {
    private let service: NowPlayingServicing
    private var enabled = false
    private var takeoverEnabled = false
    private var foreground = false
    private var sleeping = false
    private var isRequesting = false
    private var dismissal: Task<Void, Never>?

    private(set) var access: MusicAccess
    private(set) var playback = MusicPlayback(isPlaying: false)
    private(set) var cardTrack: MusicTrack?
    var showsCard: Bool { cardTrack != nil }
    var onTakeover: (() -> Void)?

    init(service: NowPlayingServicing) {
        self.service = service
        self.access = service.access
        service.onChange = { [weak self] in self?.received($0) }
    }

    func configure(enabled: Bool, takeoverEnabled: Bool, foreground: Bool) {
        let changed = self.enabled != enabled || self.takeoverEnabled != takeoverEnabled ||
            self.foreground != foreground || access != service.access
        guard changed else { return }

        self.enabled = enabled
        self.takeoverEnabled = takeoverEnabled
        self.foreground = foreground
        access = service.access
        if !takeoverEnabled { dismiss() }
        if foreground && enabled && access == .authorized {
            service.startObserving()
        } else {
            service.stopObserving()
            playback = MusicPlayback(isPlaying: false)
            dismiss()
        }
    }

    func requestAccess() async {
        guard access == .notDetermined, !isRequesting else { return }
        isRequesting = true
        await service.requestAccess()
        isRequesting = false
        configure(enabled: enabled, takeoverEnabled: takeoverEnabled, foreground: foreground)
    }

    func setSleeping(_ sleeping: Bool) {
        self.sleeping = sleeping
        if sleeping { dismiss() }
    }

    func dismiss() {
        dismissal?.cancel()
        dismissal = nil
        cardTrack = nil
    }

    func togglePlayback() { service.togglePlayback() }
    func skip(by step: Int) { service.skip(by: step) }
    func currentPosition() -> TimeInterval { service.currentPosition() ?? playback.elapsed }
    func toggleShuffle() { service.toggleShuffle() }
    func toggleRepeat() { service.toggleRepeat() }

    private func received(_ update: MusicPlayback) {
        let wasPlaying = playback.isPlaying
        let hadTrack = playback.track != nil
        playback = update
        guard foreground, takeoverEnabled else { return }
        if update.isPlaying {
            dismissal?.cancel()
            dismissal = nil
            if (!wasPlaying || !hadTrack), let track = update.track {
                cardTrack = track
                onTakeover?()
            } else if showsCard, let track = update.track {
                cardTrack = track
            }
        } else if wasPlaying, showsCard, !sleeping {
            dismissal = Task { [weak self] in
                do {
                    try await Task.sleep(for: .seconds(10))
                } catch {
                    return
                }
                self?.dismiss()
            }
        }
    }
}
