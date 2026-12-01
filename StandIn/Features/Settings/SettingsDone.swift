import SwiftUI

private struct SettingsSheetDoneKey: EnvironmentKey {
    static let defaultValue: (() -> Void)? = nil
}

extension EnvironmentValues {
    var settingsSheetDone: (() -> Void)? {
        get { self[SettingsSheetDoneKey.self] }
        set { self[SettingsSheetDoneKey.self] = newValue }
    }
}

/// The same Done action closes the sheet from a direct editor or a nested settings page.
struct SettingsDone: ViewModifier {
    @Environment(\.settingsSheetDone) private var done
    @Environment(\.theme) private var theme

    func body(content: Content) -> some View {
        content
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(theme.background, for: .navigationBar)
            .toolbar {
                if let done {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done", action: done)
                    }
                }
            }
    }
}
