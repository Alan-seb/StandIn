import SwiftUI

struct PhotoSlideshow: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let size: CGSize

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            ZStack {
                if let frame = app.photos.frame {
                    PhotoSlide(image: frame.image, size: size)
                        .id(frame.id)
                        .transition(.opacity)
                }
            }
            .animation(allowsCrossfade ? .linear(duration: Motion.photoCrossfade) : nil, value: app.photos.frame?.id)
            .id(allowsCrossfade)
            .accessibilityHidden(true)

            LinearGradient(
                colors: [.clear, theme.background.opacity(Theme.Opacity.photoChrome)],
                startPoint: .top, endPoint: .bottom
            )
            .frame(height: Metrics.photoChromeGradientHeight)
            .allowsHitTesting(false)

            if app.settings.showsPhotoTime {
                TimelineView(.everyMinute) { timeline in
                    Text(timeline.date, format: .dateTime.hour().minute())
                        .monospacedDigit()
                        .font(Typography.dateLine)
                        .foregroundStyle(theme.isNight ? theme.primary : Theme.Palette.white.opacity(Theme.Opacity.photoOverlay))
                        .padding(.horizontal, Metrics.Spacing.small)
                        .padding(.vertical, Metrics.Spacing.tight)
                        .background(theme.background, in: Capsule())
                }
                .padding(.trailing, Metrics.photoOverlayTrailingInset)
                .padding(.bottom, Metrics.photoOverlayBottomInset)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Photo slideshow")
        .accessibilityAction(named: Text(app.settings.showsPhotoTime ? "Hide time" : "Show time")) {
            app.updateSettings { $0.showsPhotoTime.toggle() }
        }
    }

    private var allowsCrossfade: Bool {
        !theme.isNight && !reduceMotion && !app.power.isLowPowerMode
    }
}
