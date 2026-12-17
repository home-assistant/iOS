public extension AlarmMode {
    /// What the mode is called on the control that picks one: the frontend's
    /// `ui.card.alarm_control_panel.modes`.
    func label(_ strings: DashboardStrings) -> String {
        switch self {
        case .armedHome: strings.alarmModeHome
        case .armedAway: strings.alarmModeAway
        case .armedNight: strings.alarmModeNight
        case .armedVacation: strings.alarmModeVacation
        case .armedCustomBypass: strings.alarmModeCustomBypass
        case .disarmed: strings.alarmModeDisarmed
        }
    }
}
