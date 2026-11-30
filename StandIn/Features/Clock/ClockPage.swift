import SwiftUI

struct ClockPage: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geometry in
            Group {
                if app.clockIsVisible {
                    if showsSeconds || drifts {
                        TimelineView(.periodic(from: .now, by: WidgetCadence.countdown)) {
                            clock(at: $0.date, size: geometry.size)
                        }
                    } else {
                        TimelineView(.everyMinute) { clock(at: $0.date, size: geometry.size) }
                    }
                } else {
                    clock(at: .now, size: geometry.size)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .overlay(alignment: .trailing) {
            if app.clockIsVisible && app.showsFaceDots && app.settings.clockFaces.count > 1 {
                VStack(spacing: Metrics.pageDotSpacing) {
                    ForEach(app.settings.clockFaces) { face in
                        Circle().fill(theme.primary.opacity(face.id == app.faceID ? Theme.Opacity.pageDotActive : Theme.Opacity.pageDotInactive))
                            .frame(width: Metrics.pageDotSize, height: Metrics.pageDotSize)
                    }
                }
                .padding(.trailing, Metrics.clockFaceInset)
                .accessibilityHidden(true)
                .transition(.opacity)
            }
        }
        .animation(reduceMotion || theme.isNight ? nil : .easeOut(duration: Motion.widgetCrossfade), value: app.showsFaceDots)
        .simultaneousGesture(
            DragGesture(minimumDistance: Metrics.clockVersionSwipe).onEnded { value in
                let offset = value.translation
                guard app.clockIsVisible, abs(offset.height) >= Metrics.clockVersionSwipe,
                      abs(offset.height) > abs(offset.width) else { return }
                app.moveFace(by: offset.height < 0 ? 1 : -1)
            }
        )
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityElement(children: .contain)
        .accessibilityAction(named: Text("Next clock face")) { app.moveFace(by: 1) }
        .accessibilityAction(named: Text("Previous clock face")) { app.moveFace(by: -1) }
    }

    private var showsSeconds: Bool { app.selectedFace.showSeconds && app.power.showsSeconds }
    private var drifts: Bool { app.canDriftClock && !reduceMotion }

    private func clock(at date: Date, size: CGSize) -> some View {
        VStack(spacing: Metrics.Spacing.small) {
            Spacer(minLength: 0)
            face(at: date, size: size)
            Spacer(minLength: 0)
            if !app.selectedFace.complications.isEmpty {
                ClockComplications(config: app.selectedFace, date: date)
            }
            if !app.selectedFace.complications.contains(.nextAlarm), let alarm = app.alarms.next {
                NextAlarmLabel(alarm: alarm)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.bottom, Metrics.nextAlarmBottomInset)
    }

    @ViewBuilder
    private func face(at date: Date, size: CGSize) -> some View {
        let config = app.selectedFace
        switch config.kind {
        case .digital: DigitalFace(config: config, height: size.height, date: date, showsSeconds: showsSeconds)
        case .analog: AnalogFace(config: config, date: date, showsSeconds: showsSeconds, size: size)
        case .world: WorldFace(config: config, date: date)
        case .solar: SolarFace(config: config, date: date, size: size)
        case .float: FloatFace(config: config, date: date, size: size, drifting: drifts)
        }
    }
}
