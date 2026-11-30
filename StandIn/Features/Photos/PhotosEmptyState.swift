import SwiftUI

struct PhotosEmptyState: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme

    let chooseAlbums: () -> Void

    var body: some View {
        VStack(spacing: Metrics.Spacing.medium) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(Typography.widgetIcon)
                .foregroundStyle(theme.secondary)
                .accessibilityHidden(true)
            Text("Photos")
                .font(Typography.title)
                .foregroundStyle(theme.primary)
                .accessibilityAddTraits(.isHeader)

            if app.photos.status == .loading {
                ProgressView("Loading photos…")
                    .tint(theme.accent)
            } else {
                Text(message)
                    .font(Typography.widgetSecondary)
                    .foregroundStyle(theme.secondary)
                Button("Choose albums in Settings", action: chooseAlbums)
                    .font(Typography.widgetSecondary)
                    .foregroundStyle(theme.accent)
                    .frame(minHeight: Metrics.minTouchTarget)
            }
        }
        .multilineTextAlignment(.center)
        .padding(Metrics.outerMargin)
    }

    private var message: String {
        if app.photos.access == .denied { return "Photos access is off." }
        switch app.photos.status {
        case .chooseAlbums: return "Choose what to show in your slideshow."
        case .loading, .showing: return "Loading photos…"
        case .empty: return "There are no accessible photos in the selected albums."
        case .unavailable: return "These photos couldn’t be loaded."
        }
    }
}
