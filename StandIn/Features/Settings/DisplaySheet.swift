import SwiftUI

enum SettingsDestination: String, Identifiable {
    case display, photoAlbums, faces, stacks

    var isEditor: Bool { self == .faces || self == .stacks }
    var id: Self { self }
}

/// Display settings, the only sheet in the app (DESIGN §14/§17).
///
/// Local overrides belong to the current face; global power options apply to the
/// whole display.
struct DisplaySheet: View {
    @Environment(AppState.self) private var app
    @Environment(\.dismiss) private var dismiss
    private var sheetTheme: Theme { .resolved(appearance: app.theme.appearance, accent: .orange) }
    var destination: SettingsDestination = .display

    var body: some View {
        NavigationStack {
            Group {
                switch destination {
                case .display:
                    Form {
                        DisplaySection()
                        PowerSection()
                        PhotoSettingsSection()
                        AlarmSettingsSection()
                        PrivacySection()
                        Section("Shortcuts") {
                            NavigationLink("Open on Charger Disconnect") { ShortcutHelp().modifier(SettingsDone()) }
                        }
                        .listRowBackground(sheetTheme.rowFill)
                    }
                    .navigationTitle("Settings")
                case .photoAlbums:
                    AlbumPicker()
                case .faces:
                    FaceList()
                case .stacks:
                    StackList()
                }
            }
            .scrollContentBackground(.hidden)
            .background(sheetTheme.background)
            .foregroundStyle(sheetTheme.primary)
            .modifier(SettingsDone())
        }
        .modifier(EditTimeout(enabled: destination.isEditor))
        .presentationBackground(sheetTheme.background)
        .environment(\.settingsSheetDone, { dismiss() })
        .environment(\.theme, sheetTheme)
        .tint(sheetTheme.accent)
        .preferredColorScheme(.dark)
        .colorMultiply(sheetTheme.isNight ? Theme.nightTint : .white)
    }
}

#if DEBUG
#Preview("Display sheet") {
    DisplaySheet()
        .environment(AppState.preview())
}
#endif
