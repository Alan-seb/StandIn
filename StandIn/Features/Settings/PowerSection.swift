import SwiftUI

/// Battery Guard, Auto-Off, dimming and Night mode (DESIGN §17).
struct PowerSection: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme

    var body: some View {
        Section {
            Stepper(value: batteryGuardBinding, in: SettingsLimits.batteryGuard, step: 5) {
                LabeledContent("Battery Guard", value: "\(app.settings.batteryGuardPercent)%")
            }
            Text("At or below this level StandIn warns for 30 seconds, then sleeps. Charging suspends the guard.")
                .font(Typography.footnote)
                .foregroundStyle(theme.secondary)

            Picker("Auto-Off", selection: autoOffBinding) {
                Text("Off").tag(Int?.none)
                ForEach(SettingsLimits.autoOffOptions, id: \.self) { minutes in
                    Text(Self.durationLabel(minutes: minutes)).tag(Int?.some(minutes))
                }
            }

            Picker("Dim after", selection: dimAfterBinding) {
                ForEach(SettingsLimits.dimAfterOptions, id: \.self) { seconds in
                    Text(Self.durationLabel(seconds: seconds)).tag(seconds)
                }
            }
        } header: {
            Text("Power")
        } footer: {
            if app.power.isLowPowerMode {
                Text("Low Power Mode is on: brightness is capped and seconds are hidden.")
            }
        }

        Section("Night mode") {
            Picker("Night mode", selection: nightModeBinding) {
                ForEach(NightSchedule.Mode.allCases) { mode in
                    Text(mode.displayName).tag(mode)
                }
            }

            if app.settings.nightSchedule.mode == .fixed {
                timeRow(title: "Starts", minutes: startMinutesBinding)
                timeRow(title: "Ends", minutes: endMinutesBinding)
            }

            if app.settings.nightSchedule.mode == .sunsetSunrise {
                Text(!app.hasLocation
                     ? "Using 22:00–07:00 until a location is available."
                     : "Sunrise and sunset are computed on-device from your current location.")
                    .font(Typography.footnote)
                    .foregroundStyle(theme.secondary)
                if !app.hasLocation {
                    Button("Enable location") {
                        if app.isLocationDenied {
                            app.openPermissionSettings()
                        } else {
                            app.enableSolarLocation()
                        }
                    }
                }
            }

            if app.settings.nightSchedule.mode != .off || app.power.nightOverride != nil {
                Slider(value: nightBrightnessBinding, in: SettingsLimits.nightBrightness) {
                    Text("Night brightness")
                }
                .accessibilityLabel("Night brightness")
            }
            if app.power.nightOverride != nil {
                Button("Return to Night schedule") { app.power.clearNightOverride() }
            }
            Toggle("Pixel shift", isOn: pixelShiftBinding)
        }
    }

    // MARK: - Bindings

    private var batteryGuardBinding: Binding<Int> {
        Binding(
            get: { app.settings.batteryGuardPercent },
            set: { value in app.updateSettings { $0.batteryGuardPercent = value } }
        )
    }

    private var autoOffBinding: Binding<Int?> {
        Binding(
            get: { app.settings.autoOffMinutes },
            set: { value in app.updateSettings { $0.autoOffMinutes = value } }
        )
    }

    private var dimAfterBinding: Binding<Int> {
        Binding(
            get: { app.settings.dimAfterSeconds },
            set: { value in app.updateSettings { $0.dimAfterSeconds = value } }
        )
    }

    private var nightModeBinding: Binding<NightSchedule.Mode> {
        Binding(
            get: { app.settings.nightSchedule.mode },
            set: { mode in app.updateSettings { $0.nightSchedule.mode = mode } }
        )
    }

    private var startMinutesBinding: Binding<Int> {
        Binding(
            get: { app.settings.nightSchedule.startMinutes },
            set: { value in app.updateSettings { $0.nightSchedule.startMinutes = value } }
        )
    }

    private var endMinutesBinding: Binding<Int> {
        Binding(
            get: { app.settings.nightSchedule.endMinutes },
            set: { value in app.updateSettings { $0.nightSchedule.endMinutes = value } }
        )
    }

    private var nightBrightnessBinding: Binding<Double> {
        Binding(
            get: { app.settings.nightBrightness },
            set: { value in app.updateSettings { $0.nightBrightness = value } }
        )
    }

    private var pixelShiftBinding: Binding<Bool> {
        Binding(
            get: { app.settings.pixelShiftEnabled },
            set: { value in app.updateSettings { $0.pixelShiftEnabled = value } }
        )
    }

    // MARK: - Formatting

    private func timeRow(title: String, minutes: Binding<Int>) -> some View {
        DatePicker(
            title,
            selection: dateBinding(for: minutes),
            displayedComponents: .hourAndMinute
        )
    }

    /// Night windows are stored as minutes after midnight, so anchor them to a
    /// reference day and keep only the time components.
    private func dateBinding(for minutes: Binding<Int>) -> Binding<Date> {
        Binding(
            get: {
                let start = Calendar.current.startOfDay(for: Date())
                return start.addingTimeInterval(Double(minutes.wrappedValue) * 60)
            },
            set: { date in
                let components = Calendar.current.dateComponents([.hour, .minute], from: date)
                minutes.wrappedValue = (components.hour ?? 0) * 60 + (components.minute ?? 0)
            }
        )
    }

    private static func durationLabel(seconds: Int) -> String {
        if seconds < 60 { return "\(seconds) s" }
        return durationLabel(minutes: seconds / 60)
    }

    private static func durationLabel(minutes: Int) -> String {
        if minutes < 60 { return "\(minutes) min" }
        let hours = Double(minutes) / 60
        if hours == hours.rounded() { return "\(Int(hours)) h" }
        return String(format: "%.1f h", hours)
    }
}
