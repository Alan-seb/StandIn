import SwiftUI

struct StackOptions: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme
    let stackID: UUID

    var body: some View {
        if let stack = currentStack {
            HStack(spacing: Metrics.Spacing.small) {
                List {
                    Section {
                        ForEach(Array(stack.widgets.enumerated()), id: \.element) { index, widget in
                            row(widget, index: index, count: stack.widgets.count)
                        }
                        .onMove { source, destination in
                            app.updateStack(stackID) { $0.widgets.move(fromOffsets: source, toOffset: destination) }
                        }
                        .listRowBackground(theme.rowFill)
                    } header: {
                        Text("In this stack · \(stack.widgets.count)")
                    } footer: {
                        Text("Swipe up or down on the card to browse. Each stack keeps at least one widget.")
                    }
                }
                .scrollContentBackground(.hidden)

                Form {
                    let available = WidgetKind.allCases.filter { !stack.widgets.contains($0) }
                    if !available.isEmpty && stack.widgets.count < SettingsLimits.maxWidgetsPerStack {
                        Section("Add widget") {
                            ForEach(available) { widget in
                                Button {
                                    add(widget)
                                } label: {
                                    HStack {
                                        Label(widget.displayName, systemImage: widget.systemImage)
                                            .foregroundStyle(theme.ink)
                                        Spacer()
                                        Image(systemName: "plus").foregroundStyle(theme.accent)
                                    }
                                }
                                .listRowBackground(theme.rowFill)
                            }
                        }
                    }
                    Section("Accent") {
                        AccentPicker(selection: Binding(
                            get: { currentStack?.accent ?? .white },
                            set: { value in app.updateStack(stackID) { $0.accent = value } }
                        ))
                        .listRowBackground(theme.rowFill)
                    }
                    Section {
                        Toggle("Smart Rotation", isOn: Binding(
                            get: { currentStack?.autoRotate ?? false },
                            set: { value in app.updateStack(stackID) { $0.autoRotate = value } }
                        ))
                        .listRowBackground(theme.rowFill)
                    } footer: {
                        Text("Surfaces relevant cards. A choice you make stays pinned for 10 minutes.")
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .environment(\.editMode, .constant(.active))
        }
    }

    private func row(_ widget: WidgetKind, index: Int, count: Int) -> some View {
        HStack(spacing: Metrics.Spacing.tight) {
            Button {
                app.updateStack(stackID) { if $0.widgets.count > 1 { $0.widgets.removeAll { $0 == widget } } }
            } label: {
                Image(systemName: "minus.circle.fill")
                    .foregroundStyle(theme.warning)
                    .frame(minWidth: Metrics.minTouchTarget, minHeight: Metrics.minTouchTarget)
            }
            .buttonStyle(.borderless)
            .disabled(count <= 1)
            .accessibilityLabel("Remove \(widget.displayName)")

            Label(widget.displayName, systemImage: widget.systemImage)
                .lineLimit(2)
                .minimumScaleFactor(Metrics.widgetTextScale)
            Spacer(minLength: 0)
            moveButton(widget, offset: -1, enabled: index > 0)
            moveButton(widget, offset: 1, enabled: index < count - 1)
        }
    }

    private func moveButton(_ widget: WidgetKind, offset: Int, enabled: Bool) -> some View {
        Button {
            app.updateStack(stackID) { stack in
                guard let index = stack.widgets.firstIndex(of: widget), stack.widgets.indices.contains(index + offset) else {
                    return
                }
                stack.widgets.swapAt(index, index + offset)
            }
        } label: {
            Image(systemName: offset < 0 ? "chevron.up" : "chevron.down")
                .frame(minWidth: Metrics.minTouchTarget, minHeight: Metrics.minTouchTarget)
        }
        .buttonStyle(.borderless)
        .disabled(!enabled)
        .accessibilityLabel("Move \(widget.displayName) \(offset < 0 ? "up" : "down")")
    }

    private func add(_ widget: WidgetKind) {
        app.updateStack(stackID) {
            guard !$0.widgets.contains(widget), $0.widgets.count < SettingsLimits.maxWidgetsPerStack else { return }
            $0.widgets.append(widget)
        }
    }

    private var currentStack: StackConfig? { app.settings.stacks.first { $0.id == stackID } }
}
