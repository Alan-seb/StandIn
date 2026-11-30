import Foundation

struct PhotoAlbum: Identifiable, Equatable {
    static let limitedSelectionID = "standin.limited-photos"

    let id: String
    let title: String
}

enum PhotoLibraryAccess: Equatable {
    case notDetermined, full, limited, denied

    var canReadPhotos: Bool { self == .full || self == .limited }
}
