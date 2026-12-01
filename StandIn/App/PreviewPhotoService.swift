#if DEBUG
import UIKit

@MainActor
final class PreviewPhotoService: PhotoServicing {
    static let album = PhotoAlbum(id: "preview", title: "Preview album")
    var onChange: (() -> Void)?
    let access = PhotoLibraryAccess.full

    func requestAccess() async {}
    func albums() -> [PhotoAlbum] { [Self.album] }
    func assetIDs(in albumIDs: [String]) -> [String] {
        albumIDs.contains(Self.album.id) ? ["landscape", "portrait"] : []
    }

    func cancelImageLoad() {}

    func image(for id: String, targetSize: CGSize) async -> UIImage? {
        let name = id == "landscape" ? "DesignLandscape" : "DesignPortrait"
        return UIImage(named: name)
    }
}
#endif
