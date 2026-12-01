import SwiftUI

struct WidgetContent: View {
    @Environment(AppState.self) private var app
    @Environment(\.theme) private var theme

    let kind: WidgetKind
    let date: Date

    var body: some View {
        Group {
            switch kind {
            case .clock: ClockWidget(date: date)
            case .monthCalendar: MonthCalendarWidget(date: date)
            case .date: DateWidget(date: date)
            case .weather: WeatherWidget(date: date)
            case .calendar: CalendarWidget(date: date)
            case .battery: BatteryWidget(battery: app.power.battery)
            case .timer: TimerWidget()
            case .stopwatch: StopwatchWidget()
            case .nowPlaying: NowPlayingWidget()
            }
        }
        .foregroundStyle(theme.accent)
        .tint(theme.accent)
    }
}
