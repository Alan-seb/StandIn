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
                        Section("Customize") {
                            NavigationLink("Edit widget stacks") { StackList() }
                            NavigationLink("Open when unplugged") { ShortcutHelp() }
                        }
                    }
                    .navigationTitle("Display")
                case .photoAlbums:
                    AlbumPicker()
                case .faces:
                    FaceList()
                case .stacks:
                    StackList()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .modifier(EditTimeout(enabled: destination.isEditor))
        .environment(\.theme, app.theme)
        .tint(app.theme.accent)
        .preferredColorScheme(.dark)
    }
}

#if DEBUG
#Preview("Display sheet") {
    DisplaySheet()
        .environment(AppState.preview())
}
#endif
