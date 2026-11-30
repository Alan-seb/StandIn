import XCTest
@testable import StandIn

@MainActor
final class TakeoverTests: XCTestCase {
    func testTimerCanBeHiddenReturnsInTheFinalMinuteAndFinishesWithItsWidgetOffscreen() {
        let clock = TakeoverClock()
        let store = TimerStore(alerts: PreviewLocalAlerts(), now: { clock.now })
        store.setCanTick(true)
        store.toggle()
        XCTAssertTrue(store.showsCard)

        store.dismiss()
        XCTAssertFalse(store.showsCard)
        clock.now.addTimeInterval(241)
        store.evaluate()
        XCTAssertTrue(store.showsCard)

        store.dismiss()
        store.evaluate()
        XCTAssertFalse(store.showsCard)
        clock.now.addTimeInterval(60)
        store.evaluate()
        XCTAssertFalse(store.countdown.isRunning)
        XCTAssertTrue(store.countdown.isFinished(at: clock.now))
        XCTAssertFalse(store.showsCard)
        store.reset()
    }

    func testTimerReconcilesOnWakeAndCanResumeAfterPause() {
        let clock = TakeoverClock()
        let store = TimerStore(alerts: PreviewLocalAlerts(), countdown: CountdownTimer(duration: 5), now: { clock.now })
        store.setCanTick(true)
        store.toggle()
        clock.now.addTimeInterval(1)
        store.toggle()
        XCTAssertEqual(store.countdown.remaining(at: clock.now), 4)
        XCTAssertTrue(store.showsCard)

        store.toggle()
        store.setCanTick(false)
        clock.now.addTimeInterval(6)
        store.setCanTick(true)
        XCTAssertFalse(store.showsCard)
        XCTAssertTrue(store.countdown.isFinished(at: clock.now))
        store.reset()
    }

    func testMusicCardAppearsOnPlaybackStartButTrackUpdatesDoNotReopenDismissedCard() {
        let service = PreviewNowPlaying()
        let store = NowPlayingStore(service: service)
        store.configure(enabled: true, takeoverEnabled: true, foreground: true)

        service.togglePlayback()
        XCTAssertEqual(store.cardTrack?.title, "Daybreak")
        store.dismiss()
        service.onChange?(service.playback)
        XCTAssertFalse(store.showsCard)

        service.togglePlayback()
        service.togglePlayback()
        XCTAssertTrue(store.showsCard)
        store.setSleeping(true)
        XCTAssertFalse(store.showsCard)
        store.configure(enabled: false, takeoverEnabled: false, foreground: false)
    }
}

private final class TakeoverClock {
    var now = Date.utc("2026-11-29T08:00:00Z")
}
