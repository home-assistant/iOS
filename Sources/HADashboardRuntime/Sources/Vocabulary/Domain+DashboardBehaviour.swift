
/// How a dashboard treats an entity because of its domain: the frontend's tables of domains,
/// one question each.
public extension Domain {
    /// Whether the entity's details stay the frontend's: what they show there is something the
    /// app has no native version of (a live picture, a calendar, a list).
    var hasFrontendOnlyDetails: Bool {
        switch self {
        case .camera, .calendar, .todo, .image, .conversation, .assistSatellite, .event: return true
        default: return false
        }
    }

    /// Whether the entity is only on or off, so that its details are one large switch.
    var detailsAreASwitch: Bool {
        switch self {
        case .switch, .inputBoolean, .siren, .automation, .group: return true
        default: return false
        }
    }

    /// `DOMAINS_WITH_MORE_INFO`: whether the entity's details are a design of the domain's own,
    /// which leaves no room under it for the entity's history and activity.
    var hasOwnDetails: Bool {
        switch self {
        case .alarmControlPanel, .automation, .calendar, .camera, .climate, .configurator, .conversation,
             .counter, .cover, .date, .dateTime, .fan, .group, .humidifier, .image, .inputBoolean,
             .inputDatetime, .lawnMower, .light, .lock, .mediaPlayer, .person, .remote, .script, .scene,
             .siren, .sun, .switch, .time, .timer, .timerList, .update, .vacuum, .valve, .waterHeater,
             .weather:
            return true
        default:
            return false
        }
    }

    /// `DOMAINS_MORE_INFO_NO_HISTORY`: whether the entity's details leave its history out.
    var hidesHistoryInDetails: Bool {
        switch self {
        case .camera, .configurator: return true
        default: return false
        }
    }

    /// `CONTINUOUS_DOMAINS`: whether the entity changes too often for a list of its changes to
    /// say anything.
    var isContinuous: Bool {
        self == .counter
    }

    /// `NUMERICAL_DOMAINS`: whether the entity's state is always a number.
    var hasNumericState: Bool {
        switch self {
        case .counter, .inputNumber, .number: return true
        default: return false
        }
    }

    /// Whether the frontend draws the entity's row in an entities card with a switch.
    var hasToggleRow: Bool {
        switch self {
        case .automation, .fan, .group, .humidifier, .inputBoolean, .light, .remote, .siren, .switch: return true
        default: return false
        }
    }

    /// `DOMAINS_TOGGLE`: whether a tap on the entity's tile icon or button toggles it, unless the
    /// card says otherwise.
    var togglesOnTap: Bool {
        switch self {
        case .fan, .inputBoolean, .light, .switch, .group, .automation, .humidifier, .valve: return true
        default: return false
        }
    }

    /// Whether a tile's icon still acts though there is nothing to toggle: a tap on it is a press.
    var tileIconPresses: Bool {
        switch self {
        case .button, .inputButton, .scene: return true
        default: return false
        }
    }
}
