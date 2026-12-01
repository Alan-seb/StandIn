import SwiftUI

struct PhotosEmptyState: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme

    let chooseAlbums: () -> Void

    var body: some View {
        VStack(spacing: Metrics.Spacing.small) {
            Image(systemName: app.photos.access == .denied ? "lock" : "photo.on.rectangle")
                .font(Typography.widgetIcon)
                .foregroundStyle(theme.secondary)
                .accessibilityHidden(true)
            Text(title)
                .font(Typography.title)
                .foregroundStyle(theme.ink)
                .accessibilityAddTraits(.isHeader)

            if app.photos.status == .loading {
                ProgressView()
                    .tint(theme.accent)
                    .accessibilityLabel("Loading photos")
            } else {
                Text(message)
                    .font(Typography.widgetSecondary)
                    .foregroundStyle(theme.secondary)
                if app.photos.access == .denied {
                    InstrumentButton("Open Settings") { app.openPermissionSettings() }
                } else {
                    InstrumentButton(app.photos.access == .limited ? "Allowed Photos" : "Choose albums",
                                     style: .accent, action: chooseAlbums)
                }
            }
        }
        .multilineTextAlignment(.center)
        .padding(Metrics.outerMargin)
        .environment(\.theme, .resolved(appearance: theme.appearance, accent: .orange))
    }

    private var title: String {
        if app.photos.access == .denied { return "Photo access is off" }
        switch app.photos.status {
        case .chooseAlbums: return "No albums chosen"
        case .empty: return "No photos in the selected albums"
        case .unavailable: return "Photos unavailable"
        case .loading, .showing: return "Loading photos…"
        }
    }

    private var message: String {
        if app.photos.access == .denied { return "Allow StandIn to read your albums in iOS Settings." }
        switch app.photos.status {
        case .chooseAlbums: return "Pick one or more albums to play here, shuffled."
        case .empty: return "Add photos to your albums, or choose different albums."
        case .unavailable: return "These photos couldn’t be loaded."
        case .loading, .showing: return ""
        }
    }
}
