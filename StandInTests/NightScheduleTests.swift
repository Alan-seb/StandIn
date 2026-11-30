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

    func testSpringDSTResolvesMissingStartToNextValidLocalTime() throws {
        var calendar = TestCalendar.utc
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "America/New_York"))
        let schedule = NightSchedule(mode: .fixed, startMinutes: 150, endMinutes: 240)
        let resolver = NightResolver(schedule: schedule, calendar: calendar, solarDay: { _ in nil })
        let boundary = Date.utc("2026-03-08T07:00:00Z")

        XCTAssertEqual(resolver.boundaries(after: boundary.addingTimeInterval(-1)).first, boundary)
        XCTAssertFalse(resolver.isActive(at: boundary.addingTimeInterval(-1)))
        XCTAssertTrue(resolver.isActive(at: boundary))
    }

    func testFallDSTDoesNotToggleNightWhenTheHourRepeats() throws {
        var calendar = TestCalendar.utc
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "America/New_York"))
        let schedule = NightSchedule(mode: .fixed, startMinutes: 90, endMinutes: 180)
        let resolver = NightResolver(schedule: schedule, calendar: calendar, solarDay: { _ in nil })

        XCTAssertTrue(resolver.isActive(at: .utc("2026-11-01T05:45:00Z")))
        XCTAssertTrue(resolver.isActive(at: .utc("2026-11-01T06:15:00Z")))
        XCTAssertFalse(resolver.isActive(at: .utc("2026-11-01T08:00:00Z")))
    }

    func testSameTimeUsesEachTimeZonesOwnWallClock() throws {
        let date = Date.utc("2026-11-29T21:00:00Z")
        let schedule = NightSchedule(mode: .fixed, startMinutes: 22 * 60, endMinutes: 7 * 60)
        var india = TestCalendar.utc
        india.timeZone = try XCTUnwrap(TimeZone(identifier: "Asia/Kolkata"))
        let local = NightResolver(schedule: schedule, calendar: india, solarDay: { _ in nil })
        let utc = NightResolver(schedule: schedule, calendar: TestCalendar.utc, solarDay: { _ in nil })

        XCTAssertTrue(local.isActive(at: date))
        XCTAssertFalse(utc.isActive(at: date))
    }

    func testNormalizationWrapsOutOfRangeMinutes() {
        let schedule = NightSchedule(mode: .fixed, startMinutes: 24 * 60 + 60, endMinutes: -60)
        let fixed = schedule.normalized()

        XCTAssertEqual(fixed.startMinutes, 60)
        XCTAssertEqual(fixed.endMinutes, 23 * 60)
        XCTAssertEqual(fixed.mode, .fixed)
    }
}
