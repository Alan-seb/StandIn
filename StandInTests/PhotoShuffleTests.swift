import XCTest
@testable import StandIn

final class PhotoShuffleTests: XCTestCase {
    func testEachPassContainsEveryUniquePhotoAndDoesNotRepeatAcrossPasses() throws {
        var shuffle = PhotoShuffle(assetIDs: ["a", "b", "b", "c", "d"])
        var previous: String?
        for _ in 0..<10 {
            var pass: [String] = []
            for _ in 0..<4 {
                let id = try XCTUnwrap(shuffle.nextCandidate())
                XCTAssertNotEqual(id, previous)
                pass.append(id)
                shuffle.didShow(id)
                previous = id
            }
            XCTAssertEqual(Set(pass), ["a", "b", "c", "d"])
        }
    }

    func testEmptySelectionHasNoCandidate() {
        var shuffle = PhotoShuffle(assetIDs: [])
        XCTAssertNil(shuffle.nextCandidate())
    }
}
