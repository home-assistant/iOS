/// The icon of each of a thermostat's modes: the frontend's `CLIMATE_HVAC_MODE_ICONS`.
public extension ClimateHvacMode {
    var icon: MaterialDesignIcons {
        switch self {
        case .cool: .snowflakeIcon
        case .dry: .waterPercentIcon
        case .fanOnly: .fanIcon
        case .auto: .thermostatAutoIcon
        case .heat: .fireIcon
        case .off: .powerIcon
        case .heatCool: .sunSnowflakeVariantIcon
        }
    }

    /// The icon of a mode as the server names it. A mode the app does not know is a thermostat.
    static func icon(forMode mode: String) -> MaterialDesignIcons {
        ClimateHvacMode(rawValue: mode)?.icon ?? .thermostatIcon
    }
}
