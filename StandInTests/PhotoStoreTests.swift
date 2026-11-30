import UIKit
import XCTest
@testable import StandIn

@MainActor
final class PhotoStoreTests: XCTestCase {
    func testAccessIsRequestedFromThePickerAndLimitedAlbumsAreAvailable() async {
        let service = MockPhotoService()
        service.access = .notDetermined
        let store = PhotoStore(service: service)
        store.setTargetSize(CGSize(width: 960, height: 440))
        store.configure(active: true, albumIDs: ["album"], interval: 30)
        await store.requestAccess()
        XCTAssertEqual(service.accessRequests, 0)

        store.setBrowsingAlbums(true)
        await store.requestAccess()
        XCTAssertEqual(service.accessRequests, 1)
        XCTAssertEqual(store.access, .limited)
        XCTAssertEqual(store.albums.map(\.id), [PhotoAlbum.limitedSelectionID])
        XCTAssertTrue(service.imageRequests.isEmpty)
        store.configure(active: false, albumIDs: ["album"], interval: 30)
    }

    func testDeactivationCancelsLoadAndDiscardsALateImage() async {
        let service = MockPhotoService()
        let started = expectation(description: "Photo load started")
        let cancelled = expectation(description: "Photo load cancelled")
        service.load = {
            started.fulfill()
            do {
                try await Task.sleep(for: .seconds(60))
            } catch {
                cancelled.fulfill()
            }
            return UIImage(systemName: "photo")
        }
        let store = PhotoStore(service: service)
        let pixels = CGSize(width: 960, height: 440)
        store.setTargetSize(pixels)
        store.configure(active: true, albumIDs: ["album"], interval: 30)
        await fulfillment(of: [started], timeout: 2)
        XCTAssertEqual(service.imageRequests.map(\.size), [pixels])

        store.configure(active: false, albumIDs: ["album"], interval: 30)
        await fulfillment(of: [cancelled], timeout: 2)
        XCTAssertNil(store.frame)
        XCTAssertEqual(service.imageRequests.count, 1)
    }

    func testReleasesOldFramesAcrossTwoHoursOfAcceleratedTransitions() async {
        let service = MockPhotoService()
        let finished = expectation(description: "240 slide intervals elapsed")
        let size = CGSize(width: 2_622, height: 1_206)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.preferredRange = .standard
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        let audit = FrameAudit()

        service.load = {
            let image = autoreleasepool {
                renderer.image { context in
                    UIColor.black.setFill()
                    context.fill(CGRect(origin: .zero, size: size))
                }
            }
            audit.received(image)
            return image
        }

        let store = PhotoStore(service: service) { interval in
            audit.elapsedSeconds += interval
            XCTAssertNil(audit.previous, "The previous image should be released when the next is published")
            if audit.elapsedSeconds >= 2 * 60 * 60 {
                finished.fulfill()
                throw CancellationError()
            }
            await Task.yield()
        }
        store.setTargetSize(size)
        store.configure(active: true, albumIDs: ["album"], interval: 30)
        await fulfillment(of: [finished], timeout: 30)
        XCTAssertEqual(service.imageRequests.count, 240)

        store.configure(active: false, albumIDs: ["album"], interval: 30)
        XCTAssertNil(audit.latest)
    }

    func testRevokingAccessClearsTheCurrentFrameAndStopsLoading() async {
        let service = MockPhotoService()
        let loaded = expectation(description: "Photo was loaded")
        service.load = {
            loaded.fulfill()
            return UIImage(systemName: "photo")
        }
        let store = PhotoStore(service: service)
        store.setTargetSize(CGSize(width: 960, height: 440))
        store.configure(active: true, albumIDs: ["album"], interval: 30)
        await fulfillment(of: [loaded], timeout: 2)
        XCTAssertNotNil(store.frame)

        service.access = .denied
        service.onChange?()
        XCTAssertEqual(store.access, .denied)
        XCTAssertNil(store.frame)
        XCTAssertEqual(service.imageRequests.count, 1)
        store.configure(active: false, albumIDs: ["album"], interval: 30)
    }
}

@MainActor
private final class MockPhotoService: PhotoServicing {
    var access = PhotoLibraryAccess.full
    var onChange: (() -> Void)?
    var load: () async -> UIImage? = { nil }
    private(set) var accessRequests = 0
    private(set) var imageRequests: [(id: String, size: CGSize)] = []

    func requestAccess() async {
        accessRequests += 1
        access = .limited
    }

    func albums() -> [PhotoAlbum] {
        access == .limited ? [PhotoAlbum(id: PhotoAlbum.limitedSelectionID, title: "Allowed Photos")] : []
    }

    func assetIDs(in albumIDs: [String]) -> [String] {
        access == .full && albumIDs.contains("album") ? ["first", "second"] : []
    }

    func cancelImageLoad() {}

    func image(for id: String, targetSize: CGSize) async -> UIImage? {
        imageRequests.append((id, targetSize))
        return await load()
    }
}


@MainActor
private final class FrameAudit {
    weak var previous: UIImage?
    weak var latest: UIImage?
    var elapsedSeconds = 0

    func received(_ image: UIImage) {
        previous = latest
        latest = image
    }
}
