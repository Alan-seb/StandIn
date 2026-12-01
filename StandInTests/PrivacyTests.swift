import SwiftUI
import XCTest
@testable import StandIn

@MainActor
final class PrivacyTests: XCTestCase {
    func testProtectedPagesLockAgainAfterBackgrounding() async {
        let app = AppState.preview(settings: AppSettings(requireFaceID: true, lastPage: SettingsLimits.widgetPage))
        app.start()
        defer { app.stop() }
        XCTAssertTrue(app.privateContentIsLocked)
        XCTAssertFalse(app.widgetsAreVisible)

        let authenticated = await app.unlockPrivateContent()
        XCTAssertTrue(authenticated)
        XCTAssertTrue(app.widgetsAreVisible)

        app.scenePhaseChanged(.background)
        app.scenePhaseChanged(.active)
        XCTAssertTrue(app.privateContentIsLocked)
        XCTAssertFalse(app.widgetsAreVisible)
    }

    func testAccelerometerRejectsInitialAndSmallChanges() {
        var detector = MotionWakeDetector()
        XCTAssertFalse(detector.register(x: 0, y: 0, z: 1))
        XCTAssertFalse(detector.register(x: 0.02, y: 0, z: 1.02))
        XCTAssertTrue(detector.register(x: 0.60, y: 0, z: 0.80))
        XCTAssertFalse(detector.register(x: 0.61, y: 0, z: 0.80))
    }
}

