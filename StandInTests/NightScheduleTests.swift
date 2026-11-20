import XCTest
@testable import StandIn

final class NightScheduleTests: XCTestCase {
    func testWindowWrappingMidnightCoversEveningAndEarlyMorning() {
        let schedule = NightSchedule(mode: .fixed, startMinutes: 22 * 60, endMinutes: 7 * 60)

        XCTAssertTrue(schedule.isActive(minutesAfterMidnight: 23 * 60))
        XCTAssertTrue(schedule.isActive(minutesAfterMidnight: 2 * 60))
        XCTAssertFalse(schedule.isActive(minutesAfterMidnight: 12 * 60))
        XCTAssertFalse(schedule.isActive(minutesAfterMidnight: 7 * 60))
    }

    func testDaytimeWindow() {
        let schedule = NightSchedule(mode: .fixed, startMinutes: 9 * 60, endMinutes: 17 * 60)

        XCTAssertTrue(schedule.isActive(minutesAfterMidnight: 12 * 60))
        XCTAssertFalse(schedule.isActive(minutesAfterMidnight: 8 * 60))
        XCTAssertFalse(schedule.isActive(minutesAfterMidnight: 17 * 60))
    }

    func testNonFixedModesNeverMatchFixedWindow() {
        XCTAssertFalse(NightSchedule(mode: .off).isActive(minutesAfterMidnight: 23 * 60))
        XCTAssertFalse(NightSchedule(mode: .sunsetSunrise).isActive(minutesAfterMidnight: 23 * 60))
    }

    func testEqualStartAndEndIsNeverActive() {
        let schedule = NightSchedule(mode: .fixed, startMinutes: 22 * 60, endMinutes: 22 * 60)

        XCTAssertFalse(schedule.isActive(minutesAfterMidnight: 23 * 60))
        XCTAssertFalse(schedule.isActive(minutesAfterMidnight: 22 * 60))
    }

    func testNormalizationWrapsOutOfRangeMinutes() {
        let schedule = NightSchedule(mode: .fixed, startMinutes: 24 * 60 + 60, endMinutes: -60)
        let fixed = schedule.normalized()

        XCTAssertEqual(fixed.startMinutes, 60)
        XCTAssertEqual(fixed.endMinutes, 23 * 60)
        XCTAssertEqual(fixed.mode, .fixed)
    }
}
