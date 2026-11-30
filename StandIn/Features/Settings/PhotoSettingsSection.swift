import SwiftUI

struct PhotoSettingsSection: View {
    @Environment(AppState.self) private var app

    var body: some View {
        Section("Photos") {
            NavigationLink("Choose albums") { AlbumPicker() }
            Picker("Slide interval", selection: interval) {
                ForEach(intervalOptions, id: \.self) { seconds in
                    let duration = Duration.seconds(seconds)
                    Text(duration.formatted(.units(allowed: [.minutes, .seconds], width: .abbreviated)))
                        .tag(seconds)
                }
            }
            Toggle("Show time on photos", isOn: showsTime)
        }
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
