import HAKit

/// What an alarm panel card offers for its alarm as it is now: the frontend's `hui-alarm-panel-card`.
///
/// A disarmed alarm offers the modes the card names (home and away when it names none), as far as
/// the alarm supports them; an alarm in any other state offers only to disarm. A code is typed on a
/// keypad when the alarm asks for a number.
public struct AlarmPanelRules {
    public let modes: [AlarmMode]
    public let showsKeypad: Bool

    /// The modes a card offers when its configuration names none.
    public static let defaultStates: [HADashboardAlarmPanelState] = [.armHome, .armAway]

    public init(entity: HAEntity, states: [HADashboardAlarmPanelState]?) {
        let attributes = DashboardEntityAttributes(entity)
        if entity.state == AlarmMode.disarmed.rawValue {
            let configured = states ?? Self.defaultStates
            let wanted = configured.compactMap(Self.mode(for:))
            // As the frontend, the card's own list is taken as it is; the default one only as far as
            // the alarm supports it.
            self.modes = states == nil ? AlarmMode.supported(by: attributes.supportedFeatures, in: wanted) : wanted
        } else {
            self.modes = [.disarmed]
        }
        self.showsKeypad = attributes.string("code_format") == Self.numberCodeFormat
    }

    /// The code format of an alarm whose code is digits.
    public static let numberCodeFormat = "number"

    /// The mode a card's state names, `nil` for one this version of the app does not know.
    public static func mode(for state: HADashboardAlarmPanelState) -> AlarmMode? {
        switch state {
        case .armHome: .armedHome
        case .armAway: .armedAway
        case .armNight: .armedNight
        case .armVacation: .armedVacation
        case .armCustomBypass: .armedCustomBypass
        case .unknown: nil
        }
    }

    /// What the action that sets a mode is sent with: the code typed, when there is one.
    public static func data(code: String) -> [String: HADashboardValue] {
        code.isEmpty ? [:] : ["code": .string(code)]
    }
}
