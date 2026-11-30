import XCTest
@testable import StandIn

final class RelevanceEngineTests: XCTestCase {
    private let morning = Date.utc("2026-11-29T08:00:00Z")

    func testBothDefaultStacksReactToMockedInputs() {
        let stacks = AppSettings.defaultStacks
        let rotation = WidgetRotation()
        let quiet = WidgetContext(now: morning, calendar: TestCalendar.utc)
        let relevant = WidgetContext(
            now: morning, batteryLevel: 0.19, timerRunning: true, timerRemaining: 120,
            nextEventStart: morning.addingTimeInterval(60 * 60), weatherIsChanging: true,
            calendar: TestCalendar.utc
        )

        XCTAssertEqual(selection(in: stacks[0], rotation: rotation, context: quiet), .date)
        XCTAssertEqual(selection(in: stacks[1], rotation: rotation, context: quiet), .battery)
        XCTAssertEqual(selection(in: stacks[0], rotation: rotation, context: relevant), .calendar)
        XCTAssertEqual(selection(in: stacks[1], rotation: rotation, context: relevant), .timer)
    }

    func testMorningWeatherWinsWhenCalendarEventIsMoreThanAnHourAway() {
        let context = WidgetContext(
            now: morning, nextEventStart: morning.addingTimeInterval(3_601), weatherIsChanging: true,
            calendar: TestCalendar.utc
        )
        let stack = AppSettings.defaultStacks[0]
        XCTAssertEqual(selection(in: stack, rotation: WidgetRotation(), context: context), .weather)
    }

    func testPausedOrExpiredTimerLosesPriority() {
        let stack = AppSettings.defaultStacks[1]
        let paused = WidgetContext(now: morning, timerRemaining: 120)
        let elapsed = WidgetContext(now: morning, timerRunning: true)
        XCTAssertEqual(selection(in: stack, rotation: WidgetRotation(), context: paused), .battery)
        XCTAssertEqual(selection(in: stack, rotation: WidgetRotation(), context: elapsed), .battery)
    }

    func testManualPinExpiresAtTenMinutes() {
        let stack = AppSettings.defaultStacks[0]
        var rotation = WidgetRotation()
        rotation.select(1, at: morning)
        let event = morning.addingTimeInterval(1_200)
        let duringPin = WidgetContext(now: morning.addingTimeInterval(599), nextEventStart: event)
        let expiredPin = WidgetContext(now: morning.addingTimeInterval(600), nextEventStart: event)

        XCTAssertEqual(selection(in: stack, rotation: rotation, context: duringPin), .weather)
        XCTAssertEqual(selection(in: stack, rotation: rotation, context: expiredPin), .calendar)
    }

    func testManualModeKeepsSelectionAfterPinExpires() {
        var stack = AppSettings.defaultStacks[0]
        stack.autoRotate = false
        var rotation = WidgetRotation()
        rotation.select(1, at: morning)
        let later = morning.addingTimeInterval(601)
        let context = WidgetContext(now: later, nextEventStart: later)
        XCTAssertEqual(selection(in: stack, rotation: rotation, context: context), .weather)
    }

    private func selection(in stack: StackConfig, rotation: WidgetRotation, context: WidgetContext) -> WidgetKind {
        let index = rotation.index(in: stack.widgets, context: context, autoRotate: stack.autoRotate, at: context.now)
        return stack.widgets[index]
    }
}
