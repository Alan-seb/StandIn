import SwiftUI

struct StackOptions: View {
    @Environment(AppState.self) private var app
    let stackID: UUID
    let slot: Int

    var body: some View {
        if let stack = currentStack {
            List {
                Section("Widgets") {
                    ForEach(stack.widgets) { widget in
                        Label(widget.displayName, systemImage: widget.systemImage)
                            .deleteDisabled(stack.widgets.count == 1)
                    }
                    .onMove { source, destination in
                        app.updateStack(stackID) { $0.widgets.move(fromOffsets: source, toOffset: destination) }
                    }
                    .onDelete { offsets in
                        app.updateStack(stackID) {
                            guard offsets.count < $0.widgets.count else { return }
                            $0.widgets.remove(atOffsets: offsets)
                        }
                    }

                    Menu {
                        ForEach(WidgetKind.allCases.filter { !stack.widgets.contains($0) }) { widget in
                            Button(widget.displayName, systemImage: widget.systemImage) {
                                app.updateStack(stackID) {
                                    guard !$0.widgets.contains(widget), $0.widgets.count < SettingsLimits.maxWidgetsPerStack else { return }
                                    $0.widgets.append(widget)
                                }
                            }
                        }
                    } label: {
                        Label("Add widget", systemImage: "plus")
                    }
                    .disabled(stack.widgets.count == WidgetKind.allCases.count)
                }

                Section("Appearance") {
                    AccentPicker(selection: Binding(
                        get: { currentStack?.accent ?? .white },
                        set: { value in app.updateStack(stackID) { $0.accent = value } }
                    ))
                    Toggle("Smart rotation", isOn: Binding(
                        get: { currentStack?.autoRotate ?? false },
                        set: { value in app.updateStack(stackID) { $0.autoRotate = value } }
                    ))
                }
            }
            .environment(\.editMode, .constant(.active))
            .navigationTitle(slot == 0 ? "Left stack" : "Right stack")
        }
    }

    private var currentStack: StackConfig? { app.settings.stacks.first { $0.id == stackID } }
}
