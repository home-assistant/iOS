import Shared

/// How a dashboard treats an entity because of its domain: the frontend's tables of domains,
/// one question each.
extension Domain {
    /// Whether the entity's details stay the frontend's: what they show there is something the
    /// app has no native version of (a live picture, a calendar, a list, a forecast).
    var hasFrontendOnlyDetails: Bool {
        switch self {
        case .camera, .calendar, .todo, .image, .weather, .conversation, .assistSatellite, .event: return true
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

    /// Whether the entity's details are a row or a button, which half a screen holds.
    var hasCompactDetails: Bool {
        switch self {
        case .scene, .script, .button, .inputButton, .number, .inputNumber: return true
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
