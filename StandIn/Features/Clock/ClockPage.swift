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
                PositionRail(count: app.settings.clockFaces.count,
                             selected: app.settings.clockFaces.firstIndex { $0.id == app.faceID } ?? 0)
                    .padding(.trailing, Metrics.clockFaceInset)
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
        let config = app.selectedFace
        return ZStack {
            face(at: date, size: size)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            if config.kind == .digital {
                ClockComplications(config: config, date: date)
                    .padding(.horizontal, Metrics.clockFaceInset)
                    .position(x: size.width / 2, y: size.height * Metrics.clockCenterRatio +
                              Metrics.clockDigitSize(forHeight: size.height) / 2 + Metrics.Spacing.large)
            } else if config.kind == .analog {
                HStack {
                    ClockComplications(config: config, date: date, layout: .analogDate)
                    Spacer()
                    ClockComplications(config: config, date: date, layout: .analogReadouts)
                }
                .padding(.horizontal, Metrics.clockFaceInset + Metrics.Spacing.medium)
            } else if !config.complications.isEmpty || (config.displaysNextAlarm && app.alarms.next != nil) {
                ClockComplications(config: config, date: date, showsFaceDate: false)
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .padding(.bottom, Metrics.nextAlarmBottomInset)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    @ViewBuilder
    private func face(at date: Date, size: CGSize) -> some View {
        let config = app.selectedFace
        switch config.kind {
        case .digital: DigitalFace(config: config, size: size, date: date, showsSeconds: showsSeconds)
        case .analog: AnalogFace(config: config, date: date, showsSeconds: showsSeconds, size: size)
        case .world: WorldFace(config: config, date: date)
        case .solar: SolarFace(config: config, date: date, size: size)
        case .float: FloatFace(config: config, date: date, size: size, drifting: drifts)
        }
    }
}
