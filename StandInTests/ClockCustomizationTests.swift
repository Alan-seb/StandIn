import XCTest
@testable import StandIn

final class ClockCustomizationTests: XCTestCase {
    func testLegacyVersionDecodesAndDefaultsRemainUsable() throws {
        let json = """
        {"id":"A837BE85-A854-4205-8501-990BD902863B", "kind":"world", "name":"World",
         "color":"orange", "showSeconds":false, "showDate":true, "complications":[]}
        """
        let face = try JSONDecoder().decode(FaceConfig.self, from: Data(json.utf8))
        XCTAssertEqual(face.cities, WorldCity.defaults)
        XCTAssertEqual(face.driftSpeed, 1)
        XCTAssertEqual(face.color, .orange)
    }

    func testDuplicateRetainsIndependentSettingsAfterRoundTrip() throws {
        var face = FaceConfig(kind: .world, color: .cyan, complications: [.weather])
        face.worldCities = [.paris, .tokyo, .london, .newYork, .bengaluru, .paris]
        var copy = face.duplicated()
        XCTAssertNotEqual(copy.id, face.id)
        XCTAssertEqual(copy.cities, [.paris, .tokyo, .london, .newYork])
        copy.color = .green
        let settings = AppSettings(clockFaces: [face, copy], lastFaceID: copy.id)
        let decoded = try JSONDecoder().decode(AppSettings.self, from: JSONEncoder().encode(settings))
        XCTAssertEqual(decoded.clockFaces.map(\.color), [.cyan, .green])
        XCTAssertEqual(decoded.lastFaceID, copy.id)
    }

    func testWorldClockUsesCityAndLocalOffsetsWithDST() {
        XCTAssertEqual(WorldCity.newYork.offset(at: .utc("2026-01-15T12:00:00Z"), comparedTo: .gmt), -5)
        XCTAssertEqual(WorldCity.newYork.offset(at: .utc("2026-07-15T12:00:00Z"), comparedTo: .gmt), -4)
        XCTAssertEqual(WorldCity.bengaluru.offset(at: .utc("2026-07-15T12:00:00Z"), comparedTo: .gmt), 5.5)
    }

    func testSolarPositionAtNoonAndAcrossMidnight() throws {
        let calendar = TestCalendar.utc
        let model: (Date) -> SolarDay? = { date in
            let start = calendar.startOfDay(for: date)
            return SolarDay(sunrise: start.addingTimeInterval(6 * 3600), sunset: start.addingTimeInterval(18 * 3600))
        }
        let noon = try XCTUnwrap(SolarPosition(at: .utc("2026-06-28T12:00:00Z"), calendar: calendar, solarDay: model))
        let midnight = try XCTUnwrap(SolarPosition(at: .utc("2026-06-28T00:00:00Z"), calendar: calendar, solarDay: model))
        XCTAssertTrue(noon.daylight)
        XCTAssertFalse(midnight.daylight)
        XCTAssertEqual(noon.progress, 0.5)
        XCTAssertEqual(midnight.progress, 0.5)
    }

    func testAnalogHandsUseSecondsOnlyWhenEnabled() {
        let date = Date.utc("2026-06-28T06:30:30Z")
        let hands = ClockHands(date: date, calendar: TestCalendar.utc, includesSeconds: true)
        XCTAssertEqual(hands.hour, 6.5 / 12, accuracy: 0.0001)
        XCTAssertEqual(hands.minute, 30.5 / 60, accuracy: 0.0001)
        XCTAssertEqual(hands.second, 0.5)
        XCTAssertEqual(ClockHands(date: date, calendar: TestCalendar.utc, includesSeconds: false).minute, 0.5)
    }

    @MainActor
    func testFaceSelectionWrapsAndDeletionKeepsOneVersion() {
        let app = AppState.preview(settings: AppSettings(clockFaces: [
            FaceConfig(kind: .digital), FaceConfig(kind: .world)
        ]))
        defer { app.stop() }
        let initial = app.faceID
        app.moveFace(by: -1)
        XCTAssertEqual(app.selectedFace.kind, .world)
        XCTAssertEqual(app.settings.lastFaceID, app.faceID)
        app.removeFace(app.faceID)
        XCTAssertEqual(app.faceID, initial)
        app.removeFace(initial)
        XCTAssertEqual(app.settings.clockFaces.count, 1)
    }

    @MainActor
    func testStackEditInvalidatesOnlyTheChangedStackPin() {
        let app = AppState.preview()
        let left = app.settings.stacks[0]
        let right = app.settings.stacks[1]
        app.moveWidget(in: left, by: 1, from: 0)
        app.moveWidget(in: right, by: 1, from: 0)
        app.updateStack(left.id) { $0.widgets.reverse() }
        XCTAssertNil(app.rotations[left.id])
        XCTAssertNotNil(app.rotations[right.id])
    }
}
