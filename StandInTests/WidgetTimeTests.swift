import XCTest
@testable import StandIn

final class WidgetTimeTests: XCTestCase {
    func testCountdownCanPauseResumeAndFinishWithoutTickingItsModel() {
        let date = Date.utc("2026-11-29T08:00:00Z")
        var timer = CountdownTimer(duration: 30)
        timer.start(at: date)
        timer.pause(at: date.addingTimeInterval(10))
        XCTAssertEqual(timer.remaining(at: date.addingTimeInterval(100)), 20)

        let resume = date.addingTimeInterval(100)
        timer.start(at: resume)
        timer.finishIfElapsed(at: resume.addingTimeInterval(20))
        XCTAssertFalse(timer.isRunning)
        XCTAssertEqual(timer.remaining(at: resume), 0)
        timer.toggle(at: resume.addingTimeInterval(30))
        XCTAssertEqual(timer.remaining(at: resume.addingTimeInterval(35)), 25)
    }

    func testStopwatchRecordsLapsAndResumesFromAccumulatedTime() {
        let date = Date.utc("2026-11-29T08:00:00Z")
        var stopwatch = Stopwatch()
        stopwatch.startOrLap(at: date)
        stopwatch.startOrLap(at: date.addingTimeInterval(12))
        stopwatch.stopOrReset(at: date.addingTimeInterval(14))
        XCTAssertEqual(stopwatch.laps, [12])
        XCTAssertEqual(stopwatch.elapsed(at: date.addingTimeInterval(40)), 14)
        stopwatch.startOrLap(at: date.addingTimeInterval(40))
        XCTAssertEqual(stopwatch.elapsed(at: date.addingTimeInterval(45)), 19)
    }
}
