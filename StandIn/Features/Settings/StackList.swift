import SwiftUI

struct StackList: View {
    @Environment(AppState.self) private var app
    @State private var slot = 0

    var body: some View {
        VStack(spacing: Metrics.Spacing.small) {
            Picker("Stack", selection: $slot) {
                Text("Left Stack").tag(0)
                Text("Right Stack").tag(1)
            }
            .pickerStyle(.segmented)
            .frame(maxWidth: 320)
            .padding(.horizontal, Metrics.outerMargin)

            if app.settings.stacks.indices.contains(slot) {
                StackOptions(stackID: app.settings.stacks[slot].id)
                    .id(slot)
            }
        }
        .padding(.top, Metrics.Spacing.small)
        .navigationTitle("Widget Stacks")
    }
}
