
/// A mode an alarm can be put in: the frontend's `ALARM_MODES`. Each is named by the state the
/// alarm is in once it is there.
public enum AlarmMode: String, CaseIterable {
    case armedHome = "armed_home"
    case armedAway = "armed_away"
    case armedNight = "armed_night"
    case armedVacation = "armed_vacation"
    case armedCustomBypass = "armed_custom_bypass"
    case disarmed

    /// The action that puts the alarm in the mode.
    public var service: Service {
        switch self {
        case .armedHome: return .alarmArmHome
        case .armedAway: return .alarmArmAway
        case .armedNight: return .alarmArmNight
        case .armedVacation: return .alarmArmVacation
        case .armedCustomBypass: return .alarmArmCustomBypass
        case .disarmed: return .alarmDisarm
        }
    }

    public var icon: MaterialDesignIcons {
        switch self {
        case .armedHome: return .homeIcon
        case .armedAway: return .lockIcon
        case .armedNight: return .moonWaningCrescentIcon
        case .armedVacation: return .airplaneIcon
        case .armedCustomBypass: return .shieldIcon
        case .disarmed: return .shieldOffIcon
        }
    }

    /// The bit of `AlarmControlPanelEntityFeature` the mode needs. Disarming needs none.
    public var requiredFeature: Int? {
        switch self {
        case .armedHome: return 1
        case .armedAway: return 2
        case .armedNight: return 4
        case .armedCustomBypass: return 16
        case .armedVacation: return 32
        case .disarmed: return nil
        }
    }

    /// The modes an alarm with these features has, in the order asked for.
    public static func supported(by features: Int, in order: [AlarmMode]) -> [AlarmMode] {
        order.filter { mode in
            mode.requiredFeature.map { features & $0 != 0 } ?? true
        }
    }

    /// The order the details show the modes in: arming first, disarming last.
    public static let detailsOrder: [AlarmMode] = [
        .armedHome, .armedAway, .armedNight, .armedVacation, .armedCustomBypass, .disarmed,
    ]

    /// The order a card's row of buttons shows them in: disarming first.
    public static let featureOrder: [AlarmMode] = [
        .disarmed, .armedCustomBypass, .armedVacation, .armedNight, .armedAway, .armedHome,
    ]
}
