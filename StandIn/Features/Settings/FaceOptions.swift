import SwiftUI

struct FaceOptions: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme
    let faceID: UUID

    var body: some View {
        if let face = app.settings.clockFaces.first(where: { $0.id == faceID }) {
            Form {
                Section {
                    ViewThatFits(in: .horizontal) {
                        HStack {
                            FaceThumbnail(face: face, width: 180)
                            useFaceButton
                        }
                        VStack(alignment: .leading) {
                            FaceThumbnail(face: face, width: 150)
                            useFaceButton
                        }
                    }
                    TextField("Name", text: binding(\.name, fallback: face.name))
                }
                .listRowBackground(theme.rowFill)

                Section("Accent") {
                    AccentPicker(selection: binding(\.color, fallback: face.color))
                }
                .listRowBackground(theme.rowFill)

                Section("Time") {
                    if face.kind != .analog {
                        Picker("Hour format", selection: binding(\.use24Hour, fallback: face.use24Hour)) {
                            Text("System").tag(Bool?.none)
                            Text("12-hour").tag(Bool?.some(false))
                            Text("24-hour").tag(Bool?.some(true))
                        }
                        .pickerStyle(.segmented)
                    }
                    if face.kind == .digital || face.kind == .analog {
                        Toggle("Show seconds", isOn: binding(\.showSeconds, fallback: face.showSeconds))
                    }
                    if face.kind == .analog {
                        Toggle("Show numerals", isOn: Binding(
                            get: { currentFace?.analogNumerals ?? true },
                            set: { value in app.updateFace(faceID) { $0.analogNumerals = value } }
                        ))
                        Toggle("Date Window", isOn: Binding(
                            get: { currentFace?.displaysAnalogDateWindow ?? false },
                            set: { value in app.updateFace(faceID) { $0.analogDateWindow = value } }
                        ))
                    }
                    if face.kind == .world {
                        NavigationLink("Cities") { WorldCityPicker(faceID: faceID).modifier(SettingsDone()) }
                    }
                    if face.kind == .float {
                        Picker("Drift speed", selection: Binding(
                            get: { currentFace?.driftSpeed ?? 1 },
                            set: { speed in app.updateFace(faceID) { $0.floatSpeed = speed } }
                        )) {
                            Text("Slow").tag(0.5)
                            Text("Standard").tag(1.0)
                            Text("Fast").tag(2.0)
                        }
                    }
                }
                .listRowBackground(theme.rowFill)

                Section("Complications") {
                    Toggle("Date", isOn: Binding(
                        get: { currentFace.map { $0.showDate || $0.complications.contains(.date) } ?? false },
                        set: { value in app.updateFace(faceID) { config in
                            config.showDate = value
                            config.complications.removeAll { $0 == .date }
                        } }
                    ))
                    Toggle("Next Alarm", isOn: Binding(
                        get: { currentFace?.displaysNextAlarm ?? true },
                        set: { value in app.updateFace(faceID) { $0.showsNextAlarm = value } }
                    ))
                    Toggle("Weather", isOn: Binding(
                        get: { currentFace?.complications.contains(.weather) == true },
                        set: { enabled in app.updateFace(faceID) { config in
                            config.complications.removeAll { $0 == .weather }
                            if enabled { config.complications.append(.weather) }
                        } }
                    ))
                }
                .listRowBackground(theme.rowFill)
            }
            .scrollContentBackground(.hidden)
        }
    }

    @ViewBuilder
    private var useFaceButton: some View {
        if faceID != app.faceID {
            InstrumentButton("Use This Face", style: .accent) { app.selectFace(faceID) }
        }
    }

    private var currentFace: FaceConfig? { app.settings.clockFaces.first { $0.id == faceID } }

    private func binding<Value>(_ keyPath: WritableKeyPath<FaceConfig, Value>, fallback: Value) -> Binding<Value> {
        Binding(
            get: { currentFace?[keyPath: keyPath] ?? fallback },
            set: { value in app.updateFace(faceID) { $0[keyPath: keyPath] = value } }
        )
    }
}
