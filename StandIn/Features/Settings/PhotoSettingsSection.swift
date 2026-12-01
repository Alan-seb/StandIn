import SwiftUI

struct PhotoSettingsSection: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme

    var body: some View {
        Section("Photos") {
            NavigationLink("Choose albums") { AlbumPicker().modifier(SettingsDone()) }
            Picker("Slide interval", selection: interval) {
                ForEach(intervalOptions, id: \.self) { seconds in
                    let duration = Duration.seconds(seconds)
                    Text(duration.formatted(.units(allowed: [.minutes, .seconds], width: .abbreviated)))
                        .tag(seconds)
                }
            }
            Toggle("Show time on photos", isOn: showsTime)
            Picker("Portrait edges", selection: Binding(
                get: { app.settings.softPortraitEdges },
                set: { value in app.updateSettings { $0.softPortraitEdges = value } }
            )) {
                Text("Soft fill").tag(true)
                Text("Black").tag(false)
            }
        }
        .listRowBackground(theme.rowFill)
    }

    private var intervalOptions: [Int] {
        Set(SettingsLimits.photoIntervalOptions + [app.settings.photoIntervalSeconds]).sorted()
    }

    private var interval: Binding<Int> {
        Binding(
            get: { app.settings.photoIntervalSeconds },
            set: { seconds in app.updateSettings { $0.photoIntervalSeconds = seconds } }
        )
    }

    private var showsTime: Binding<Bool> {
        Binding(
            get: { app.settings.showsPhotoTime },
            set: { enabled in app.updateSettings { $0.showsPhotoTime = enabled } }
        )
    }
}
