import XCTest
@testable import StandIn

final class WeatherServiceTests: XCTestCase {
    func testDecodeShowsUpcomingHoursAcrossMidnightWithMissingSample() throws {
        let payload = """
        {
          "current":{"time":"2026-11-29T22:15","temperature_2m":20,"weather_code":2,"is_day":0},
          "daily":{"temperature_2m_max":[27,28],"temperature_2m_min":[18,19]},
          "hourly":{
            "time":["2026-11-29T22:00","2026-11-29T23:00","2026-11-30T00:00","2026-11-30T01:00"],
            "temperature_2m":[20,19,null,16]
          }
        }
        """
        let now = Date.utc("2026-11-29T22:15:00Z")
        let snapshot = try WeatherService.decode(Data(payload.utf8), now: now, unitSymbol: "°C")
        XCTAssertEqual(snapshot.hourly, [19, 16])
        XCTAssertEqual(snapshot.high, 27)
        XCTAssertEqual(snapshot.low, 18)
        XCTAssertEqual(snapshot.condition, .partlyCloudy)
        XCTAssertTrue(snapshot.isChanging(at: now))
        XCTAssertFalse(snapshot.isChanging(at: now.addingTimeInterval(4 * 3_600)))
    }
}
