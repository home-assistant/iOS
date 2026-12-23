import Foundation

/// What the app knows about each HVAC mode: its name in the user's language and its icon.
public extension ClimateHvacMode {
    var title: String {
        switch self {
        case .off:
            return L10n.Climate.HvacMode.off
        case .heat:
            return L10n.Climate.HvacMode.heat
        case .cool:
            return L10n.Climate.HvacMode.cool
        case .heatCool:
            return L10n.Climate.HvacMode.heatCool
        case .auto:
            return L10n.Climate.HvacMode.auto
        case .dry:
            return L10n.Climate.HvacMode.dry
        case .fanOnly:
            return L10n.Climate.HvacMode.fanOnly
        }
    }

    /// Icon matching the frontend's HVAC mode iconography.
    var icon: MaterialDesignIcons {
        switch self {
        case .off:
            return .powerIcon
        case .heat:
            return .fireIcon
        case .cool:
            return .snowflakeIcon
        case .heatCool:
            return .sunSnowflakeVariantIcon
        case .auto:
            return .thermostatAutoIcon
        case .dry:
            return .waterPercentIcon
        case .fanOnly:
            return .fanIcon
        }
    }

    /// Localized display name for a raw `hvac_modes` value, falling back to the humanized raw value
    /// for modes this app doesn't know about.
    static func localizedTitle(forMode mode: String) -> String {
        if let known = ClimateHvacMode(rawValue: mode) {
            return known.title
        }
        return ClimateControlState.displayName(forMode: mode)
    }
}
