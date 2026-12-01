import SwiftUI

struct SmartStack: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let stack: StackConfig
    let side: CGFloat
    let railEdge: HorizontalAlignment

    var body: some View {
        if app.widgetsAreVisible {
            TimelineView(.everyMinute) { timeline in
                stackContent(at: timeline.date)
            }
        } else {
            stackContent(at: .now)
                .accessibilityHidden(true)
        }
    }

    @ViewBuilder
    private func stackContent(at date: Date) -> some View {
        let index = app.widgetIndex(in: stack, at: date)
        if stack.widgets.indices.contains(index) {
            card(index: index, date: date)
        }
    }

    private func card(index: Int, date: Date) -> some View {
        let shape = RoundedRectangle(cornerRadius: Metrics.widgetCornerRadius)
        return WidgetContent(kind: stack.widgets[index], date: date, side: side)
            .id(index)
            .transition(.opacity)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(Metrics.widgetPadding)
            .animation(allowsAnimation ? .easeInOut(duration: Motion.widgetCrossfade) : nil, value: index)
            .frame(width: side, height: side)
            .background(theme.background, in: shape)
            .overlay { shape.strokeBorder(theme.cardBorder, lineWidth: Metrics.hairline).allowsHitTesting(false) }
            .overlay(alignment: Alignment(horizontal: railEdge, vertical: .center)) {
                PositionRail(count: stack.widgets.count, selected: index)
                .alignmentGuide(railEdge) { dimensions in
                    railEdge == .leading ? dimensions.width + Metrics.Spacing.small : -Metrics.Spacing.small
                }
                .accessibilityHidden(true)
                .allowsHitTesting(false)
            }
        .contentShape(shape)
        .simultaneousGesture(
            DragGesture(minimumDistance: Metrics.stackSwipeThreshold)
                .onEnded { value in
                    let offset = value.translation
                    guard app.widgetsAreVisible, abs(offset.height) >= Metrics.stackSwipeThreshold,
                          abs(offset.height) > abs(offset.width) else { return }
                    app.moveWidget(in: stack, by: offset.height < 0 ? 1 : -1, from: index)
                }
        )
        .accessibilityElement(children: .contain)
        .accessibilityValue("Widget \(index + 1) of \(stack.widgets.count)")
        .accessibilityAction(named: Text("Next widget")) {
            app.moveWidget(in: stack, by: 1, from: index)
        }
        .accessibilityAction(named: Text("Previous widget")) {
            app.moveWidget(in: stack, by: -1, from: index)
        }
        .environment(\.theme, .resolved(appearance: theme.appearance, accent: stack.accent))
    }

    private var allowsAnimation: Bool {
        !theme.isNight && !reduceMotion && !app.power.isLowPowerMode
    }
}
