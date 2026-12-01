import SwiftUI

struct WelcomeView: View {
    @Environment(\.theme) private var theme
    private var welcomeTheme: Theme { .resolved(appearance: theme.appearance, accent: .orange) }
    @State private var index = 0
    let onFinish: () -> Void

    private let steps = [
        (title: "Your iPhone, as a desk clock", detail: "StandIn shows the time, widgets and photos while it’s open. Read them from across the room, even unplugged."),
        (title: "Prop it sideways, keep it dim", detail: "Stand the phone in landscape. Turn brightness low. StandIn dims itself and turns red-only at night."),
        (title: "Open on unplug (optional)", detail: "A Charger Is Disconnected shortcut can open StandIn when you unplug the phone. iOS may ask you to unlock.")
    ]

    var body: some View {
        VStack(spacing: Metrics.Spacing.medium) {
            HStack {
                Spacer()
                DisplayButton("Skip", action: onFinish)
                    .foregroundStyle(welcomeTheme.accent)
            }

            ViewThatFits(in: .vertical) {
                introduction
                ScrollView { introduction }
            }
            .frame(maxHeight: .infinity)

            ZStack(alignment: .trailing) {
                HStack(spacing: Metrics.pageDotSpacing) {
                    ForEach(steps.indices, id: \.self) { step in
                        Circle()
                            .fill(theme.primary.opacity(step == index ? Theme.Opacity.pageDotActive : Theme.Opacity.pageDotInactive))
                            .frame(width: Metrics.pageDotSize, height: Metrics.pageDotSize)
                    }
                }
                .frame(maxWidth: .infinity)
                .accessibilityHidden(true)

                HStack(spacing: Metrics.Spacing.small) {
                    if index == steps.count - 1 {
                        InstrumentButton("Set Up Later", action: onFinish)
                    }
                    InstrumentButton(index == steps.count - 1 ? "Start StandIn" : "Continue", style: .accent) {
                        if index == steps.count - 1 { onFinish() } else { index += 1 }
                    }
                }
            }
        }
        .foregroundStyle(theme.isNight ? theme.primary : Theme.Palette.white)
        .padding(.horizontal, Metrics.outerMargin)
        .padding(.vertical, Metrics.Spacing.small)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .environment(\.theme, welcomeTheme)
    }

    private var introduction: some View {
        HStack(spacing: Metrics.Spacing.large) {
            VStack(alignment: .leading, spacing: Metrics.Spacing.small) {
                Text("\(index + 1) of \(steps.count)")
                    .font(Typography.widgetCaption)
                    .foregroundStyle(welcomeTheme.accent)
                Text(steps[index].title)
                    .font(Typography.title)
                    .accessibilityAddTraits(.isHeader)
                Text(steps[index].detail)
                    .font(Typography.widgetSecondary)
                    .foregroundStyle(theme.secondary)
                if index == steps.count - 1 {
                    Text("Photos, Calendar and Location access are requested when you first use them.")
                        .font(Typography.widgetCaption)
                        .foregroundStyle(theme.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            WelcomeArtwork(step: index)
                .frame(maxWidth: .infinity)
            .accessibilityHidden(true)
        }
        .padding(.horizontal, Metrics.Spacing.large)
    }
}
