import XCTest
@testable import StandIn

/// Reference values come from the NOAA algorithm; ±15 min tolerates the
/// approximation and local atmospheric variation.
final class SolarCalculatorTests: XCTestCase {
    private let tolerance: TimeInterval = 15 * 60

    func testLondonSummerSolstice() {
        let day = SolarCalculator.solarDay(
            for: .utc("2024-06-21T12:00:00Z"),
            latitude: 51.5074,
            longitude: -0.1278,
            timeZone: TestCalendar.utc.timeZone
        )

        assertTime(day.sunrise, isCloseTo: .utc("2024-06-21T03:43:00Z"))
        assertTime(day.sunset, isCloseTo: .utc("2024-06-21T20:21:00Z"))
    }

    func testEquatorEquinoxHasTwelveHourDay() {
        let day = SolarCalculator.solarDay(
            for: .utc("2024-03-20T12:00:00Z"),
            latitude: 0,
            longitude: 0,
            timeZone: TestCalendar.utc.timeZone
        )

        assertTime(day.sunrise, isCloseTo: .utc("2024-03-20T06:00:00Z"))
        assertTime(day.sunset, isCloseTo: .utc("2024-03-20T18:00:00Z"))
    }

    func testPolarDayReturnsNoEvents() {
        let day = SolarCalculator.solarDay(
            for: .utc("2024-06-21T12:00:00Z"),
            latitude: 78.22,
            longitude: 15.65,
            timeZone: TestCalendar.utc.timeZone
        )

        XCTAssertNil(day.sunrise, "Midnight sun: the sun never sets")
        XCTAssertNil(day.sunset)
        XCTAssertTrue(day.isPolarDay)
    }

    func testPolarNightReturnsNoEvents() {
        let day = SolarCalculator.solarDay(
            for: .utc("2024-12-21T12:00:00Z"),
            latitude: 78.22,
            longitude: 15.65,
            timeZone: TestCalendar.utc.timeZone
        )

        XCTAssertNil(day.sunrise)
        XCTAssertNil(day.sunset)
    }

    func testSouthernHemisphereWinterIsShort() {
        let sydney = TimeZone(identifier: "Australia/Sydney")!
        let day = SolarCalculator.solarDay(
            for: .utc("2024-06-21T02:00:00Z"),
            latitude: -33.8688,
            longitude: 151.2093,
            timeZone: sydney
        )

        guard let sunrise = day.sunrise, let sunset = day.sunset else {
            return XCTFail("Sydney has a normal day on the June solstice")
        }
        let hours = sunset.timeIntervalSince(sunrise) / 3600
        XCTAssertEqual(hours, 9.9, accuracy: 0.6)
        XCTAssertLessThan(sunrise, sunset)
        XCTAssertEqual(sunrise.timeIntervalSince(.utc("2024-06-20T20:59:00Z")), 0, accuracy: 20 * 60)
        XCTAssertEqual(sunset.timeIntervalSince(.utc("2024-06-21T06:54:00Z")), 0, accuracy: 20 * 60)
    }

    // MARK: - Helpers

    private func assertTime(
        _ actual: Date?,
        isCloseTo expected: Date,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        guard let actual else {
            return XCTFail("Expected \(expected), got nil", file: file, line: line)
        }
        XCTAssertEqual(
            actual.timeIntervalSince(expected),
            0,
            accuracy: tolerance,
            "Expected \(expected), got \(actual)",
            file: file,
            line: line
        )
    }
}
