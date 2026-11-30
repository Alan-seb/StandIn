import SwiftUI

struct FaceOptions: View {
    @Environment(AppState.self) private var app
    @Environment(\.dismiss) private var dismiss
    let faceID: UUID

    var body: some View {
        if let face = app.settings.clockFaces.first(where: { $0.id == faceID }) {
            Form {
                Section("Version") {
                    TextField("Name", text: binding(\.name, fallback: face.name))
                    if faceID != app.faceID {
                        Button("Use this face") { app.selectFace(faceID) }
                    }
                    AccentPicker(selection: binding(\.color, fallback: face.color))
                }

                Section("Options") {
                    if face.kind != .analog {
                        Picker("Hour format", selection: binding(\.use24Hour, fallback: face.use24Hour)) {
                            Text("System").tag(Bool?.none)
                            Text("12-hour").tag(Bool?.some(false))
                            Text("24-hour").tag(Bool?.some(true))
                        }
                    }
                    if face.kind == .digital || face.kind == .analog {
                        Toggle("Show seconds", isOn: binding(\.showSeconds, fallback: face.showSeconds))
                        Toggle("Show date", isOn: binding(\.showDate, fallback: face.showDate))
                    }
                    if face.kind == .analog {
                        Toggle("Show numerals", isOn: Binding(
                            get: { currentFace?.analogNumerals ?? true },
                            set: { value in app.updateFace(faceID) { $0.analogNumerals = value } }
                        ))
                    }
                    if face.kind == .world {
                        NavigationLink("Cities") { WorldCityPicker(faceID: faceID) }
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

                Section("Complications") {
                    ForEach(Complication.allCases) { complication in
                        Toggle(complication.displayName, isOn: Binding(
                            get: { currentFace?.complications.contains(complication) == true },
                            set: { enabled in app.updateFace(faceID) { config in
                                config.complications.removeAll { $0 == complication }
                                if enabled { config.complications.append(complication) }
                            } }
                        ))
                    }
                }

                Section {
                    Button("Duplicate version") { app.addFace(face.duplicated()) }
                        .disabled(app.settings.clockFaces.count >= SettingsLimits.maxClockFaces)
                    Button("Delete version", role: .destructive) {
                        app.removeFace(faceID)
                        dismiss()
                    }
                    .disabled(app.settings.clockFaces.count == 1)
                }
            }
            .navigationTitle(face.kind.displayName)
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
