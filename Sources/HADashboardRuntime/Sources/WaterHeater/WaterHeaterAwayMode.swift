/// Whether a water heater is set for nobody being home: the values of its `away_mode` attribute.
public enum WaterHeaterAwayMode: String, CaseIterable {
    case on
    case off

    public var icon: MaterialDesignIcons {
        switch self {
        case .on: .accountArrowRightIcon
        case .off: .accountIcon
        }
    }
}
