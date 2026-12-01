import SwiftUI

struct FaceList: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme
    @State private var selection: UUID?

    var body: some View {
        GeometryReader { geometry in
            let column = min(300, geometry.size.width * 0.40)
            HStack(spacing: Metrics.Spacing.small) {
                List {
                    Section("Saved faces") {
                        ForEach(app.settings.clockFaces) { face in
                            faceRow(face, width: min(128, column * 0.42))
                        }
                    }
                    editorActions
                        .listRowBackground(theme.background)
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .frame(width: column)

                FaceOptions(faceID: selectedFace.id)
                    .id(selectedFace.id)
                    .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle("Clock Faces")
    }

    private var selectedFace: FaceConfig {
        app.settings.clockFaces.first { $0.id == selection } ?? app.selectedFace
    }

    private func faceRow(_ face: FaceConfig, width: CGFloat) -> some View {
        Button {
            selection = face.id
        } label: {
            HStack(spacing: Metrics.Spacing.small) {
                FaceThumbnail(face: face, width: width)
                VStack(alignment: .leading, spacing: Metrics.Spacing.tight) {
                    Text(face.name).fontWeight(.semibold).lineLimit(2)
                    if face.id == app.faceID {
                        Label("Active", systemImage: "checkmark")
                            .foregroundStyle(theme.accent)
                            .font(Typography.footnote)
                    } else {
                        Text(face.kind.displayName)
                            .foregroundStyle(theme.rowSecondary)
                            .font(Typography.footnote)
                    }
                }
                Spacer(minLength: 0)
            }
            .frame(minHeight: Metrics.minTouchTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .listRowBackground(face.id == selectedFace.id ? theme.rowFill : theme.background)
        .accessibilityAddTraits(face.id == selectedFace.id ? .isSelected : [])
    }

    private var editorActions: some View {
        HStack(spacing: Metrics.Spacing.small) {
            Menu {
                ForEach(FaceKind.allCases) { kind in
                    Button(kind.displayName, systemImage: kind.systemImage) {
                        let face = FaceConfig(kind: kind, showDate: kind != .world)
                        app.addFace(face, activate: false)
                        selection = face.id
                    }
                }
            } label: {
                Image(systemName: "plus")
                    .frame(width: Metrics.minTouchTarget, height: Metrics.minTouchTarget)
            }
            .accessibilityLabel("Add clock face")
            .disabled(atLimit)

            InstrumentButton("Duplicate face", icon: "plus.square.on.square", style: .plain,
                             diameter: Metrics.minTouchTarget, iconOnly: true) {
                let face = selectedFace.duplicated()
                app.addFace(face, activate: false)
                selection = face.id
            }
            .disabled(atLimit)

            InstrumentButton("Delete face", icon: "trash", style: .plain,
                             diameter: Metrics.minTouchTarget, iconOnly: true) {
                app.removeFace(selectedFace.id)
                selection = app.faceID
            }
            .disabled(app.settings.clockFaces.count <= 1)
        }
    }

    private var atLimit: Bool { app.settings.clockFaces.count >= SettingsLimits.maxClockFaces }
}
