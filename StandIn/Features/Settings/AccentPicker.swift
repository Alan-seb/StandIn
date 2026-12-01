import SwiftUI

struct AccentPicker: View {
    @Environment(\.theme) private var theme
    @Binding var selection: ColorToken

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Metrics.Spacing.tight) {
            ForEach(ColorToken.allCases) { token in
                Button {
                    selection = token
                } label: {
                    Circle()
                        .fill(theme.isNight ? theme.accent : token.color)
                        .frame(width: Metrics.swatchSize, height: Metrics.swatchSize)
                        .overlay {
                            if theme.isNight {
                                Circle().strokeBorder(theme.accentFill, lineWidth: Metrics.hairline)
                            }
                            if selection == token {
                                Circle().stroke(theme.primary, lineWidth: Metrics.swatchRing)
                                    .padding(-Metrics.Spacing.tight)
                            }
                        }
                        .frame(minWidth: Metrics.minTouchTarget, minHeight: Metrics.minTouchTarget)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(token.displayName)
                .accessibilityAddTraits(selection == token ? .isSelected : [])
            }
            }
        }
        .scrollIndicators(.hidden)
    }
}
