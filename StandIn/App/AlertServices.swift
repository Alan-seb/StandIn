struct AlertServices {
    let alarms: AlarmServicing?
    let local: LocalAlertServicing
    let music: NowPlayingServicing

    @MainActor
    static func live() -> AlertServices {
        let alarms: AlarmServicing?
        if #available(iOS 26.0, *) {
            alarms = AlarmService()
        } else {
            alarms = nil
        }
        return AlertServices(alarms: alarms, local: LocalAlertService(), music: NowPlayingService())
    }
}
