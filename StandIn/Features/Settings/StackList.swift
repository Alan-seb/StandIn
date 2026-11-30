import SwiftUI

struct StackList: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        List {
            ForEach(app.settings.stacks.indices, id: \.self) { index in
                let stack = app.settings.stacks[index]
                NavigationLink {
                    StackOptions(stackID: stack.id, slot: index)
                } label: {
                    HStack {
                        Label(index == 0 ? "Left stack" : "Right stack", systemImage: "square.stack")
                        Spacer()
                        Text("\(stack.widgets.count) widgets")
                            .foregroundStyle(theme.secondary)
                    }
                    .padding(Metrics.Spacing.small)
                    .overlay {
                        let outline = RoundedRectangle(cornerRadius: Metrics.Spacing.small)
                            .strokeBorder(theme.cardBorder, lineWidth: Metrics.swatchRing)
                        if reduceMotion || theme.isNight || app.power.isLowPowerMode {
                            outline
                        } else {
                            outline.phaseAnimator([false, true]) { shape, faint in
                                shape.opacity(faint ? Theme.Opacity.alarmPulseDim : 1)
                            } animation: { _ in .easeInOut(duration: Motion.alarmPulseHalfPeriod) }
                        }
                    }
                }
            }
        }
        .navigationTitle("Widget stacks")
    }
}
