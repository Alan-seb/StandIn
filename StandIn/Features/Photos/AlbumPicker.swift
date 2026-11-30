import SwiftUI

struct AlbumPicker: View {
    @Environment(AppState.self) private var app
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        List {
            switch app.photos.access {
            case .notDetermined:
                Button("Allow photos access") {
                    Task { await app.photos.requestAccess() }
                }
            case .denied:
                Section {
                    Button("Open Settings") { app.openPermissionSettings() }
                } footer: {
                    Text("Allow Photos access to choose albums for your slideshow.")
                }
            case .limited, .full:
                ForEach(app.photos.albums) { album in
                    let selected = app.settings.photoAlbumIds.contains(album.id)
                    Button {
                        toggle(album.id)
                    } label: {
                        HStack {
                            Text(album.title)
                            Spacer()
                            if selected {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
                if app.photos.access == .limited {
                    Section {
                        Button("Manage access in Settings") { app.openPermissionSettings() }
                    } footer: {
                        Text("Allowed Photos contains the photos you shared with StandIn. Full access makes your other albums available.")
                    }
                }
            }
        }
        .navigationTitle("Photo albums")
        .onAppear { app.photos.setBrowsingAlbums(true) }
        .onDisappear { app.photos.setBrowsingAlbums(false) }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { app.photos.refreshAlbums() }
        }
    }

    private func toggle(_ id: String) {
        app.updateSettings {
            if $0.photoAlbumIds.contains(id) {
                $0.photoAlbumIds.removeAll { $0 == id }
            } else {
                $0.photoAlbumIds.append(id)
            }
        }
    }
}
