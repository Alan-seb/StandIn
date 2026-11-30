import Photos
import UIKit

@MainActor
protocol PhotoServicing: AnyObject {
    var access: PhotoLibraryAccess { get }
    var onChange: (() -> Void)? { get set }
    func requestAccess() async
    func albums() -> [PhotoAlbum]
    func assetIDs(in albumIDs: [String]) -> [String]
    func image(for id: String, targetSize: CGSize) async -> UIImage?
    func cancelImageLoad()
}

@MainActor
final class PhotoService: NSObject, PhotoServicing, PHPhotoLibraryChangeObserver {
    private let manager = PHImageManager.default()
    private var observing = false
    private var activeImageRequest: PhotoImageRequest?
    var onChange: (() -> Void)?

    var access: PhotoLibraryAccess {
        switch PHPhotoLibrary.authorizationStatus(for: .readWrite) {
        case .notDetermined: return .notDetermined
        case .authorized: return .full
        case .limited: return .limited
        default: return .denied
        }
    }

    func requestAccess() async {
        guard access == .notDetermined else { return }
        _ = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
    }

    func albums() -> [PhotoAlbum] {
        guard access.canReadPhotos else { return [] }
        observeChanges()
        if access == .limited {
            return [PhotoAlbum(id: PhotoAlbum.limitedSelectionID, title: "Allowed Photos")]
        }

        let library = PHAssetCollection.fetchAssetCollections(with: .smartAlbum, subtype: .smartAlbumUserLibrary, options: nil)
        let favorites = PHAssetCollection.fetchAssetCollections(with: .smartAlbum, subtype: .smartAlbumFavorites, options: nil)
        let userAlbums = PHAssetCollection.fetchAssetCollections(with: .album, subtype: .any, options: nil)
        var albums: [PhotoAlbum] = []
        for collections in [library, favorites, userAlbums] {
            collections.enumerateObjects { collection, _, _ in
                albums.append(PhotoAlbum(id: collection.localIdentifier, title: collection.localizedTitle ?? "Untitled album"))
            }
        }
        return albums
    }

    func assetIDs(in albumIDs: [String]) -> [String] {
        guard access.canReadPhotos, !albumIDs.isEmpty else { return [] }
        observeChanges()

        let options = PHFetchOptions()
        options.predicate = NSPredicate(format: "mediaType == %d", PHAssetMediaType.image.rawValue)

        var identifiers: [String] = []
        if access == .limited {
            guard albumIDs.contains(PhotoAlbum.limitedSelectionID) else { return [] }
            PHAsset.fetchAssets(with: options).enumerateObjects { asset, _, _ in
                identifiers.append(asset.localIdentifier)
            }
        } else {
            PHAssetCollection.fetchAssetCollections(withLocalIdentifiers: albumIDs, options: nil)
                .enumerateObjects { collection, _, _ in
                    PHAsset.fetchAssets(in: collection, options: options).enumerateObjects { asset, _, _ in
                        identifiers.append(asset.localIdentifier)
                    }
                }
        }
        return identifiers
    }

    func image(for id: String, targetSize: CGSize) async -> UIImage? {
        guard !Task.isCancelled, access.canReadPhotos,
              let asset = PHAsset.fetchAssets(withLocalIdentifiers: [id], options: nil).firstObject else {
            return nil
        }

        let options = PHImageRequestOptions()
        options.deliveryMode = .highQualityFormat
        options.resizeMode = .exact
        options.isNetworkAccessAllowed = true
        cancelImageLoad()
        let request = PhotoImageRequest(manager: manager)
        activeImageRequest = request
        defer {
            if activeImageRequest === request { activeImageRequest = nil }
        }
        let image: UIImage? = await withTaskCancellationHandler {
            await withCheckedContinuation { continuation in
                guard !Task.isCancelled else {
                    continuation.resume(returning: nil)
                    return
                }
                request.continuation = continuation
                request.id = manager.requestImage(for: asset, targetSize: targetSize, contentMode: .aspectFit, options: options) { image, info in
                    let cancelled = info?[PHImageCancelledKey] as? Bool == true
                    let failed = info?[PHImageErrorKey] != nil
                    let degraded = info?[PHImageResultIsDegradedKey] as? Bool == true
                    guard cancelled || failed || !degraded else { return }
                    Task { @MainActor in request.finish(with: cancelled || failed ? nil : image) }
                }
            }
        } onCancel: {
            Task { @MainActor in request.cancel() }
        }

        guard !Task.isCancelled, let image else { return nil }
        return Self.fit(image, within: targetSize)
    }

    func cancelImageLoad() {
        activeImageRequest?.cancel()
        activeImageRequest = nil
    }

    nonisolated func photoLibraryDidChange(_ changeInstance: PHChange) {
        Task { @MainActor [weak self] in self?.onChange?() }
    }

    private func observeChanges() {
        guard !observing else { return }
        observing = true
        PHPhotoLibrary.shared().register(self)
    }

    private static func fit(_ image: UIImage, within target: CGSize) -> UIImage {
        let pixels = CGSize(width: image.size.width * image.scale, height: image.size.height * image.scale)
        guard pixels.width > 0, pixels.height > 0 else { return image }
        let scale = min(target.width / pixels.width, target.height / pixels.height)
        guard scale < 1 else { return image }

        let size = CGSize(width: max(1, floor(pixels.width * scale)), height: max(1, floor(pixels.height * scale)))
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.preferredRange = .standard
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
    }
}

/// Owns the cancellable PhotoKit request and resolves its continuation once.
@MainActor
private final class PhotoImageRequest {
    private let manager: PHImageManager
    var id: PHImageRequestID?
    var continuation: CheckedContinuation<UIImage?, Never>?

    init(manager: PHImageManager) { self.manager = manager }

    func cancel() {
        if let id { manager.cancelImageRequest(id) }
        finish(with: nil)
    }

    func finish(with image: UIImage?) {
        continuation?.resume(returning: image)
        continuation = nil
        id = nil
    }
}
