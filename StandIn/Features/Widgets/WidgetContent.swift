import SwiftUI

struct WidgetContent: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme

    let kind: WidgetKind
    let date: Date
    let side: CGFloat

    var body: some View {
        Group {
            switch kind {
            case .clock: ClockWidget(date: date, side: side)
            case .monthCalendar: MonthCalendarWidget(date: date)
            case .date: DateWidget(date: date, side: side)
            case .weather: WeatherWidget(date: date)
            case .calendar: CalendarWidget(date: date)
            case .battery: BatteryWidget(battery: app.power.battery, side: side)
            case .timer: TimerWidget(side: side)
            case .stopwatch: StopwatchWidget()
            case .nowPlaying: NowPlayingWidget()
            }
        }
        .foregroundStyle(theme.ink)
        .tint(theme.accent)
    }
}
