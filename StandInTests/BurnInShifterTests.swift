import XCTest
@testable import StandIn

final class BurnInShifterTests: XCTestCase {
    func testOffsetIsStableWithinAThreeMinuteBucket() {
        let base = Date(timeIntervalSinceReferenceDate: 0)

        let first = BurnInShifter.offset(at: base)
        let almostDone = BurnInShifter.offset(at: base.addingTimeInterval(BurnInShifter.interval - 1))

        XCTAssertEqual(first, almostDone)
    }

    func testOffsetChangesBetweenBuckets() {
        let base = Date(timeIntervalSinceReferenceDate: 0)

        let first = BurnInShifter.offset(at: base)
        let next = BurnInShifter.offset(at: base.addingTimeInterval(BurnInShifter.interval))

        XCTAssertNotEqual(first, next)
    }

    func testOffsetStaysInsideTheShiftRange() {
        let base = Date(timeIntervalSinceReferenceDate: 0)

        for step in 0..<200 {
            let offset = BurnInShifter.offset(at: base.addingTimeInterval(Double(step) * BurnInShifter.interval))
            XCTAssertLessThanOrEqual(abs(offset.width), Metrics.pixelShiftRange)
            XCTAssertLessThanOrEqual(abs(offset.height), Metrics.pixelShiftRange)
        }
    }

    func testOffsetIsDeterministic() {
        let date = Date.utc("2024-06-21T12:34:56Z")

        XCTAssertEqual(BurnInShifter.offset(at: date), BurnInShifter.offset(at: date))
    }
}
