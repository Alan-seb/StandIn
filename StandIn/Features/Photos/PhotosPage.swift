import SwiftUI

struct PhotosPage: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme
    @Environment(\.displayScale) private var displayScale

    let chooseAlbums: () -> Void

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            ZStack {
                theme.background
                if app.photosAreVisible, app.photos.frame != nil {
                    PhotoSlideshow(size: size)
                } else if app.photosAreVisible {
                    PhotosEmptyState(chooseAlbums: chooseAlbums)
                }
            }
            .frame(width: size.width, height: size.height)
            .clipped()
            .onChange(of: size, initial: true) { _, size in
                updateTargetSize(size)
            }
            .onChange(of: displayScale) { _, _ in updateTargetSize(size) }
        }
    }

    private func updateTargetSize(_ size: CGSize) {
        app.photos.setTargetSize(CGSize(width: size.width * displayScale, height: size.height * displayScale))
    }
}

#if DEBUG
#Preview("Photos") {
    RootView()
        .environment(AppState.preview(settings: AppSettings(
            photoAlbumIds: [PreviewPhotoService.album.id], lastPage: SettingsLimits.photosPage, showsPhotoTime: true
        )))
}
#endif
