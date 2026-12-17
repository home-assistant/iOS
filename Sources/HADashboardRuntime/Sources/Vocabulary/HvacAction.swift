/// What a thermostat is doing right now: the values of its `hvac_action` attribute, core's
/// `HVACAction`.
public enum HvacAction: String, CaseIterable {
    case cooling
    case defrosting
    case drying
    case fan
    case heating
    case idle
    case off
    case preheating

    /// The mode whose colour the action takes: the frontend's `CLIMATE_HVAC_ACTION_TO_MODE`.
    public var mode: String {
        switch self {
        case .cooling: "cool"
        case .defrosting, .heating, .preheating: "heat"
        case .drying: "dry"
        case .fan: "fan_only"
        case .idle, .off: "off"
        }
    }

    /// The marker a tile puts on a thermostat's icon while it does this: the frontend's
    /// `CLIMATE_HVAC_ACTION_ICONS`. Off has none.
    public var icon: MaterialDesignIcons? {
        switch self {
        case .cooling: .snowflakeIcon
        case .defrosting: .snowflakeMeltIcon
        case .drying: .waterPercentIcon
        case .fan: .fanIcon
        case .heating: .fireIcon
        case .idle: .clockOutlineIcon
        case .preheating: .heatWaveIcon
        case .off: nil
        }
    }

    /// Whether the thermostat is doing something, which is what gives the action a colour.
    public var isWorking: Bool {
        self != .idle && self != .off
    }
}
