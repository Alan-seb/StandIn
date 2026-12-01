import SwiftUI

/// Brightness and the selected clock face (DESIGN §17).
struct DisplaySection: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme

    private var face: FaceConfig { app.selectedFace }

    var body: some View {
        Section("Display") {
            HStack(spacing: Metrics.Spacing.medium) {
                Image(systemName: "sun.min")
                    .foregroundStyle(theme.secondary)
                Slider(value: brightnessBinding, in: SettingsLimits.brightness)
                    .accessibilityLabel("Display brightness")
                    .accessibilityValue("\(Int(app.preferredBrightnessForSlider * 100)) percent")
                Image(systemName: "sun.max")
                    .foregroundStyle(theme.secondary)
            }
            Button("Follow system brightness") {
                app.updateSettings { $0.preferredBrightness = nil }
            }
            .disabled(app.settings.preferredBrightness == nil)
            NavigationLink {
                FaceList().modifier(EditTimeout(enabled: true)).modifier(SettingsDone())
            } label: {
                LabeledContent { Text("\(app.settings.clockFaces.count) saved").foregroundStyle(theme.rowSecondary) } label: {
                    Label("Clock Faces", systemImage: "clock")
                }
            }
            NavigationLink {
                StackList().modifier(EditTimeout(enabled: true)).modifier(SettingsDone())
            } label: {
                Label("Widget Stacks", systemImage: "square.stack")
            }
            Toggle("Pixel Shift", isOn: Binding(
                get: { app.settings.pixelShiftEnabled },
                set: { enabled in app.updateSettings { $0.pixelShiftEnabled = enabled } }
            ))
        }
        .listRowBackground(theme.rowFill)

        Section("Current Clock Face") {
            AccentPicker(selection: Binding(
                get: { face.color },
                set: { color in app.updateSelectedFace { $0.color = color } }
            ))

            Picker("Hour format", selection: hourFormatBinding) {
                Text("System").tag(Bool?.none)
                Text("12-hour").tag(Bool?.some(false))
                Text("24-hour").tag(Bool?.some(true))
            }
            .pickerStyle(.segmented)
            .accessibilityLabel("Hour format")

            if face.kind == .digital || face.kind == .analog {
                Toggle("Show seconds", isOn: secondsBinding)
                Toggle("Show date", isOn: dateBinding)
            }

            if face.showSeconds && !app.power.showsSeconds {
                Text("Seconds stay paused in Low Power Mode and Night mode to save battery.")
                    .font(Typography.footnote)
                    .foregroundStyle(theme.secondary)
            }
        }
        .listRowBackground(theme.rowFill)
    }

    private var brightnessBinding: Binding<Double> {
        Binding(
            get: { app.preferredBrightnessForSlider },
            set: { app.setPreferredBrightness($0) }
        )
    }

    private var hourFormatBinding: Binding<Bool?> {
        Binding(
            get: { face.use24Hour },
            set: { value in app.updateSelectedFace { $0.use24Hour = value } }
        )
    }

    private var secondsBinding: Binding<Bool> {
        Binding(
            get: { face.showSeconds },
            set: { value in app.updateSelectedFace { $0.showSeconds = value } }
        )
    }

    private var dateBinding: Binding<Bool> {
        Binding(
            get: { face.showDate },
            set: { value in app.updateSelectedFace { $0.showDate = value } }
        )
    }
}
