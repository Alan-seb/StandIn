import XCTest
@testable import StandIn

final class AppSettingsTests: XCTestCase {
    func testStandardSettingsAreNormalized() {
        let settings = AppSettings.standard

        XCTAssertEqual(settings.version, AppSettings.schemaVersion)
        XCTAssertEqual(settings.clockFaces.count, 5)
        XCTAssertEqual(Set(settings.clockFaces.map(\.kind)), Set(FaceKind.allCases))
        XCTAssertEqual(settings.stacks.count, 2)
        XCTAssertTrue(settings.stacks.allSatisfy { !$0.widgets.isEmpty })
        XCTAssertNotNil(settings.lastFaceID)
        XCTAssertEqual(settings.lastPage, SettingsLimits.defaultPage)
    }

    func testNormalizationRepairsBrokenValues() {
        var broken = AppSettings.standard
        broken.clockFaces = []
        broken.stacks = []
        broken.batteryGuardPercent = 99
        broken.dimAfterSeconds = 0
        broken.lastPage = 42
        broken.snoozeMinutes = 0
        broken.photoIntervalSeconds = 1
        broken.lastFaceID = UUID()

        let fixed = broken.normalized()

        XCTAssertEqual(fixed.clockFaces.count, 5)
        XCTAssertEqual(fixed.stacks.count, 2)
        XCTAssertEqual(fixed.batteryGuardPercent, SettingsLimits.batteryGuard.upperBound)
        XCTAssertEqual(fixed.dimAfterSeconds, SettingsLimits.dimAfterSeconds.lowerBound)
        XCTAssertEqual(fixed.lastPage, SettingsLimits.pageCount - 1)
        XCTAssertEqual(fixed.snoozeMinutes, SettingsLimits.snoozeMinutes.lowerBound)
        XCTAssertEqual(fixed.photoIntervalSeconds, SettingsLimits.photoIntervalSeconds.lowerBound)
        XCTAssertEqual(fixed.lastFaceID, fixed.clockFaces.first?.id)
    }

    func testNormalizationKeepsValidLastFace() {
        var settings = AppSettings.standard
        let faceID = settings.clockFaces[2].id
        settings.lastFaceID = faceID

        XCTAssertEqual(settings.normalized().lastFaceID, faceID)
    }

    func testNormalizationFillsEmptyStackWithDefaults() {
        var settings = AppSettings.standard
        settings.stacks[1].widgets = []

        let fixed = settings.normalized()

        XCTAssertEqual(fixed.stacks[1].widgets, AppSettings.defaultStacks[1].widgets)
    }

    func testJSONRoundTripPreservesValues() throws {
        var settings = AppSettings.standard
        settings.batteryGuardPercent = 35
        settings.autoOffMinutes = 240
        settings.nightSchedule = NightSchedule(mode: .fixed, startMinutes: 21 * 60 + 30, endMinutes: 6 * 60)
        settings.lastFaceID = settings.clockFaces[2].id
        settings.lastPage = 1
        settings.clockFaces[0].color = .cyan
        settings.clockFaces[0].showSeconds = true

        let data = try JSONEncoder().encode(settings)
        let decoded = try JSONDecoder().decode(AppSettings.self, from: data)

        XCTAssertEqual(decoded, settings)
    }

    func testPreferredBrightnessDefaultsToFollowingTheSystem() {
        XCTAssertNil(AppSettings.standard.preferredBrightness)
    }

    func testNormalizationClampsPreferredBrightness() {
        var tooBright = AppSettings.standard
        tooBright.preferredBrightness = 2.4
        XCTAssertEqual(tooBright.normalized().preferredBrightness, SettingsLimits.brightness.upperBound)

        var tooDim = AppSettings.standard
        tooDim.preferredBrightness = 0
        XCTAssertEqual(tooDim.normalized().preferredBrightness, SettingsLimits.brightness.lowerBound)
    }

    func testPreferredBrightnessSurvivesRoundTripAndAbsence() throws {
        var settings = AppSettings.standard
        settings.preferredBrightness = 0.42

        let data = try JSONEncoder().encode(settings)
        let decoded = try JSONDecoder().decode(AppSettings.self, from: data)
        XCTAssertEqual(decoded.preferredBrightness, 0.42)

        let legacy = try JSONDecoder().decode(AppSettings.self, from: Data(#"{"batteryGuardPercent":15}"#.utf8))
        XCTAssertNil(legacy.preferredBrightness, "Older files follow system brightness")
    }

    func testDecodingPartialJSONFallsBackToDefaults() throws {
        let json = #"{"batteryGuardPercent":15}"#
        let decoded = try JSONDecoder().decode(AppSettings.self, from: Data(json.utf8))

        XCTAssertEqual(decoded.batteryGuardPercent, 15)
        XCTAssertEqual(decoded.stacks.count, 2)
        XCTAssertEqual(decoded.clockFaces.count, 5)
        XCTAssertEqual(decoded.photoIntervalSeconds, 30)
        XCTAssertFalse(decoded.showsPhotoTime)
    }
}
