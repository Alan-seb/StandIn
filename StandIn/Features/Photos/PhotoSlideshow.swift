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
                    PhotoSlide(image: frame.image, size: size, softPortraitEdges: app.settings.softPortraitEdges)
                        .id(frame.id)
                        .transition(.opacity)
                }
            }
            .animation(allowsCrossfade ? .linear(duration: Motion.photoCrossfade) : nil, value: app.photos.frame?.id)
            .id(allowsCrossfade)
            .accessibilityHidden(true)

            if app.settings.showsPhotoTime {
                TimelineView(.everyMinute) { timeline in
                    VStack(alignment: .trailing, spacing: Metrics.Spacing.tight) {
                        SoftClockReadout(parts: ClockText.parts(timeline.date, use24Hour: nil), size: 44, mutedColon: true,
                                         centersTime: false)
                        Text(ClockText.day(timeline.date))
                            .font(Typography.widgetCaption)
                            .foregroundStyle(theme.isNight ? theme.secondary : theme.ink)
                    }
                    .padding(.horizontal, Metrics.Spacing.medium)
                    .padding(.vertical, Metrics.Spacing.small)
                    .background(theme.background.opacity(Theme.Opacity.photoBacking),
                                in: RoundedRectangle(cornerRadius: Metrics.Spacing.medium))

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
