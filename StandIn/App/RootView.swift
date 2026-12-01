import SwiftUI
import UIKit

/// The app shell: three pages, chrome, and Settings (DESIGN §11–§14).
///
/// Owns the scene lifecycle so brightness and the idle timer are restored every
/// time the app leaves the foreground.
struct RootView: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var settingsDestination: SettingsDestination?

    var body: some View {
        ZStack {
            theme.background
                .ignoresSafeArea()

            if scenePhase != .active && app.settings.requireFaceID {
                theme.background.ignoresSafeArea()
            } else if app.power.isSleeping {
                sleepingContent
            } else if let takeover = app.takeover {
                TakeoverView(takeover: takeover)
            } else if !app.settings.hasCompletedOnboarding {
                WelcomeView { app.updateSettings { $0.hasCompletedOnboarding = true } }
            } else {
                ZStack {
                    awakeContent
                        .allowsHitTesting(!musicIsPresented)
                        .accessibilityHidden(musicIsPresented)
                    if musicIsPresented {
                        MusicPage()
                            .environment(\.theme, .resolved(appearance: app.theme.appearance, accent: .white))
                            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                            .transition(allowsMusicMotion ? .musicReveal : .identity)
                            .zIndex(1)
                    }
                }
            }
        }
        .animation(allowsMusicMotion ? .easeInOut(duration: Motion.musicReveal) : nil, value: musicIsPresented)
        .environment(\.theme, app.theme)
        .preferredColorScheme(.dark)
        .statusBarHidden(true)
        .sheet(item: $settingsDestination) { destination in
            DisplaySheet(destination: destination)
                .environment(app)
                .privacySensitive(app.settings.requireFaceID)
        }
        .onChange(of: settingsDestination) { _, destination in
            app.setSettingsPresented(destination != nil)
        }
        .onChange(of: app.takeover) { _, takeover in
            if takeover == .alarm { settingsDestination = nil }
            app.takeoverDidChange()
        }
        .onChange(of: app.power.isSleeping) { _, sleeping in
            if sleeping { settingsDestination = nil }
        }
        .onAppear { app.start() }
        .onDisappear { app.stop() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background && app.settings.requireFaceID { settingsDestination = nil }
            app.scenePhaseChanged(phase)
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification).receive(on: RunLoop.main)) { _ in
            app.systemTimeDidChange()
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSSystemTimeZoneDidChange).receive(on: RunLoop.main)) { _ in
            app.systemTimeDidChange()
        }
        .onReceive(NotificationCenter.default.publisher(for: .startStandInRequested)) { _ in
            if app.power.isSleeping { app.power.handleInteraction() }
        }
    }

    private var musicIsPresented: Bool { app.isMusicExpanded && !app.privateContentIsLocked }

    private var allowsMusicMotion: Bool {
        !reduceMotion && !app.theme.isNight && !app.power.isLowPowerMode
    }

    private var awakeContent: some View {
        ZStack {
            RootPager { showSettings(.photoAlbums) }
                .pixelShift(enabled: app.pixelShiftEnabled && !(app.canDriftClock && !reduceMotion))
                .contentShape(Rectangle())
                .onLongPressGesture {
                    switch app.page {
                    case SettingsLimits.widgetPage: showSettings(.stacks)
                    case SettingsLimits.defaultPage: showSettings(.faces)
                    default: break
                    }
                }
                .onTapGesture(count: 2) { app.power.toggleNightOverride() }
                .onTapGesture { app.handleTap() }

            VStack(spacing: Metrics.Spacing.small) {
                SettingsGrabber { showSettings(.display) }
                Spacer(minLength: 0)
                if app.power.isGuardWarningActive {
                    GuardBanner()
                }
                PageDots(isVisible: app.showsPageDots)
            }
            .padding(.vertical, Metrics.Spacing.small)

            BatteryIndicator(onPhoto: app.photosAreVisible && app.photos.frame != nil)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                .padding(Metrics.batteryInset)
        }
    }

    private func showSettings(_ destination: SettingsDestination) {
        if app.privateContentIsLocked {
            Task {
                if await app.unlockPrivateContent() { settingsDestination = destination }
            }
        } else {
            settingsDestination = destination
        }
    }

    /// Sleeping is pure black: no content, no chrome, no timers (ARCHITECTURE §3).
    private var sleepingContent: some View {
        Button { app.handleTap() } label: {
            theme.background.ignoresSafeArea().contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Screen asleep. Tap to wake.")
    }
}

#if DEBUG
#Preview("StandIn") {
    RootView()
        .environment(AppState.preview())
}
#endif
