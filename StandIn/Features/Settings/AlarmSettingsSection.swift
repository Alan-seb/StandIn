import SwiftUI

struct AlarmSettingsSection: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme

    var body: some View {
        Section("Alarms & timers") {
            NavigationLink("Manage alarms") { AlarmList().modifier(SettingsDone()) }
            Stepper(
                "Snooze: \(app.settings.snoozeMinutes) min", value: snooze, in: SettingsLimits.snoozeMinutes
            )
            Toggle("Music controls", isOn: Binding(
                get: { app.settings.musicControlsEnabled },
                set: { enabled in
                    app.updateSettings { $0.musicControlsEnabled = enabled }
                    if enabled { Task { await app.nowPlaying.requestAccess() } }
                }
            ))
            Toggle("Now Playing widget", isOn: musicWidget)
                .disabled(!hasWidget && !hasSpace)
            Toggle("Now Playing takeover", isOn: musicTakeover)
            if app.nowPlaying.access == .denied && (hasWidget || app.settings.nowPlayingTakeover || app.settings.musicControlsEnabled) {
                Button("Allow Music access in Settings") { app.openPermissionSettings() }
            }
        }
        .listRowBackground(theme.rowFill)
    }

    private var hasWidget: Bool { app.settings.stacks.contains { $0.widgets.contains(.nowPlaying) } }
    private var hasSpace: Bool { app.settings.stacks.contains { $0.widgets.count < SettingsLimits.maxWidgetsPerStack } }

    private var snooze: Binding<Int> {
        Binding(
            get: { app.settings.snoozeMinutes },
            set: { minutes in app.updateSettings { $0.snoozeMinutes = minutes } }
        )
    }

    private var musicWidget: Binding<Bool> {
        Binding(
            get: { hasWidget },
            set: { enabled in
                app.updateSettings { settings in
                    if enabled {
                        if let index = settings.stacks.indices.last(where: {
                            settings.stacks[$0].widgets.count < SettingsLimits.maxWidgetsPerStack
                        }) {
                            settings.stacks[index].widgets.append(.nowPlaying)
                        }
                    } else {
                        for index in settings.stacks.indices {
                            settings.stacks[index].widgets.removeAll { $0 == .nowPlaying }
                        }
                    }
                }
                if enabled { Task { await app.nowPlaying.requestAccess() } }
            }
        )
    }

    private var musicTakeover: Binding<Bool> {
        Binding(
            get: { app.settings.nowPlayingTakeover },
            set: { enabled in
                app.updateSettings { $0.nowPlayingTakeover = enabled }
                if enabled { Task { await app.nowPlaying.requestAccess() } }
            }
        )
    }
}
