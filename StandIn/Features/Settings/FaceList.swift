import SwiftUI

struct FaceList: View {
    @Environment(AppState.self) private var app

    var body: some View {
        List {
            ForEach(app.settings.clockFaces) { face in
                NavigationLink {
                    FaceOptions(faceID: face.id)
                } label: {
                    HStack {
                        Label(face.name, systemImage: face.kind.systemImage)
                        Spacer()
                        if face.id == app.faceID {
                            Image(systemName: "checkmark")
                                .accessibilityLabel("Selected")
                        }
                    }
                }
            }

            Menu {
                ForEach(FaceKind.allCases) { kind in
                    Button(kind.displayName, systemImage: kind.systemImage) {
                        app.addFace(FaceConfig(kind: kind, showDate: kind == .digital || kind == .analog))
                    }
                }
            } label: {
                Label("Add clock face", systemImage: "plus")
            }
            .disabled(app.settings.clockFaces.count >= SettingsLimits.maxClockFaces)
        }
        .navigationTitle("Clock faces")
    }
}
