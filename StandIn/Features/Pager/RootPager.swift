import SwiftUI

/// Page-style tabs keep selection when the landscape viewport changes size.
struct RootPager: View {
    @Environment(AppState.self) private var app
    @State private var displayedPage = SettingsLimits.defaultPage
    let chooseAlbums: () -> Void

    var body: some View {
        TabView(selection: $displayedPage) {
            Group {
                if app.privateContentIsLocked { PrivacyGateView() } else { WidgetsPage() }
            }
            .tag(SettingsLimits.widgetPage)

            Group {
                if app.privateContentIsLocked { PrivacyGateView() } else { PhotosPage(chooseAlbums: chooseAlbums) }
            }
            .tag(SettingsLimits.photosPage)

            ClockPage()
                .tag(SettingsLimits.defaultPage)
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .ignoresSafeArea()
        .accessibilityAction(named: Text("Next display page")) {
            app.selectPage(app.page + 1)
        }
        .accessibilityAction(named: Text("Previous display page")) {
            app.selectPage(app.page - 1)
        }
        .onAppear { displayedPage = app.page }
        .onChange(of: app.page) { _, page in displayedPage = page }
        .onChange(of: displayedPage) { _, page in
            app.pageChanged(to: page)
            if page != app.page { displayedPage = app.page }
        }
    }
}
